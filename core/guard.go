package core

import (
	"errors"
	"net/netip"
	"sync"
	"sync/atomic"
	"time"

	"core/killswitch"

	"github.com/metacubex/mihomo/listener"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/mihomo/tunnel"
)

type GuardState string

const (
	guardOff       GuardState = "off"
	guardProtected GuardState = "protected"
	guardBlocked   GuardState = "blocked"
	guardExposed   GuardState = "exposed"
)

type GuardStatus struct {
	State       GuardState `json:"state"`
	Message     string     `json:"message,omitempty"`
	UDP         string     `json:"udp,omitempty"`
	Paused      bool       `json:"paused,omitempty"`
	WSL         string     `json:"wsl,omitempty"`
	WSLPinnedAt int64      `json:"wslPinnedAt,omitempty"`
	Strict      bool       `json:"strict,omitempty"`
}

var (
	errPauseHeld        = errors.New("the block is still in place: pausing takes the administrator's release first")
	errStrictNeedsAdmin = &MethodError{Code: "strict_needs_admin", Message: "turning strict mode off takes an administrator"}
	errStrictPause      = &MethodError{Code: "strict_pause_refused", Message: "strict mode cannot be paused"}
	errStrictOff        = &MethodError{Code: "strict_off", Message: "strict mode is off"}
	errStrictRunning    = &MethodError{Code: "strict_running", Message: "direct access waits for the run to stop"}
	errNoAllowance      = &MethodError{Code: "strict_no_allowance", Message: "no administrator allowed direct access in the last minute"}
)

const (
	tunAddressWait  = 2 * time.Second
	tunAddressRetry = 100 * time.Millisecond
)

var (
	guardMu     sync.Mutex
	guardStatus = GuardStatus{State: guardOff}
	guardPaused atomic.Bool
	allowedLAN  atomic.Pointer[[]netip.Prefix]

	publishGuard = func(status GuardStatus) {
		sendMessage(GuardMessage, status)
	}
	openKillSwitch         = killswitch.Open
	reopenKillSwitch       = killswitch.Reopen
	releaseKillSwitch      = killswitch.Release
	killSwitchInstalled    = killswitch.Installed
	foreignKillSwitch      = killswitch.Foreign
	engageKillSwitch       = killswitch.Engage
	engageStrictKillSwitch = killswitch.EngageStrict
	blockKillSwitch        = killswitch.Block
	openStrictKillSwitch   = killswitch.OpenStrict
	strictMode             = killswitch.Strict
	enableStrictMode       = killswitch.EnableStrict
	takeOpenAllowance      = func() bool { return killswitch.TakeAllowance(time.Now()) }
	wslGuardState          = killswitch.WSL
)

func init() {
	killswitch.Background = func(run func() error) {
		safeGo("kill switch", func() {
			if err := run(); err != nil {
				log.Warnln("[Guard] %s", err)
			}
		})
	}
}

func setGuardStatus(status GuardStatus) {
	guardMu.Lock()
	changed := status != guardStatus
	guardStatus = status
	guardMu.Unlock()
	if changed {
		publishGuard(status)
	}
}

// The WSL read can wait seconds for the firewall check, so the rest is read
// after it: a state copied before would overwrite one pushed meanwhile.
func handleGuardStatus() GuardStatus {
	wsl := wslGuardState()
	guardMu.Lock()
	status := guardStatus
	guardMu.Unlock()
	if status.State != guardOff {
		status.UDP = udpCarrierFor()
	}
	status.Paused = guardPaused.Load()
	status.WSL = wsl.Coverage
	if !wsl.PinnedAt.IsZero() {
		status.WSLPinnedAt = wsl.PinnedAt.Unix()
	}
	status.Strict, _, _ = strictMode()
	return status
}

func guardEnabled() bool {
	return !hostOwnsTun && lockdownOn.Load()
}

