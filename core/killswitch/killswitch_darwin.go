//go:build !ios

package killswitch

import (
	"bytes"
	"encoding/xml"
	"errors"
	"fmt"
	"html"
	"net"
	"net/netip"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
	"syscall"
)

// The stock /etc/pf.conf evaluates every anchor under com.apple, so the rules
// need no change to the main ruleset.
const (
	anchor     = "com.apple/250.MyntraKillSwitch"
	tokenFile  = "/var/run/myntra-killswitch.token"
	bootDaemon = "/Library/LaunchDaemons/io.github.link2theworld.myntra.bootguard.plist"
	bootRules  = "/Library/Application Support/Myntra/boot-guard.conf"
	// Where the Concord edition's Helper keeps its Core (`service/macos.rs`).
	concordDir = "/Library/Application Support/Myntra Concord"
)

var tokenPattern = regexp.MustCompile(`(?m)^Token\s*:\s*(\d+)`)

func pfctl(stdin string, args ...string) (string, error) {
	cmd := exec.Command("/sbin/pfctl", args...)
	if stdin != "" {
		cmd.Stdin = strings.NewReader(stdin)
	}
	var out bytes.Buffer
	cmd.Stdout = &out
	cmd.Stderr = &out
	err := cmd.Run()
	if err != nil {
		return out.String(), fmt.Errorf("pfctl %s: %w: %s", strings.Join(args, " "), err, out.String())
	}
	return out.String(), nil
}

// The core runs setuid root, which is what lets its own sockets pass; an agent
// running as the user does not.
func rules(tun *net.Interface, lan []netip.Prefix, root bool) string {
	var b strings.Builder
	// With state, pf passes a TCP connection by its first packet alone, which
	// would cut every older one between two programs on this Mac.
	fmt.Fprintf(&b, "pass quick on lo0 all no state\n")
	if tun != nil {
		fmt.Fprintf(&b, "pass out quick on %s all\n", tun.Name)
	}
	if root {
		fmt.Fprintf(&b, "pass out quick proto { tcp udp } user root\n")
	}
	for _, server := range dhcpServers {
		if server.Addr().Is6() {
			fmt.Fprintf(&b, "pass out quick inet6 proto udp from any port 546 to %s port 547\n", server)
		} else {
			fmt.Fprintf(&b, "pass out quick inet proto udp from any port 68 to %s port 67\n", server)
		}
	}
	fmt.Fprintf(&b, "pass out quick inet6 proto icmp6 icmp6-type { 133, 135, 136 }\n")
	fmt.Fprintf(&b, "block return out quick proto { tcp udp } to any port 53\n")
	for _, prefix := range lan {
		fmt.Fprintf(&b, "pass out quick to %s\n", prefix)
	}
	fmt.Fprintf(&b, "block return out quick all\n")
	return b.String()
}

// Strict mode boots into the hold, which lets no root process through.
func engage(tun *net.Interface, lan []netip.Prefix, strict bool) error {
	return load(rules(tun, lan, true), lan, !strict)
}

func hold(lan []netip.Prefix) error {
	return load(rules(nil, lan, false), lan, false)
}

func load(ruleset string, lan []netip.Prefix, bootRoot bool) error {
	if _, err := pfctl(ruleset, "-a", anchor, "-f", "-"); err != nil {
		return err
	}
	if err := enable(); err != nil {
		return err
	}
	return installBootGuard(lan, bootRoot)
}

func enable() error {
	if _, err := os.Stat(tokenFile); err == nil {
		return nil
	}
	out, err := pfctl("", "-E")
	if err != nil {
		return err
	}
	match := tokenPattern.FindStringSubmatch(out)
	if match == nil {
		return fmt.Errorf("pfctl -E gave no token: %s", out)
	}
	return os.WriteFile(tokenFile, []byte(match[1]), 0o600)
}

func open(lan []netip.Prefix, strict bool) error {
	if _, err := pfctl("", "-a", anchor, "-F", "all"); err != nil {
		return err
	}
	return installBootGuard(lan, !strict)
}

