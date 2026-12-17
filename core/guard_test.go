package core

import (
	"errors"
	"fmt"
	"net/netip"
	"slices"
	"testing"

	"core/killswitch"
)

func TestSetGuardStatusPublishesOnlyAChange(t *testing.T) {
	var published []GuardStatus
	previousPublish, previousStatus := publishGuard, guardStatus
	publishGuard = func(status GuardStatus) { published = append(published, status) }
	t.Cleanup(func() {
		publishGuard = previousPublish
		guardStatus = previousStatus
	})
	guardStatus = GuardStatus{State: guardOff}

	blocked := GuardStatus{State: guardBlocked, Message: "no TUN"}
	for _, status := range []GuardStatus{
		{State: guardProtected},
		{State: guardProtected},
		blocked,
		blocked,
		{State: guardOff},
	} {
		setGuardStatus(status)
	}

	want := []GuardStatus{{State: guardProtected}, blocked, {State: guardOff}}
	if !slices.Equal(published, want) {
		t.Fatalf("published %v, want %v", published, want)
	}
}

func fakeKillSwitch(t *testing.T, openErr error) *[]string {
	var calls []string
	previousOpen, previousReopen, previousRelease, previousInstalled := openKillSwitch, reopenKillSwitch, releaseKillSwitch, killSwitchInstalled
	previousEngage, previousEngageStrict, previousBlock, previousOpenStrict := engageKillSwitch, engageStrictKillSwitch, blockKillSwitch, openStrictKillSwitch
	previousStrict, previousEnableStrict, previousAllowance := strictMode, enableStrictMode, takeOpenAllowance
	previousForeign := foreignKillSwitch
	previousLAN := allowedLAN.Load()
	previousPublish, previousStatus := publishGuard, guardStatus
	previousPaused, previousRunning := guardPaused.Load(), isRunning.Load()
	previousLockdown := lockdownOn.Load()
	setLockdown(true)
	openKillSwitch = func([]netip.Prefix) error {
		calls = append(calls, "open")
		return openErr
	}
	reopenKillSwitch = func([]netip.Prefix) error {
		calls = append(calls, "reopen")
		return nil
	}
	releaseKillSwitch = func() error {
		calls = append(calls, "release")
		return nil
	}
	killSwitchInstalled = func() (bool, error) { return false, nil }
	foreignKillSwitch = func() (bool, error) { return false, nil }
	engageKillSwitch = func(netip.Addr, []netip.Prefix) error {
		calls = append(calls, "engage")
		return nil
	}
	engageStrictKillSwitch = func(netip.Addr, []netip.Prefix) error {
		calls = append(calls, "engage strict")
		return nil
	}
	blockKillSwitch = func(lan []netip.Prefix) error {
		calls = append(calls, fmt.Sprintf("block %v", lan))
		return nil
	}
	openStrictKillSwitch = func([]netip.Prefix) error {
		calls = append(calls, "open strict")
		return nil
	}
	strictMode = func() (bool, []netip.Prefix, error) { return false, nil, nil }
	enableStrictMode = func(lan []netip.Prefix) error {
		calls = append(calls, fmt.Sprintf("strict on %v", lan))
		return nil
	}
	takeOpenAllowance = func() bool {
		calls = append(calls, "allowance")
		return false
	}
	publishGuard = func(GuardStatus) {}
	t.Cleanup(func() {
		openKillSwitch, reopenKillSwitch, releaseKillSwitch, killSwitchInstalled = previousOpen, previousReopen, previousRelease, previousInstalled
		engageKillSwitch, engageStrictKillSwitch, blockKillSwitch, openStrictKillSwitch = previousEngage, previousEngageStrict, previousBlock, previousOpenStrict
		foreignKillSwitch = previousForeign
		strictMode, enableStrictMode, takeOpenAllowance = previousStrict, previousEnableStrict, previousAllowance
		allowedLAN.Store(previousLAN)
		publishGuard, guardStatus = previousPublish, previousStatus
		guardPaused.Store(previousPaused)
		isRunning.Store(previousRunning)
		setLockdown(previousLockdown)
	})
	guardStatus = GuardStatus{State: guardProtected}
	return &calls
}

