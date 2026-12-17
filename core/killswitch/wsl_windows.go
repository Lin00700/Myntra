package killswitch

import (
	"context"
	"encoding/base64"
	"encoding/binary"
	"errors"
	"fmt"
	"os/exec"
	"path/filepath"
	"slices"
	"strconv"
	"strings"
	"syscall"
	"time"
	"unicode/utf16"

	"golang.org/x/sys/windows"
	"golang.org/x/sys/windows/registry"
)

type wslPolicy struct {
	name  string
	value uint32
}

// WSL 2 in NAT or mirrored mode leaves through the physical adapter without
// meeting a filter here. VirtioProxy (4) opens the guest's connections from a
// host process the filters govern, and these policies outrank .wslconfig.
var (
	modePolicies = []wslPolicy{
		{"AllowNetworkingModeUserSetting", 0},
		{"DefaultNetworkingMode", 4},
	}
	wslPolicies = append(slices.Clone(modePolicies), wslPolicy{"AllowFirewallUserSetting", 0})
)

// WSL containers pick their own networking, NAT included, whatever the policies
// above say, so they are turned off wherever the Hyper-V firewall cannot hold a
// NAT guest back.
var containerPolicy = wslPolicy{"AllowWSLContainer", 0}

const (
	wslPolicyKey = `SOFTWARE\Policies\WSL`
	backupParent = `SOFTWARE\Myntra`
	wslBackupKey = backupParent + `\WSLGuard`
	wslMSIKey    = `SOFTWARE\Microsoft\Windows\CurrentVersion\Lxss\MSI`
	mpssvcKey    = `SYSTEM\CurrentControlSet\Services\MpsSvc\Parameters`
	wslCreator   = "{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}"

	policiesSaved    = "PoliciesSaved"
	pinnedAt         = "PinnedAt"
	containersOff    = "ContainersOff"
	firewallOriginal = "FirewallOriginal"
	firewallBlocked  = "FirewallBlocked"

	hyperVFirewallBuild = 22621
	creatorBlocked      = "True,Block"
)

type firewallCheck int

const (
	firewallUnchecked firewallCheck = iota
	firewallChecking
	firewallOpen
	firewallHeld
)

var (
	// The first WSL that takes DefaultNetworkingMode from policy, and the first
	// that puts its NAT guests behind the Hyper-V firewall.
	policyWSL   = [3]int{2, 5, 1}
	firewallWSL = [3]int{2, 0, 0}

	// A recorded block can be lifted between runs, and a firewall that cannot hold
	// NAT guests back will not start to, so each Core checks the firewall once.
	firewall firewallCheck
)

type backupKey interface {
	GetValue(name string, buf []byte) (n int, valtype uint32, err error)
	SetStringValue(name, value string) error
	SetDWordValue(name string, value uint32) error
	DeleteValue(name string) error
}

func guardWSL() error {
	wsl = WSLState{}
	backup, _, err := registry.CreateKey(registry.LOCAL_MACHINE, wslBackupKey, registry.QUERY_VALUE|registry.SET_VALUE)
	if err != nil {
		return fmt.Errorf("%w: %v", ErrNoWSLGuard, err)
	}
	defer backup.Close()
	policy, _, err := registry.CreateKey(registry.LOCAL_MACHINE, wslPolicyKey, registry.QUERY_VALUE|registry.SET_VALUE)
	if err != nil {
		return fmt.Errorf("%w: %v", ErrNoWSLGuard, err)
	}
	defer policy.Close()
	if err := savePolicies(backup, policy); err != nil {
		return fmt.Errorf("%w: %v", ErrNoWSLGuard, err)
	}
	changed, err := pin(policy, wslPolicies...)
	if err != nil {
		return fmt.Errorf("%w: %v", ErrNoWSLGuard, err)
	}
	if changed {
		if err := backup.SetQWordValue(pinnedAt, uint64(time.Now().Unix())); err != nil {
			return fmt.Errorf("%w: %v", ErrNoWSLGuard, err)
		}
	}

	answer := guardFirewall()
	switch answer {
	case firewallHeld:
		err = liftContainerBan(policy, backup)
	case firewallOpen:
		err = banContainers(policy, backup)
	}
	if err != nil {
		return fmt.Errorf("%w: %v", ErrNoWSLGuard, err)
	}
	version, installed := wslVersion()
	wsl = WSLState{Coverage: coverage(version, installed, answer == firewallHeld), PinnedAt: pinTime(backup)}
	return nil
}