// pf forgets every rule at a restart, so launchd loads the block back at boot.
// It skips an app that is gone, since a deleted app has no way to lift it.
func installBootGuard(lan []netip.Prefix, root bool) error {
	exe, err := os.Executable()
	if err != nil {
		return fmt.Errorf("%w: %v", ErrNoBootGuard, err)
	}
	core, err := BundledCore(exe)
	if err != nil {
		return fmt.Errorf("%w: %v", ErrNoBootGuard, err)
	}
	if err := writeRootFile(bootRules, rules(nil, lan, root)); err != nil {
		return fmt.Errorf("%w: %v", ErrNoBootGuard, err)
	}
	if err := writeRootFile(bootDaemon, launchDaemon(bootScript(core))); err != nil {
		return fmt.Errorf("%w: %v", ErrNoBootGuard, err)
	}
	return nil
}

// Strict mode keeps the block for a Core that was moved away.
func bootScript(core string) string {
	return fmt.Sprintf("[ -e %s ] || [ -e %s ] || exit 0\n/sbin/pfctl -E -f /etc/pf.conf\n/sbin/pfctl -a %s -f %s\n",
		shellQuote(core), shellQuote(strictFlag), anchor, shellQuote(bootRules))
}

var bootCorePattern = regexp.MustCompile(`\[ -e (?:&#39;|&apos;)(.+?)(?:&#39;|&apos;) \] \|\|`)

// bootCore is the Core whose edition wrote the boot guard last.
func bootCore(daemon string) string {
	match := bootCorePattern.FindStringSubmatch(daemon)
	if match == nil {
		return ""
	}
	return html.UnescapeString(match[1])
}

func foreign() (bool, error) {
	daemon, err := os.ReadFile(bootDaemon)
	if errors.Is(err, os.ErrNotExist) {
		return false, nil
	}
	if err != nil {
		return false, err
	}
	core := bootCore(string(daemon))
	if filepath.Dir(core) != concordDir {
		return false, nil
	}
	_, err = os.Stat(core)
	return err == nil, nil
}

func installed() (bool, error) {
	_, err := os.Stat(bootDaemon)
	if errors.Is(err, os.ErrNotExist) {
		return false, nil
	}
	return err == nil, err
}

func removeBootGuard() error {
	var errs []error
	for _, path := range []string{bootDaemon, bootRules} {
		if err := os.Remove(path); err != nil && !errors.Is(err, os.ErrNotExist) {
			errs = append(errs, err)
		}
	}
	return errors.Join(errs...)
}

func launchDaemon(script string) string {
	var escaped bytes.Buffer
	_ = xml.EscapeText(&escaped, []byte(script))
	return `<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key>
	<string>io.github.link2theworld.myntra.bootguard</string>
	<key>ProgramArguments</key>
	<array>
		<string>/bin/sh</string>
		<string>-c</string>
		<string>` + escaped.String() + `</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
</dict>
</plist>
`
}

func rootOnly(dir string) error {
	for {
		info, err := os.Lstat(dir)
		if err != nil {
			return err
		}
		stat, ok := info.Sys().(*syscall.Stat_t)
		if !info.IsDir() || !ok || stat.Uid != 0 || info.Mode().Perm()&0o022 != 0 {
			return fmt.Errorf("%s is not a directory only root can write", dir)
		}
		parent := filepath.Dir(dir)
		if parent == dir {
			return nil
		}
		dir = parent
	}
}

func shellQuote(s string) string {
	return "'" + strings.ReplaceAll(s, "'", `'\''`) + "'"
}

// launchd runs the script as root at every boot, so neither file nor its
// directory may be one another account can rewrite.
func writeRootFile(path, content string) error {
	dir := filepath.Dir(path)
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	if err := rootOnly(dir); err != nil {
		return err
	}
	if current, err := os.ReadFile(path); err == nil && string(current) == content {
		return nil
	}
	temp := path + ".tmp"
	_ = os.Remove(temp)
	if err := os.WriteFile(temp, []byte(content), 0o644); err != nil {
		return err
	}
	if err := os.Chown(temp, 0, 0); err != nil {
		_ = os.Remove(temp)
		return err
	}
	return os.Rename(temp, path)
}

func release() error {
	if err := removeBootGuard(); err != nil {
		return err
	}
	if _, err := pfctl("", "-a", anchor, "-F", "all"); err != nil {
		return err
	}
	token, err := os.ReadFile(tokenFile)
	if err != nil {
		return nil
	}
	_ = os.Remove(tokenFile)
	_, err = pfctl("", "-X", strings.TrimSpace(string(token)))
	return err
}