func TestUnguardKeepsTheBootBlockUnlessPaused(t *testing.T) {
	for _, test := range []struct {
		name    string
		paused  bool
		openErr error
		want    []string
		state   GuardState
	}{
		{name: "running stops", want: []string{"open"}, state: guardOff},
		{name: "paused", paused: true, want: []string{"release"}, state: guardOff},
		{name: "no boot guard", openErr: fmt.Errorf("%w: read-only", killswitch.ErrNoBootGuard), want: []string{"open"}, state: guardOff},
		{name: "open fails", openErr: errors.New("wfp"), want: []string{"open"}, state: guardBlocked},
	} {
		t.Run(test.name, func(t *testing.T) {
			calls := fakeKillSwitch(t, test.openErr)
			guardPaused.Store(test.paused)
			unguard()
			if !slices.Equal(*calls, test.want) {
				t.Fatalf("calls %v, want %v", *calls, test.want)
			}
			if guardStatus.State != test.state {
				t.Fatalf("state %s, want %s", guardStatus.State, test.state)
			}
		})
	}
}

func TestConcordsBlockIsNotOurs(t *testing.T) {
	calls := fakeKillSwitch(t, nil)
	foreignKillSwitch = func() (bool, error) { return true, nil }
	unguard()
	if guardStatus.State != guardOff {
		t.Fatalf("state %s", guardStatus.State)
	}
	holdRunAtExit()
	isRunning.Store(false)
	if err := handleLANAllowList([]string{"192.168.1.0/24"}); err != nil {
		t.Fatal(err)
	}
	strictMode = func() (bool, []netip.Prefix, error) { return true, nil, nil }
	if err := handlePauseGuard(false); err != nil {
		t.Fatal(err)
	}
	unguard()
	if guardStatus.State != guardBlocked || len(*calls) != 0 {
		t.Fatalf("state %s, calls %v", guardStatus.State, *calls)
	}
}

func TestPauseGuardLiftsAStoppedBlockOnlyWhenPausing(t *testing.T) {
	calls := fakeKillSwitch(t, nil)
	isRunning.Store(false)

	_ = handlePauseGuard(false)
	if len(*calls) != 0 {
		t.Fatalf("resuming touched the block: %v", *calls)
	}
	_ = handlePauseGuard(true)
	if !slices.Equal(*calls, []string{"release"}) {
		t.Fatalf("calls %v, want [release]", *calls)
	}

	*calls = nil
	isRunning.Store(true)
	_ = handlePauseGuard(true)
	if len(*calls) != 0 {
		t.Fatalf("pausing a run touched the block before its stop: %v", *calls)
	}
}

func TestPauseGuardIsRefusedWhileTheBlockHolds(t *testing.T) {
	calls := fakeKillSwitch(t, nil)
	isRunning.Store(false)
	guardPaused.Store(false)
	killSwitchInstalled = func() (bool, error) { return true, nil }

	if err := handlePauseGuard(true); !errors.Is(err, errPauseHeld) {
		t.Fatalf("pausing over a held block = %v, want %v", err, errPauseHeld)
	}
	if guardPaused.Load() || len(*calls) != 0 {
		t.Fatalf("a refused pause took effect: paused %v, calls %v", guardPaused.Load(), *calls)
	}
	if err := handlePauseGuard(false); err != nil {
		t.Fatalf("resuming over a held block = %v", err)
	}
}

