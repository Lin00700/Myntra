package killswitch

import (
	"encoding/base64"
	"errors"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"testing"
	"time"
	"unicode/utf16"

	"golang.org/x/sys/windows"
	"golang.org/x/sys/windows/registry"
)

func TestCoverageNeedsAWSLThatHonoursThePolicyOrTheFirewall(t *testing.T) {
	for _, test := range []struct {
		name      string
		version   string
		installed bool
		blocked   bool
		want      string
	}{
		{name: "no WSL", want: WSLCovered},
		{name: "current", version: "2.6.3.0", installed: true, want: WSLCovered},
		{name: "first with the policy", version: "2.5.1.0", installed: true, want: WSLCovered},
		{name: "older, no firewall", version: "2.4.13.0", installed: true, want: WSLOutdated},
		{name: "older behind the firewall", version: "2.4.13.0", installed: true, blocked: true, want: WSLCovered},
		{name: "inbox", installed: true, blocked: true, want: WSLOutdated},
	} {
		t.Run(test.name, func(t *testing.T) {
			if got := coverage(parseVersion(test.version), test.installed, test.blocked); got != test.want {
				t.Fatalf("coverage = %q, want %q", got, test.want)
			}
		})
	}
}

func TestParseVersionTakesThreeNumbers(t *testing.T) {
	for text, want := range map[string][3]int{
		"2.6.3.0":  {2, 6, 3},
		"2.5":      {2, 5, 0},
		"10.0.1.2": {10, 0, 1},
		"":         {},
		"2.x.1":    {},
	} {
		if got := parseVersion(text); got != want {
			t.Errorf("parseVersion(%q) = %v, want %v", text, got, want)
		}
	}
}

func TestPowerShellIgnoresTheCallersModulePath(t *testing.T) {
	modules := t.TempDir()
	module := filepath.Join(modules, "NetSecurity")
	if err := os.Mkdir(module, 0o700); err != nil {
		t.Fatal(err)
	}
	fake := "function Get-NetFirewallProfile { 'hijacked' }\nExport-ModuleMember -Function *"
	if err := os.WriteFile(filepath.Join(module, "NetSecurity.psm1"), []byte(fake), 0o600); err != nil {
		t.Fatal(err)
	}
	t.Setenv("PSModulePath", modules)
	out, err := powershell(`(Get-Command NetSecurity\Get-NetFirewallProfile).Module.ModuleBase`)
	if err != nil {
		t.Fatal(err)
	}
	if filepath.Clean(out) == filepath.Clean(module) {
		t.Fatalf("the cmdlet came from the caller's %s", out)
	}
}

func TestPowerShellSearchesOnlyBuiltInModules(t *testing.T) {
	out, err := powershell(`$env:PSModulePath`)
	if err != nil {
		t.Fatal(err)
	}
	system, err := windows.GetSystemDirectory()
	if err != nil {
		t.Fatal(err)
	}
	want := filepath.Join(system, "WindowsPowerShell", "v1.0", "Modules")
	if !strings.EqualFold(filepath.Clean(out), want) {
		t.Errorf("PSModulePath = %q, want %q", out, want)
	}
}

func TestFirewallStateTakesOnlyTheCmdletValues(t *testing.T) {
	if enabled, outbound, err := parseFirewallState("NotConfigured,Allow\r\n"); err != nil || enabled != "NotConfigured" || outbound != "Allow" {
		t.Fatalf("got %q %q %v", enabled, outbound, err)
	}
	for _, state := range []string{"", "True", "True,Block,Allow", "True; Remove-Item C:\\,Block", "True,Block; calc"} {
		if _, _, err := parseFirewallState(state); err == nil {
			t.Errorf("%q accepted", state)
		}
	}
}

func TestPowerShellReturnsTheOutputAlone(t *testing.T) {
	out, err := powershell(`Write-Progress -Activity 'Preparing modules'; Write-Warning 'noise'; 'NotConfigured,Block'`)
	if err != nil {
		t.Fatal(err)
	}
	if out != "NotConfigured,Block" {
		t.Errorf("output = %q, want the value alone", out)
	}
}

func TestPowerShellFailsWhenACmdletFails(t *testing.T) {
	if out, err := powershell(`Get-Item -LiteralPath 'HKLM:\SOFTWARE\Myntra\NoSuchKey'; 'reached'`); err == nil {
		t.Errorf("a failed cmdlet read as success with %q", out)
	}
}

func TestEncodedCommandIsUTF16LittleEndian(t *testing.T) {
	script := `"$($s.Enabled),中"`
	raw, err := base64.StdEncoding.DecodeString(encodeCommand(script))
	if err != nil {
		t.Fatal(err)
	}
	units := make([]uint16, len(raw)/2)
	for i := range units {
		units[i] = uint16(raw[2*i]) | uint16(raw[2*i+1])<<8
	}
	if got := string(utf16.Decode(units)); got != script {
		t.Fatalf("decoded %q, want %q", got, script)
	}
}