// A TUN that failed or has not shown its address yet still engages the kill
// switch, so the gap blocks rather than leaks.
func guard() {
	if !guardEnabled() {
		return
	}
	tun := listener.GetTunConf()
	var address netip.Addr
	if tun.Enable && len(tun.Inet4Address) > 0 {
		address = tun.Inet4Address[0].Addr()
	}
	engage := engageKillSwitch
	strict, lan := strictState()
	if strict {
		engage = engageStrictKillSwitch
	}
	err := engage(address, lan)
	for deadline := time.Now().Add(tunAddressWait); errors.Is(err, killswitch.ErrNoTun) && address.IsValid() && time.Now().Before(deadline); {
		time.Sleep(tunAddressRetry)
		err = engage(address, lan)
	}
	switch {
	case err == nil:
		setGuardStatus(GuardStatus{State: guardProtected})
	case killswitch.Partial(err):
		log.Warnln("[Guard] %s", err)
		setGuardStatus(GuardStatus{State: guardProtected})
	case errors.Is(err, killswitch.ErrNoTun):
		log.Errorln("[Guard] TUN is down, all traffic is blocked: %s", err)
		setGuardStatus(GuardStatus{State: guardBlocked, Message: err.Error()})
	default:
		log.Errorln("[Guard] kill switch failed, traffic can leave outside the TUN: %s", err)
		setGuardStatus(GuardStatus{State: guardExposed, Message: err.Error()})
	}
}

// Only a deliberate stop opens and only a paused one releases: a core that dies
// stays blocking. In strict mode a stop holds the block.
func unguard() {
	if !guardEnabled() {
		return
	}
	strict, lan := strictState()
	if concordBlocks() {
		state := guardOff
		if strict {
			state = guardBlocked
		}
		setGuardStatus(GuardStatus{State: state})
		return
	}
	if strict {
		holdBlock(lan)
		return
	}
	if guardPaused.Load() {
		if err := releaseKillSwitch(); err != nil {
			log.Errorln("[Guard] release kill switch: %s", err)
			setGuardStatus(GuardStatus{State: guardBlocked, Message: err.Error()})
			return
		}
		setGuardStatus(GuardStatus{State: guardOff})
		return
	}
	err := openKillSwitch(lanAllowList())
	if err != nil && !killswitch.Partial(err) {
		log.Errorln("[Guard] open kill switch: %s", err)
		setGuardStatus(GuardStatus{State: guardBlocked, Message: err.Error()})
		return
	}
	if err != nil {
		log.Warnln("[Guard] %s", err)
	}
	setGuardStatus(GuardStatus{State: guardOff})
}

func concordBlocks() bool {
	foreign, err := foreignKillSwitch()
	if err != nil {
		log.Warnln("[Guard] whose block this is cannot be read: %s", err)
	}
	return foreign
}

// The app keeps the pause where the user can write, so a held block refuses it.
func handlePauseGuard(paused bool) error {
	configMu.Lock()
	defer configMu.Unlock()
	if paused && guardEnabled() {
		if strict, _ := strictState(); strict {
			return errStrictPause
		}
		held, err := killSwitchInstalled()
		if err != nil {
			return err
		}
		if held {
			return errPauseHeld
		}
	}
	guardPaused.Store(paused)
	// Opening on resume would leak between a boot and the run that follows.
	if paused && !isRunning.Load() {
		unguard()
	}
	if !paused && guardEnabled() && !isRunning.Load() {
		if strict, lan := strictState(); strict && !concordBlocks() {
			holdBlock(lan)
		}
	}
	return nil
}

// In strict mode traffic reaches only the app's LAN inside what it began with.
func strictState() (bool, []netip.Prefix) {
	on, allowed, err := strictMode()
	if err != nil {
		log.Warnln("[Guard] strict mode unreadable, holding the block: %s", err)
	}
	if !on {
		return false, lanAllowList()
	}
	lan := allowedLAN.Load()
	if lan == nil {
		return true, allowed
	}
	within, _ := killswitch.WithinStrict(*lan, allowed)
	return true, within
}

// Only an administrator's allowance opens a strict block, so a failure here
// may leave an earlier opening in place.
func holdBlock(lan []netip.Prefix) {
	err := blockKillSwitch(lan)
	switch {
	case err == nil:
		setGuardStatus(GuardStatus{State: guardBlocked})
	case killswitch.Partial(err):
		log.Warnln("[Guard] %s", err)
		setGuardStatus(GuardStatus{State: guardBlocked})
	default:
		log.Errorln("[Guard] strict mode could not hold the block: %s", err)
		setGuardStatus(GuardStatus{State: guardExposed, Message: err.Error()})
	}
}