func TestLANAllowListRefusesAnythingOffTheLAN(t *testing.T) {
	previous := allowedLAN.Load()
	t.Cleanup(func() { allowedLAN.Store(previous) })
	allowedLAN.Store(nil)

	if err := handleLANAllowList([]string{"192.168.1.10", "1.1.1.1"}); err == nil {
		t.Fatal("a public address was accepted")
	}
	if got := lanAllowList(); len(got) != 0 {
		t.Fatalf("a refused list was stored: %v", got)
	}
	if err := handleLANAllowList([]string{"192.168.1.10"}); err != nil {
		t.Fatal(err)
	}
	if got := lanAllowList(); !slices.Equal(got, []netip.Prefix{netip.MustParsePrefix("192.168.1.10/32")}) {
		t.Fatalf("stored %v", got)
	}
}

func TestAStoppedCoreCarriesANewLANListIntoTheBootBlock(t *testing.T) {
	calls := fakeKillSwitch(t, nil)
	previous := allowedLAN.Load()
	t.Cleanup(func() { allowedLAN.Store(previous) })

	isRunning.Store(false)
	if err := handleLANAllowList([]string{"192.168.1.10"}); err != nil {
		t.Fatal(err)
	}
	if !slices.Equal(*calls, []string{"reopen"}) {
		t.Fatalf("calls = %v, want the stopped core to reopen with the new list", *calls)
	}
}

var strictLAN = []netip.Prefix{netip.MustParsePrefix("192.168.1.0/24")}

func strictOn(err error) func() (bool, []netip.Prefix, error) {
	return func() (bool, []netip.Prefix, error) { return true, strictLAN, err }
}

func TestStrictStopAlwaysHoldsTheBlock(t *testing.T) {
	for _, test := range []struct {
		name     string
		strict   error
		paused   bool
		blockErr error
		state    GuardState
	}{
		{name: "stopped", state: guardBlocked},
		{name: "unreadable", strict: errors.New("access denied"), state: guardBlocked},
		{name: "paused before strict mode", paused: true, state: guardBlocked},
		{name: "no boot guard", blockErr: fmt.Errorf("%w: read-only", killswitch.ErrNoBootGuard), state: guardBlocked},
		{name: "block fails", blockErr: errors.New("wfp"), state: guardExposed},
	} {
		t.Run(test.name, func(t *testing.T) {
			calls := fakeKillSwitch(t, nil)
			strictMode = strictOn(test.strict)
			takeOpenAllowance = func() bool {
				*calls = append(*calls, "allowance")
				return true
			}
			blockKillSwitch = func(lan []netip.Prefix) error {
				*calls = append(*calls, fmt.Sprintf("block %v", lan))
				return test.blockErr
			}
			guardPaused.Store(test.paused)
			unguard()
			if want := []string{"block [192.168.1.0/24]"}; !slices.Equal(*calls, want) {
				t.Fatalf("calls %v, want %v", *calls, want)
			}
			if guardStatus.State != test.state {
				t.Fatalf("state %s, want %s", guardStatus.State, test.state)
			}
		})
	}
}

func TestStrictBlocksAStoppedCoreAsSoonAsItResumes(t *testing.T) {
	for _, test := range []struct {
		name    string
		strict  bool
		running bool
		want    []string
	}{
		{name: "strict", strict: true, want: []string{"block [192.168.1.0/24]"}},
		{name: "not strict"},
		{name: "running", strict: true, running: true},
	} {
		t.Run(test.name, func(t *testing.T) {
			calls := fakeKillSwitch(t, nil)
			if test.strict {
				strictMode = strictOn(nil)
			}
			isRunning.Store(test.running)
			if err := handlePauseGuard(false); err != nil {
				t.Fatal(err)
			}
			if !slices.Equal(*calls, test.want) {
				t.Fatalf("calls %v, want %v", *calls, test.want)
			}
		})
	}
}