func TestRemoveTakesBackOnlyTheFieldsTheGuardStillHolds(t *testing.T) {
	for _, test := range []struct {
		original, current string
		want              []string
	}{
		{"NotConfigured,NotConfigured", "True,Block", []string{"-Enabled", "NotConfigured", "-DefaultOutboundAction", "NotConfigured"}},
		{"NotConfigured,NotConfigured", "True,Allow", []string{"-Enabled", "NotConfigured"}},
		{"NotConfigured,NotConfigured", "False,Block", []string{"-DefaultOutboundAction", "NotConfigured"}},
		{"NotConfigured,NotConfigured", "False,Allow", nil},
		{"False,Allow", "True,Allow", []string{"-Enabled", "False"}},
		{"True,Block", "True,Block", nil},
	} {
		if got, err := creatorRestore(test.original, test.current); err != nil || !slices.Equal(got, test.want) {
			t.Errorf("creatorRestore(%q, %q) = %q, %v, want %q", test.original, test.current, got, err, test.want)
		}
	}
	for _, state := range []string{"", "True", "True,Block; calc"} {
		if _, err := creatorRestore(state, "True,Block"); err == nil {
			t.Errorf("original %q accepted", state)
		}
		if _, err := creatorRestore("NotConfigured,NotConfigured", state); err == nil {
			t.Errorf("current %q accepted", state)
		}
	}
}

func TestRemoveSetsTheFirewallOnlyWhenAFieldNeedsIt(t *testing.T) {
	read := readCreator("PersistentStore")
	set := `NetSecurity\Set-NetFirewallHyperVVMSetting -PolicyStore PersistentStore -Name '` + wslCreator + `'`
	for current, want := range map[string][]string{
		"True,Block":  {read, set + " -Enabled NotConfigured -DefaultOutboundAction NotConfigured"},
		"False,Block": {read, set + " -DefaultOutboundAction NotConfigured"},
		"False,Allow": {read},
	} {
		t.Run(current, func(t *testing.T) {
			ran := fakeFirewall(t, "", func(script string) (string, error) {
				if script == read {
					return current, nil
				}
				return "", nil
			})
			if err := restoreFirewall("NotConfigured,NotConfigured"); err != nil || !slices.Equal(*ran, want) {
				t.Errorf("err = %v, ran %q, want %q", err, *ran, want)
			}
		})
	}
}

func TestEachCoreRechecksTheBlockItRecorded(t *testing.T) {
	check := readCreator("ActiveStore")
	for _, test := range []struct {
		name    string
		missing string
		replies map[string]string
		ran     []string
		blocked bool
	}{
		{name: "still blocked", replies: map[string]string{check: "True,Block"}, ran: []string{check}, blocked: true},
		{name: "outbound allowed since", replies: map[string]string{check: "True,Allow", blockCreator: "True,Allow"}, ran: []string{check, blockCreator}},
		{name: "PowerShell fails", ran: []string{check, blockCreator}},
		{name: "blocked again", replies: map[string]string{check: "False,Block", blockCreator: "True,Block"}, ran: []string{check, blockCreator}, blocked: true},
		{name: "firewall turned off", missing: "the Hyper-V firewall is turned off"},
	} {
		t.Run(test.name, func(t *testing.T) {
			ran := fakeFirewall(t, test.missing, func(script string) (string, error) {
				if out, ok := test.replies[script]; ok {
					return out, nil
				}
				return "", errors.New("access denied")
			})
			backup := fakeBackup{firewallOriginal: "NotConfigured,NotConfigured", firewallBlocked: uint32(1)}
			blocked, err := checkFirewall(backup)
			if blocked != test.blocked || (err == nil) != test.blocked || err != nil && !errors.Is(err, ErrNoWSLFirewall) {
				t.Fatalf("blocked = %v, err = %v", blocked, err)
			}
			if marked := hasValue(backup, firewallBlocked); marked != test.blocked {
				t.Errorf("marker kept = %v, want %v", marked, test.blocked)
			}
			if original := backup[firewallOriginal]; original != "NotConfigured,NotConfigured" {
				t.Errorf("FirewallOriginal became %v", original)
			}
			if !slices.Equal(*ran, test.ran) {
				t.Errorf("ran %q, want %q", *ran, test.ran)
			}
		})
	}
}