// A run's block outlives its Core, and once the Core is gone its permit (on
// macOS the `user root` pass) lets other processes out, so a Core that exits
// without a stop leaves the hold instead.
func holdRunAtExit() {
	if !guardEnabled() || !isRunning.Load() || concordBlocks() {
		return
	}
	_, lan := strictState()
	if err := blockKillSwitch(lan); err != nil && !killswitch.Partial(err) {
		log.Errorln("[Guard] hold the block at exit: %s", err)
	}
}

func handleGuardStrict(on bool) error {
	configMu.Lock()
	defer configMu.Unlock()
	if !guardEnabled() {
		return errors.ErrUnsupported
	}
	if !on {
		if strict, _ := strictState(); strict {
			return errStrictNeedsAdmin
		}
		return nil
	}
	if err := enableStrictMode(lanAllowList()); err != nil {
		return err
	}
	guardPaused.Store(false)
	if isRunning.Load() {
		guard()
		return nil
	}
	_, lan := strictState()
	holdBlock(lan)
	return nil
}

// Checked last, so a call that comes too early leaves the allowance unspent.
func handleGuardAllowDirect() error {
	configMu.Lock()
	defer configMu.Unlock()
	if !guardEnabled() {
		return errors.ErrUnsupported
	}
	strict, lan := strictState()
	switch {
	case !strict:
		return errStrictOff
	case isRunning.Load():
		return errStrictRunning
	case !takeOpenAllowance():
		return errNoAllowance
	}
	err := openStrictKillSwitch(lan)
	if err != nil && !killswitch.Partial(err) {
		log.Errorln("[Guard] allow direct access: %s", err)
		setGuardStatus(GuardStatus{State: guardBlocked, Message: err.Error()})
		return err
	}
	if err != nil {
		log.Warnln("[Guard] %s", err)
	}
	setGuardStatus(GuardStatus{State: guardOff})
	return nil
}

func lanAllowList() []netip.Prefix {
	if lan := allowedLAN.Load(); lan != nil {
		return *lan
	}
	return nil
}

func handleLANAllowList(entries []string) error {
	lan, err := killswitch.ParseLAN(entries)
	if err != nil {
		return err
	}
	configMu.Lock()
	defer configMu.Unlock()
	var refused error
	if on, allowed, err := strictMode(); on {
		lan, _ = killswitch.WithinStrict(lan, allowed)
		if err != nil {
			// The app drops what is refused, which an unreadable cap must not cost it.
			log.Warnln("[Guard] strict mode unreadable, holding the LAN back: %s", err)
		} else if beyond := entriesBeyond(entries, allowed); len(beyond) > 0 {
			refused = &MethodError{Code: "strict_lan_refused", Message: "strict mode keeps to the local networks it was turned on with", Details: beyond}
		}
	}
	allowedLAN.Store(&lan)
	if lockdownOn.Load() && currentConfig != nil {
		rules, err := parseLockdownRules(routing(currentRouting.Load()))
		if err != nil {
			return err
		}
		tunnel.UpdateRules(rules, nil, tunnel.RuleProviders())
	}
	if isRunning.Load() {
		killswitch.Forget()
		guard()
		return refused
	}
	if !guardEnabled() || concordBlocks() {
		return refused
	}
	if err := reopenKillSwitch(lan); err != nil {
		if !killswitch.Partial(err) {
			return err
		}
		log.Warnln("[Guard] %s", err)
	}
	return refused
}

// The refused entries go back as the app wrote them, so it can drop them.
func entriesBeyond(entries []string, allowed []netip.Prefix) []string {
	var beyond []string
	for _, entry := range entries {
		lan, err := killswitch.ParseLAN([]string{entry})
		if err != nil {
			continue
		}
		if _, out := killswitch.WithinStrict(lan, allowed); len(out) > 0 {
			beyond = append(beyond, entry)
		}
	}
	return beyond
}
