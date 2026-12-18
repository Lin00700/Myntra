// Package killswitch blocks whatever would leave the machine outside the TUN.
package killswitch

import (
	"errors"
	"fmt"
	"net"
	"net/netip"
	"slices"
	"strings"
	"sync"
	"time"
)

var LocalPrefixes = []netip.Prefix{
	netip.MustParsePrefix("10.0.0.0/8"),
	netip.MustParsePrefix("172.16.0.0/12"),
	netip.MustParsePrefix("192.168.0.0/16"),
	netip.MustParsePrefix("169.254.0.0/16"),
	netip.MustParsePrefix("224.0.0.0/4"),
	netip.MustParsePrefix("255.255.255.255/32"),
	netip.MustParsePrefix("fe80::/10"),
	netip.MustParsePrefix("fc00::/7"),
	netip.MustParsePrefix("ff00::/8"),
}

var dhcpServers = []netip.Prefix{
	netip.MustParsePrefix("255.255.255.255/32"),
	netip.MustParsePrefix("10.0.0.0/8"),
	netip.MustParsePrefix("172.16.0.0/12"),
	netip.MustParsePrefix("192.168.0.0/16"),
	netip.MustParsePrefix("ff02::1:2/128"),
	netip.MustParsePrefix("fe80::/10"),
}

var ErrNoTun = errors.New("killswitch: TUN interface not found")

var ErrNoBootGuard = errors.New("killswitch: the block will not survive a restart")

var ErrNoWSLGuard = errors.New("killswitch: WSL 2 can still leave around the block")

var ErrNoWSLFirewall = errors.New("killswitch: the Hyper-V firewall cannot hold WSL guests back, so WSL containers are turned off")

const (
	WSLCovered  = "covered"
	WSLOutdated = "outdated"
)

// WSLState is how far the last engage reached into WSL 2.
type WSLState struct {
	Coverage string
	PinnedAt time.Time
}

var wsl WSLState

// Open while a check that decides wsl runs off mu.
var wslSettling chan struct{}

var Background = func(run func() error) { go func() { _ = run() }() }

func WSL() WSLState {
	mu.Lock()
	settling := wslSettling
	mu.Unlock()
	if settling != nil {
		<-settling
	}
	mu.Lock()
	defer mu.Unlock()
	return wsl
}

func Partial(err error) bool {
	if err == nil {
		return false
	}
	var errs []error
	if joined, ok := err.(interface{ Unwrap() []error }); ok {
		errs = joined.Unwrap()
	} else {
		errs = []error{err}
	}
	for _, err := range errs {
		if !errors.Is(err, ErrNoBootGuard) && !errors.Is(err, ErrNoWSLGuard) && !errors.Is(err, ErrNoWSLFirewall) {
			return false
		}
	}
	return true
}

const (
	released = 0
	noTun    = -1
	opened   = -2
	held     = -3
)

var (
	mu            sync.Mutex
	engaged       = released
	engagedLAN    string
	engagedStrict bool
)

func ParseLAN(entries []string) ([]netip.Prefix, error) {
	lan := make([]netip.Prefix, 0, len(entries))
	for _, entry := range entries {
		entry = strings.TrimSpace(entry)
		prefix, err := netip.ParsePrefix(entry)
		if err != nil {
			addr, addrErr := netip.ParseAddr(entry)
			if addrErr != nil {
				return nil, fmt.Errorf("killswitch: %q is not an address or prefix", entry)
			}
			prefix = netip.PrefixFrom(addr.Unmap(), addr.Unmap().BitLen())
		}
		prefix = prefix.Masked()
		if !isLocal(prefix) {
			return nil, fmt.Errorf("killswitch: %s is not on a local network", prefix)
		}
		if !slices.Contains(lan, prefix) {
			lan = append(lan, prefix)
		}
	}
	return lan, nil
}

func isLocal(prefix netip.Prefix) bool {
	return slices.ContainsFunc(LocalPrefixes, func(local netip.Prefix) bool {
		return local.Addr().Is4() == prefix.Addr().Is4() && local.Bits() <= prefix.Bits() && local.Contains(prefix.Addr())
	})
}