// PowerShell takes seconds and every guard call waits on mu, so the check runs
// off it; until it lands, the container policy stays as it was and WSL() waits.
func guardFirewall() firewallCheck {
	if firewall == firewallUnchecked {
		firewall = firewallChecking
		wslSettling = make(chan struct{})
		Background(func() error { return settleFirewall(checkRecordedFirewall, guardWSL) })
	}
	return firewall
}

func settleFirewall(check func() (bool, error), reguard func() error) error {
	defer settledFirewall()
	held, err := checkOnce(check)
	mu.Lock()
	defer mu.Unlock()
	firewall = firewallOpen
	if held {
		firewall = firewallHeld
	}
	return errors.Join(err, reguard())
}

func checkOnce(check func() (bool, error)) (held bool, err error) {
	defer func() {
		if p := recover(); p != nil {
			held, err = false, fmt.Errorf("%w: %v", ErrNoWSLFirewall, p)
		}
	}()
	return check()
}

func settledFirewall() {
	mu.Lock()
	defer mu.Unlock()
	if wslSettling != nil {
		close(wslSettling)
		wslSettling = nil
	}
}

func checkRecordedFirewall() (bool, error) {
	backup, _, err := registry.CreateKey(registry.LOCAL_MACHINE, wslBackupKey, registry.QUERY_VALUE|registry.SET_VALUE)
	if err != nil {
		return false, fmt.Errorf("%w: %v", ErrNoWSLFirewall, err)
	}
	defer backup.Close()
	return checkFirewall(backup)
}

func checkFirewall(backup backupKey) (bool, error) {
	if hasValue(backup, firewallBlocked) {
		if blockHolds() {
			return true, nil
		}
		if err := backup.DeleteValue(firewallBlocked); err != nil {
			return false, fmt.Errorf("%w: %v", ErrNoWSLFirewall, err)
		}
	}
	if err := blockWSLNAT(backup); err != nil {
		return false, err
	}
	return true, nil
}

func savePolicies(backup, policy registry.Key) error {
	if hasValue(backup, policiesSaved) {
		return nil
	}
	for _, p := range append(slices.Clone(wslPolicies), containerPolicy) {
		if value, kind, err := policy.GetIntegerValue(p.name); err == nil && kind == registry.DWORD {
			if err := backup.SetDWordValue(p.name, uint32(value)); err != nil {
				return err
			}
		}
	}
	return backup.SetDWordValue(policiesSaved, 1)
}

// WSL reads its policies as DWORDs only, so any other type is rewritten.
func pin(policy registry.Key, policies ...wslPolicy) (changed bool, err error) {
	for _, p := range policies {
		if value, kind, err := policy.GetIntegerValue(p.name); err == nil && kind == registry.DWORD && value == uint64(p.value) {
			continue
		}
		if err := policy.SetDWordValue(p.name, p.value); err != nil {
			return changed, err
		}
		changed = true
	}
	return changed, nil
}

func banContainers(policy, backup registry.Key) error {
	changed, err := pin(policy, containerPolicy)
	if err != nil || !changed {
		return err
	}
	return backup.SetDWordValue(containersOff, 1)
}

// Only a ban this guard wrote is lifted, so one an administrator set stays.
func liftContainerBan(policy, backup registry.Key) error {
	if !hasValue(backup, containersOff) {
		return nil
	}
	if err := restore(policy, backup, containerPolicy); err != nil {
		return err
	}
	return backup.DeleteValue(containersOff)
}