func TestTheFirstGuardStartsTheOnlyFirewallCheck(t *testing.T) {
	previous, background := firewall, Background
	t.Cleanup(func() { firewall, Background, wslSettling = previous, background, nil })
	firewall = firewallUnchecked
	started := 0
	Background = func(func() error) { started++ }
	for range 3 {
		if answer := guardFirewall(); answer != firewallChecking {
			t.Errorf("answer = %v while the check runs, so the container policy changes", answer)
		}
	}
	if started != 1 {
		t.Errorf("%d checks started, want 1", started)
	}
}

func TestTheFirewallCheckRunsOffTheLockAndItsAnswerStands(t *testing.T) {
	previous, background := firewall, Background
	t.Cleanup(func() { firewall, Background = previous, background })
	Background = func(func() error) { t.Error("a second check started") }
	for _, held := range []bool{true, false} {
		firewall = firewallChecking
		guarded := 0
		err := settleFirewall(func() (bool, error) {
			if !mu.TryLock() {
				t.Error("the check ran under mu")
			} else {
				mu.Unlock()
			}
			if held {
				return true, nil
			}
			return false, ErrNoWSLFirewall
		}, func() error {
			if mu.TryLock() {
				mu.Unlock()
				t.Error("the guard ran again without mu")
			}
			guarded++
			return nil
		})
		if guarded != 1 || (err == nil) != held || err != nil && !errors.Is(err, ErrNoWSLFirewall) {
			t.Errorf("held %v: guarded %d times, err = %v", held, guarded, err)
		}
		want := firewallOpen
		if held {
			want = firewallHeld
		}
		if answer := guardFirewall(); answer != want {
			t.Errorf("held %v: answer = %v once the check landed, want %v", held, answer, want)
		}
	}
}

func TestACheckThatPanicsCountsAsOneTheFirewallFailed(t *testing.T) {
	previous, background := firewall, Background
	t.Cleanup(func() { firewall, Background, wslSettling = previous, background, nil })
	Background = func(func() error) {}
	firewall = firewallUnchecked
	guardFirewall()
	guarded := 0
	err := settleFirewall(func() (bool, error) { panic("PowerShell") }, func() error {
		guarded++
		return nil
	})
	if !errors.Is(err, ErrNoWSLFirewall) || guarded != 1 {
		t.Errorf("err = %v, guarded %d times, want ErrNoWSLFirewall and one guard", err, guarded)
	}
	if firewall != firewallOpen || wslSettling != nil {
		t.Errorf("answer = %v, status reads waiting = %v", firewall, wslSettling != nil)
	}
}

func TestStatusReadsWaitForTheFirewallCheck(t *testing.T) {
	previous, background, state := firewall, Background, wsl
	t.Cleanup(func() { firewall, Background, wsl, wslSettling = previous, background, state, nil })
	Background = func(func() error) {}

	firewall = firewallUnchecked
	wsl = WSLState{Coverage: WSLOutdated}
	guardFirewall()
	read := make(chan WSLState)
	go func() { read <- WSL() }()
	select {
	case early := <-read:
		t.Fatalf("WSL() answered %q while the check ran", early.Coverage)
	case <-time.After(50 * time.Millisecond):
	}
	err := settleFirewall(func() (bool, error) { return true, nil }, func() error {
		wsl = WSLState{Coverage: WSLCovered}
		return nil
	})
	if err != nil {
		t.Fatal(err)
	}
	select {
	case landed := <-read:
		if landed.Coverage != WSLCovered {
			t.Errorf("WSL() = %q once the check landed, want %q", landed.Coverage, WSLCovered)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("WSL() still waits after the check landed")
	}

	firewall = firewallUnchecked
	guardFirewall()
	func() {
		defer func() { _ = recover() }()
		_ = settleFirewall(func() (bool, error) { return true, nil }, func() error { panic("registry") })
	}()
	if wslSettling != nil {
		t.Error("a guard that panicked left status reads waiting")
	}
}

type fakeBackup map[string]any

func (b fakeBackup) GetValue(name string, _ []byte) (int, uint32, error) {
	if _, ok := b[name]; !ok {
		return 0, 0, registry.ErrNotExist
	}
	return 0, 0, nil
}

func (b fakeBackup) SetStringValue(name, value string) error {
	b[name] = value
	return nil
}

func (b fakeBackup) SetDWordValue(name string, value uint32) error {
	b[name] = value
	return nil
}

func (b fakeBackup) DeleteValue(name string) error {
	if _, ok := b[name]; !ok {
		return registry.ErrNotExist
	}
	delete(b, name)
	return nil
}

func fakeFirewall(t *testing.T, missing string, answer func(script string) (string, error)) *[]string {
	t.Helper()
	shell, check := powershell, firewallMissing
	t.Cleanup(func() { powershell, firewallMissing = shell, check })
	var ran []string
	powershell = func(script string) (string, error) {
		ran = append(ran, script)
		return answer(script)
	}
	firewallMissing = func() string { return missing }
	return &ran
}