func TestShutdownHoldsTheBlockOfARunThatWasNotStopped(t *testing.T) {
	lan := []netip.Prefix{netip.MustParsePrefix("10.0.0.0/24")}
	for _, test := range []struct {
		name     string
		strict   bool
		running  bool
		lockdown bool
		want     []string
	}{
		{name: "running", running: true, lockdown: true, want: []string{"block [10.0.0.0/24]"}},
		{name: "running strict", strict: true, running: true, lockdown: true, want: []string{"block [192.168.1.0/24]"}},
		{name: "stopped", lockdown: true},
		{name: "no lockdown", running: true},
	} {
		t.Run(test.name, func(t *testing.T) {
			calls := fakeKillSwitch(t, nil)
			withCurrentConfig(t, nil)
			previousInit := isInit.Load()
			t.Cleanup(func() { isInit.Store(previousInit) })
			if test.strict {
				strictMode = strictOn(nil)
				allowedLAN.Store(nil)
			} else {
				allowedLAN.Store(&lan)
			}
			setLockdown(test.lockdown)
			isRunning.Store(test.running)
			handleShutdown()
			if !slices.Equal(*calls, test.want) {
				t.Fatalf("calls %v, want %v", *calls, test.want)
			}
			if isRunning.Load() {
				t.Fatal("shutdown left the run marked running")
			}
		})
	}
}

func TestStrictModeRefusesAPause(t *testing.T) {
	calls := fakeKillSwitch(t, nil)
	strictMode = strictOn(nil)
	isRunning.Store(false)
	guardPaused.Store(false)
	if err := handlePauseGuard(true); !errors.Is(err, errStrictPause) {
		t.Fatalf("pausing in strict mode = %v, want %v", err, errStrictPause)
	}
	if guardPaused.Load() || len(*calls) != 0 {
		t.Fatalf("a refused pause took effect: paused %v, calls %v", guardPaused.Load(), *calls)
	}
}

func TestStrictModeTurnsOnFreelyButOffOnlyThroughAnAdministrator(t *testing.T) {
	calls := fakeKillSwitch(t, nil)
	allowedLAN.Store(&strictLAN)
	enabled := false
	strictMode = func() (bool, []netip.Prefix, error) { return enabled, strictLAN, nil }
	enableStrictMode = func(lan []netip.Prefix) error {
		*calls = append(*calls, fmt.Sprintf("strict on %v", lan))
		enabled = true
		return nil
	}
	isRunning.Store(false)
	guardPaused.Store(true)
	if err := handleGuardStrict(true); err != nil {
		t.Fatal(err)
	}
	if want := []string{"strict on [192.168.1.0/24]", "block [192.168.1.0/24]"}; !slices.Equal(*calls, want) {
		t.Fatalf("calls %v, want %v", *calls, want)
	}
	if guardPaused.Load() {
		t.Fatal("strict mode left the pause in place")
	}

	*calls = nil
	isRunning.Store(true)
	if err := handleGuardStrict(true); err != nil {
		t.Fatal(err)
	}
	if want := []string{"strict on [192.168.1.0/24]", "engage strict"}; !slices.Equal(*calls, want) {
		t.Fatalf("a running core: calls %v, want %v", *calls, want)
	}

	*calls = nil
	enableStrictMode = func([]netip.Prefix) error { return errors.New("access denied") }
	if err := handleGuardStrict(true); err == nil || len(*calls) != 0 {
		t.Fatalf("an unprivileged core: err %v, calls %v", err, *calls)
	}

	if err := handleGuardStrict(false); !errors.Is(err, errStrictNeedsAdmin) {
		t.Fatalf("turning strict mode off over IPC = %v, want %v", err, errStrictNeedsAdmin)
	}
	enabled = false
	if err := handleGuardStrict(false); err != nil {
		t.Fatalf("turning off strict mode that is off = %v", err)
	}
}