// A value someone changed since the guard wrote it is theirs, so it stays.
func restore(policy, backup registry.Key, p wslPolicy) error {
	if value, kind, err := policy.GetIntegerValue(p.name); err != nil || kind != registry.DWORD || value != uint64(p.value) {
		return nil
	}
	if value, _, err := backup.GetIntegerValue(p.name); err == nil {
		return policy.SetDWordValue(p.name, uint32(value))
	}
	if err := policy.DeleteValue(p.name); err != nil && !errors.Is(err, registry.ErrNotExist) {
		return err
	}
	return nil
}

func pinTime(backup registry.Key) time.Time {
	seconds, _, err := backup.GetIntegerValue(pinnedAt)
	if err != nil {
		return time.Time{}
	}
	at := time.Unix(int64(seconds), 0)
	if at.Before(time.Now().Add(-windows.DurationSinceBoot())) {
		return time.Time{}
	}
	return at
}

// The Store WSL's MSI records its version; the inbox WSL and the first Store
// builds, older than the policies and the Hyper-V firewall, record none.
func wslVersion() (version [3]int, installed bool) {
	if key, err := registry.OpenKey(registry.LOCAL_MACHINE, wslMSIKey, registry.QUERY_VALUE); err == nil {
		defer key.Close()
		if text, _, err := key.GetStringValue("Version"); err == nil {
			return parseVersion(text), true
		}
		return [3]int{}, true
	}
	for _, service := range []string{"WSLService", "LxssManager"} {
		if key, err := registry.OpenKey(registry.LOCAL_MACHINE, `SYSTEM\CurrentControlSet\Services\`+service, registry.QUERY_VALUE); err == nil {
			key.Close()
			return [3]int{}, true
		}
	}
	return [3]int{}, false
}

func parseVersion(text string) [3]int {
	var version [3]int
	for i, part := range strings.SplitN(strings.TrimSpace(text), ".", 4) {
		if i == len(version) {
			break
		}
		number, err := strconv.Atoi(part)
		if err != nil {
			return [3]int{}
		}
		version[i] = number
	}
	return version
}

func atLeast(version, minimum [3]int) bool {
	return slices.Compare(version[:], minimum[:]) >= 0
}

func coverage(version [3]int, installed, blocked bool) string {
	if !installed || atLeast(version, policyWSL) || blocked && atLeast(version, firewallWSL) {
		return WSLCovered
	}
	return WSLOutdated
}

// A guest that still comes up in NAT, from a WSL container or a WSL too old for
// the policies, finds the Hyper-V firewall closed. WSL registers its creator
// only when it first starts a NAT or mirrored guest, so the guard does it first.
func blockWSLNAT(backup backupKey) error {
	if reason := firewallMissing(); reason != "" {
		return fmt.Errorf("%w: %s", ErrNoWSLFirewall, reason)
	}
	if !hasValue(backup, firewallOriginal) {
		state, err := powershell(registerCreator)
		if err != nil {
			return fmt.Errorf("%w: %v", ErrNoWSLFirewall, err)
		}
		if state == "no-v2" {
			return fmt.Errorf("%w: this Windows has only the first Hyper-V firewall, which skips NAT guests", ErrNoWSLFirewall)
		}
		if _, _, err := parseFirewallState(state); err != nil {
			return fmt.Errorf("%w: %v", ErrNoWSLFirewall, err)
		}
		if err := backup.SetStringValue(firewallOriginal, state); err != nil {
			return fmt.Errorf("%w: %v", ErrNoWSLFirewall, err)
		}
	}
	active, err := powershell(blockCreator)
	if err != nil {
		return fmt.Errorf("%w: %v", ErrNoWSLFirewall, err)
	}
	if active != creatorBlocked {
		return fmt.Errorf("%w: the setting in effect stays %q", ErrNoWSLFirewall, active)
	}
	if err := backup.SetDWordValue(firewallBlocked, 1); err != nil {
		return fmt.Errorf("%w: %v", ErrNoWSLFirewall, err)
	}
	return nil
}

func blockHolds() bool {
	if firewallMissing() != "" {
		return false
	}
	active, err := powershell(readCreator("ActiveStore"))
	return err == nil && active == creatorBlocked
}

var firewallMissing = func() string {
	if build := windows.RtlGetVersion().BuildNumber; build < hyperVFirewallBuild {
		return fmt.Sprintf("Windows build %d has no Hyper-V firewall", build)
	}
	if key, err := registry.OpenKey(registry.LOCAL_MACHINE, mpssvcKey, registry.QUERY_VALUE); err == nil {
		defer key.Close()
		if value, _, err := key.GetIntegerValue("HyperVFirewallDisable"); err == nil && value == 1 {
			return "the Hyper-V firewall is turned off"
		}
	}
	return ""
}

var (
	registerCreator = fmt.Sprintf(`$id = '%s'
try { $null = CimCmdlets\Get-CimInstance -Namespace root/standardcimv2 -ClassName MSFT_NetFirewallHyperVProfile } catch { 'no-v2'; return }
try { $null = NetSecurity\Get-NetFirewallHyperVVMCreator -VMCreatorId $id }
catch {
	try { $null = CimCmdlets\Invoke-CimMethod -Namespace root/standardcimv2 -ClassName MSFT_NetFirewallHyperVVMCreator -MethodName RegisterHyperVVMCreator -Arguments @{ VMCreatorId = $id; FriendlyName = 'WSL' } } catch {}
}
`, wslCreator) + readCreator("PersistentStore")

	blockCreator = fmt.Sprintf(`$id = '%s'
NetSecurity\Set-NetFirewallHyperVVMSetting -PolicyStore PersistentStore -Name $id -Enabled True -DefaultOutboundAction Block
`, wslCreator) + readCreator("ActiveStore")
)

func readCreator(store string) string {
	return fmt.Sprintf(`$s = NetSecurity\Get-NetFirewallHyperVVMSetting -PolicyStore %s -Name '%s'
"$($s.Enabled),$($s.DefaultOutboundAction)"`, store, wslCreator)
}

func removeWSLGuard() error {
	backup, err := registry.OpenKey(registry.LOCAL_MACHINE, wslBackupKey, registry.QUERY_VALUE)
	if errors.Is(err, registry.ErrNotExist) {
		return nil
	}
	if err != nil {
		return err
	}
	var firewallErr, policyErr error
	if original, _, err := backup.GetStringValue(firewallOriginal); err == nil {
		firewallErr = restoreFirewall(original)
	}
	if hasValue(backup, policiesSaved) {
		// WSL put back in NAT behind a Hyper-V firewall that still blocks would have no network.
		policyErr = restoreWSLPolicies(backup, firewallErr != nil)
	}
	backup.Close()
	if err := errors.Join(firewallErr, policyErr); err != nil {
		return err
	}
	if err := registry.DeleteKey(registry.LOCAL_MACHINE, wslBackupKey); err != nil {
		return err
	}
	return deleteIfEmpty(registry.LOCAL_MACHINE, backupParent)
}

func restoreFirewall(original string) error {
	current, err := powershell(readCreator("PersistentStore"))
	if err != nil {
		return err
	}
	args, err := creatorRestore(original, current)
	if err != nil || len(args) == 0 {
		return err
	}
	_, err = powershell(fmt.Sprintf(`NetSecurity\Set-NetFirewallHyperVVMSetting -PolicyStore PersistentStore -Name '%s' %s`, wslCreator, strings.Join(args, " ")))
	return err
}

// A field someone changed since the guard blocked it is theirs, so it stays.
func creatorRestore(original, current string) ([]string, error) {
	enabled, outbound, err := parseFirewallState(original)
	if err != nil {
		return nil, err
	}
	nowEnabled, nowOutbound, err := parseFirewallState(current)
	if err != nil {
		return nil, err
	}
	var args []string
	if nowEnabled == "True" && enabled != "True" {
		args = append(args, "-Enabled", enabled)
	}
	if nowOutbound == "Block" && outbound != "Block" {
		args = append(args, "-DefaultOutboundAction", outbound)
	}
	return args, nil
}

func restoreWSLPolicies(backup registry.Key, keepMode bool) error {
	policy, err := registry.OpenKey(registry.LOCAL_MACHINE, wslPolicyKey, registry.QUERY_VALUE|registry.SET_VALUE)
	if errors.Is(err, registry.ErrNotExist) {
		return nil
	}
	if err != nil {
		return err
	}
	policies := slices.Clone(wslPolicies)
	if keepMode {
		policies = slices.DeleteFunc(policies, func(p wslPolicy) bool { return slices.Contains(modePolicies, p) })
	}
	if hasValue(backup, containersOff) {
		policies = append(policies, containerPolicy)
	}
	for _, p := range policies {
		if err := restore(policy, backup, p); err != nil {
			policy.Close()
			return err
		}
	}
	policy.Close()
	return deleteIfEmpty(registry.LOCAL_MACHINE, wslPolicyKey)
}

func deleteIfEmpty(root registry.Key, path string) error {
	key, err := registry.OpenKey(root, path, registry.QUERY_VALUE|registry.ENUMERATE_SUB_KEYS)
	if errors.Is(err, registry.ErrNotExist) {
		return nil
	}
	if err != nil {
		return err
	}
	info, err := key.Stat()
	key.Close()
	if err != nil || info.ValueCount > 0 || info.SubKeyCount > 0 {
		return err
	}
	return registry.DeleteKey(root, path)
}

func hasValue(key backupKey, name string) bool {
	_, _, err := key.GetValue(name, nil)
	return err == nil
}

func parseFirewallState(state string) (enabled, outbound string, err error) {
	enabled, outbound, ok := strings.Cut(strings.TrimSpace(state), ",")
	if !ok || !slices.Contains([]string{"True", "False", "NotConfigured"}, enabled) ||
		!slices.Contains([]string{"Allow", "Block", "NotConfigured"}, outbound) {
		return "", "", fmt.Errorf("unexpected Hyper-V firewall state %q", state)
	}
	return enabled, outbound, nil
}

// Redirected, PowerShell writes progress and other streams to stderr as CLIXML.
// It gets none of the caller's environment, which under an elevated uninstaller
// is the user's and could point it at modules the user wrote. As it starts it puts
// Program Files' modules back in PSModulePath, and searching those can outlast the
// timeout, so the script sets the path again.
var powershell = func(script string) (string, error) {
	system, err := windows.GetSystemDirectory()
	if err != nil {
		return "", err
	}
	modules := filepath.Join(system, "WindowsPowerShell", "v1.0", "Modules")
	ctx, cancel := context.WithTimeout(context.Background(), time.Minute)
	defer cancel()
	cmd := exec.CommandContext(ctx, filepath.Join(system, "WindowsPowerShell", "v1.0", "powershell.exe"),
		"-NoProfile", "-NonInteractive", "-EncodedCommand",
		encodeCommand("$env:PSModulePath = '"+modules+"'; $ProgressPreference = 'SilentlyContinue'; $ErrorActionPreference = 'Stop'; "+script))
	root := filepath.Dir(system)
	cmd.Env = []string{
		"SystemRoot=" + root,
		"windir=" + root,
		"PSModulePath=" + modules,
	}
	cmd.SysProcAttr = &syscall.SysProcAttr{HideWindow: true, CreationFlags: windows.CREATE_NO_WINDOW}
	var stderr strings.Builder
	cmd.Stderr = &stderr
	out, err := cmd.Output()
	if err != nil {
		return "", fmt.Errorf("%v: %s", err, strings.TrimSpace(stderr.String()))
	}
	return strings.TrimSpace(string(out)), nil
}

func encodeCommand(script string) string {
	units := utf16.Encode([]rune(script))
	raw := make([]byte, 2*len(units))
	for i, unit := range units {
		binary.LittleEndian.PutUint16(raw[2*i:], unit)
	}
	return base64.StdEncoding.EncodeToString(raw)
}