func lanKey(lan []netip.Prefix) string {
	keys := make([]string, len(lan))
	for i, prefix := range lan {
		keys[i] = prefix.String()
	}
	slices.Sort(keys)
	return strings.Join(keys, ",")
}

// Filters outlive a core that dies, so the machine stays blocked until the next
// core engages or releases.
func Engage(tunAddress netip.Addr, lan []netip.Prefix) error {
	return engageAs(tunAddress, lan, false)
}

// EngageStrict lets the Core's own traffic through only until a restart.
func EngageStrict(tunAddress netip.Addr, lan []netip.Prefix) error {
	return engageAs(tunAddress, lan, true)
}

func engageAs(tunAddress netip.Addr, lan []netip.Prefix, strict bool) error {
	mu.Lock()
	defer mu.Unlock()
	tun, findErr := interfaceWithAddress(tunAddress)
	key := noTun
	if tun != nil {
		key = tun.Index
	}
	var partialErr error
	if key != engaged || lanKey(lan) != engagedLAN || strict != engagedStrict {
		partialErr = engage(tun, lan, strict)
		if partialErr != nil && !Partial(partialErr) {
			return partialErr
		}
		engaged = key
		engagedLAN = lanKey(lan)
		engagedStrict = strict
	}
	return errors.Join(findErr, partialErr)
}

// Block always reinstalls, since the filters may have been lifted under it.
func Block(lan []netip.Prefix) error {
	mu.Lock()
	defer mu.Unlock()
	err := hold(lan)
	if err != nil && !Partial(err) {
		return err
	}
	engaged = held
	engagedLAN = lanKey(lan)
	engagedStrict = true
	return err
}

// Open lets everything through until a restart, which comes up blocked.
func Open(lan []netip.Prefix) error {
	return openAs(lan, false)
}

func OpenStrict(lan []netip.Prefix) error {
	return openAs(lan, true)
}

func openAs(lan []netip.Prefix, strict bool) error {
	mu.Lock()
	defer mu.Unlock()
	err := open(lan, strict)
	if err != nil && !Partial(err) {
		return err
	}
	engaged = opened
	engagedLAN = lanKey(lan)
	engagedStrict = strict
	return err
}

// Reopen carries a changed LAN list into the block a restart brings back.
func Reopen(lan []netip.Prefix) error {
	mu.Lock()
	defer mu.Unlock()
	if lanKey(lan) == engagedLAN {
		return nil
	}
	var err error
	switch engaged {
	case opened:
		err = open(lan, engagedStrict)
	case held:
		err = hold(lan)
	default:
		return nil
	}
	if err != nil && !Partial(err) {
		return err
	}
	engagedLAN = lanKey(lan)
	return err
}

func Release() error {
	mu.Lock()
	defer mu.Unlock()
	if err := release(); err != nil {
		return err
	}
	engaged = released
	engagedLAN = ""
	engagedStrict = false
	return nil
}

// Forget makes the next Engage reinstall a block another process may have lifted.
func Forget() {
	mu.Lock()
	defer mu.Unlock()
	engaged = released
	engagedLAN = ""
	engagedStrict = false
}

// Installed reports whether a block that outlives a restart is in place.
func Installed() (bool, error) {
	mu.Lock()
	defer mu.Unlock()
	return installed()
}

// Foreign reports whether the Concord edition set the block last and is still
// there to lift it. The editions share one block, so it is not this one's to
// open or hold.
func Foreign() (bool, error) {
	mu.Lock()
	defer mu.Unlock()
	return foreign()
}

// RemoveWSLGuard gives WSL back the settings it had before the first engage.
func RemoveWSLGuard() error {
	mu.Lock()
	defer mu.Unlock()
	return removeWSLGuard()
}

func interfaceWithAddress(address netip.Addr) (*net.Interface, error) {
	interfaces, err := net.Interfaces()
	if err != nil {
		return nil, err
	}
	for i := range interfaces {
		addrs, err := interfaces[i].Addrs()
		if err != nil {
			continue
		}
		for _, addr := range addrs {
			prefix, err := netip.ParsePrefix(addr.String())
			if err == nil && prefix.Addr().Unmap() == address {
				return &interfaces[i], nil
			}
		}
	}
	return nil, fmt.Errorf("%w: no interface holds %s", ErrNoTun, address)
}