func TestAllowDirectTakesAFreshAllowanceOnlyWithNothingRunning(t *testing.T) {
	for _, test := range []struct {
		name      string
		strict    bool
		running   bool
		allowance bool
		err       error
		want      []string
		state     GuardState
	}{
		{name: "strict off", err: errStrictOff, state: guardProtected},
		{name: "running", strict: true, running: true, allowance: true, err: errStrictRunning, state: guardProtected},
		{name: "no allowance", strict: true, err: errNoAllowance, want: []string{"allowance"}, state: guardProtected},
		{name: "allowed", strict: true, allowance: true, want: []string{"allowance", "open strict"}, state: guardOff},
	} {
		t.Run(test.name, func(t *testing.T) {
			calls := fakeKillSwitch(t, nil)
			if test.strict {
				strictMode = strictOn(nil)
			}
			takeOpenAllowance = func() bool {
				*calls = append(*calls, "allowance")
				return test.allowance
			}
			isRunning.Store(test.running)
			if err := handleGuardAllowDirect(); !errors.Is(err, test.err) {
				t.Fatalf("err %v, want %v", err, test.err)
			}
			if !slices.Equal(*calls, test.want) {
				t.Fatalf("calls %v, want %v", *calls, test.want)
			}
			if guardStatus.State != test.state {
				t.Fatalf("state %s, want %s", guardStatus.State, test.state)
			}
		})
	}
}

func TestStrictModeKeepsToTheLANItWasTurnedOnWith(t *testing.T) {
	calls := fakeKillSwitch(t, nil)
	strictMode = strictOn(nil)
	isRunning.Store(false)

	err := handleLANAllowList([]string{"192.168.1.10", "10.0.0.1"})
	if code := asMethodError(err).Code; code != "strict_lan_refused" {
		t.Fatalf("err %v, want strict_lan_refused", err)
	}
	if details := asMethodError(err).Details; !slices.Equal(details.([]string), []string{"10.0.0.1"}) {
		t.Fatalf("refused %v", details)
	}
	if got := lanAllowList(); !slices.Equal(got, []netip.Prefix{netip.MustParsePrefix("192.168.1.10/32")}) {
		t.Fatalf("stored %v", got)
	}
	if !slices.Equal(*calls, []string{"reopen"}) {
		t.Fatalf("calls %v", *calls)
	}

	allowedLAN.Store(nil)
	if _, lan := strictState(); !slices.Equal(lan, strictLAN) {
		t.Fatalf("before the app sends its list, strict mode reaches %v, want %v", lan, strictLAN)
	}
}

func TestAnUnreadableStrictCapRefusesNoLANEntry(t *testing.T) {
	fakeKillSwitch(t, nil)
	strictMode = func() (bool, []netip.Prefix, error) { return true, nil, errors.New("unreadable") }
	isRunning.Store(false)

	if err := handleLANAllowList([]string{"192.168.1.10"}); err != nil {
		t.Fatalf("err %v, want none, so the app keeps its list", err)
	}
	if got := lanAllowList(); len(got) != 0 {
		t.Fatalf("an unreadable cap let %v through", got)
	}
}

func TestGuardStatusReportsStrictMode(t *testing.T) {
	fakeKillSwitch(t, nil)
	strictMode = func() (bool, []netip.Prefix, error) { return true, nil, errors.New("unreadable") }
	if !handleGuardStatus().Strict {
		t.Fatal("an unreadable strict store must read as strict")
	}
	strictMode = func() (bool, []netip.Prefix, error) { return false, nil, nil }
	if handleGuardStatus().Strict {
		t.Fatal("strict reported while off")
	}
}

func TestGuardStatusReadsTheStateAfterTheWSLWait(t *testing.T) {
	fakeKillSwitch(t, nil)
	previous := wslGuardState
	t.Cleanup(func() { wslGuardState = previous })
	setGuardStatus(GuardStatus{State: guardBlocked})
	wslGuardState = func() killswitch.WSLState {
		setGuardStatus(GuardStatus{State: guardProtected})
		return killswitch.WSLState{Coverage: "covered"}
	}

	status := handleGuardStatus()
	if status.State != guardProtected || status.WSL != "covered" {
		t.Fatalf("reply %+v carries the state from before the wait", status)
	}
}
