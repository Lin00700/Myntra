package core

import (
	"net/netip"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"testing"

	"core/killswitch"

	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	LC "github.com/metacubex/mihomo/listener/config"
	"github.com/metacubex/mihomo/tunnel"
)

func withLockdown(t *testing.T) {
	t.Helper()
	setLockdown(true)
	t.Cleanup(func() { setLockdown(false) })
}

const leakyProfile = `
mode: global
ipv6: true
external-controller: 127.0.0.1:9090
listeners:
  - {name: back-door, type: mixed, port: 17890}
proxies:
  - {name: node-a, type: socks5, server: 192.0.2.1, port: 1080}
  - {name: escape, type: direct}
proxy-groups:
  - {name: Myntra, type: select, proxies: [DIRECT]}
rules:
  - MATCH,DIRECT
dns:
  enable: true
  enhanced-mode: redir-host
  nameserver: [system://]
ntp: {enable: true, server: 203.0.113.11, write-to-system: true}
tun:
  enable: false
  strict-route: false
  route-exclude-address: [192.168.0.0/16, 8.8.8.0/24]
  exclude-interface: [Ethernet]
`

func loadLockedProfile(t *testing.T, profile string) *config.Config {
	t.Helper()
	path := filepath.Join(t.TempDir(), "config.yaml")
	if err := os.WriteFile(path, []byte(profile), 0o600); err != nil {
		t.Fatalf("write config: %v", err)
	}
	cfg, err := loadConfig(path)
	if err != nil {
		t.Fatalf("loadConfig = %v", err)
	}
	return cfg
}

func TestLockdownReplacesEverythingButTheNodes(t *testing.T) {
	withLockdown(t)

	cfg := loadLockedProfile(t, leakyProfile)

	if cfg.General.Mode != tunnel.Rule {
		t.Errorf("mode = %v, want rule", cfg.General.Mode)
	}
	if cfg.Controller.ExternalController != "" {
		t.Errorf("external controller = %q, want closed", cfg.Controller.ExternalController)
	}
	if len(cfg.Listeners) != 0 {
		t.Errorf("listeners = %v, want none", cfg.Listeners)
	}
	last := cfg.Rules[len(cfg.Rules)-1]
	if last.RuleType() != C.MATCH || last.Adapter() != lockdownGroup {
		t.Errorf("last rule = %s,%s, want MATCH,%s", last.RuleType(), last.Adapter(), lockdownGroup)
	}
	for _, rule := range cfg.Rules {
		if rule.RuleType() == C.GEOSITE {
			t.Errorf("global routing carries %s,%s", rule.RuleType(), rule.Payload())
		}
	}
	if cfg.General.IPv6 || cfg.DNS.IPv6 {
		t.Errorf("ipv6 = %v, dns ipv6 = %v, want both off", cfg.General.IPv6, cfg.DNS.IPv6)
	}
	if cfg.DNS.EnhancedMode != C.DNSFakeIP {
		t.Errorf("dns = %v, want fake-ip so proxied names reach the server unresolved", cfg.DNS.EnhancedMode)
	}
	if cfg.NTP.Enable || cfg.NTP.WriteToSystem {
		t.Errorf("ntp enable %v write-to-system %v, want both off", cfg.NTP.Enable, cfg.NTP.WriteToSystem)
	}
}

func TestLockdownForcesTheTunAndCapturesIPv6(t *testing.T) {
	withLockdown(t)

	tun := loadLockedProfile(t, leakyProfile).General.Tun

	if !tun.Enable || !tun.AutoRoute || !tun.StrictRoute {
		t.Errorf("tun enable %v auto-route %v strict-route %v, want all on", tun.Enable, tun.AutoRoute, tun.StrictRoute)
	}
	if !tun.DisableICMPForwarding {
		t.Error("ICMP forwarding is on, so a ping to a real address leaves the Core directly")
	}
	if !slices.Contains(tun.Inet6Address, tunInet6) {
		t.Errorf("inet6 = %v, want %s so IPv6 enters the TUN", tun.Inet6Address, tunInet6)
	}
	if want := []netip.Prefix{netip.MustParsePrefix("192.168.0.0/16")}; !slices.Equal(tun.RouteExcludeAddress, want) {
		t.Errorf("route-exclude = %v, want only the LAN %v", tun.RouteExcludeAddress, want)
	}
	if len(tun.ExcludeInterface) != 0 {
		t.Errorf("exclude-interface = %v, want none", tun.ExcludeInterface)
	}
}

func TestLockdownKeepsICMPForwardingOffWhenTheTunIsPatched(t *testing.T) {
	withLockdown(t)

	tun := LC.Tun{Enable: true}
	lockdownTun(&tun)

	if !tun.DisableICMPForwarding {
		t.Error("a live TUN patch turned ICMP forwarding back on")
	}
}

func TestLockdownGroupHoldsOnlyRealNodes(t *testing.T) {
	withLockdown(t)
	raw := config.DefaultRawConfig()
	raw.Proxy = []map[string]any{
		{"name": "node-a", "type": "naive"},
		{"name": "escape", "type": "direct"},
		{"name": "drop", "type": "reject"},
	}

	group := lockdownGroupMapping(raw)

	if got := group["proxies"]; !slices.Equal(got.([]string), []string{"node-a"}) {
		t.Errorf("members = %v, want only node-a", got)
	}
	if group["empty-fallback"] != "REJECT" {
		t.Errorf("empty-fallback = %v, want REJECT rather than COMPATIBLE, which dials direct", group["empty-fallback"])
	}
}

func TestLockdownRejectsEverythingWithoutNodes(t *testing.T) {
	withLockdown(t)

	group := lockdownGroupMapping(config.DefaultRawConfig())

	if got := group["proxies"]; !slices.Equal(got.([]string), []string{"REJECT"}) {
		t.Errorf("members = %v, want REJECT", got)
	}
}

func TestLockdownRoutingFollowsTheHostMode(t *testing.T) {
	if routingOf(tunnel.Global) != routingGlobal || routingOf(tunnel.Direct) != routingGlobal {
		t.Error("global and direct must both route everything through the proxy")
	}
	if routingOf(tunnel.Rule) != routingChina {
		t.Error("rule mode is Myntra's China-direct routing")
	}
	china := parsedLockdownRules(t, routingChina)
	hasGeoSite := slices.ContainsFunc(china, func(rule C.Rule) bool {
		return rule.RuleType() == C.GEOSITE && rule.Payload() == "cn" && rule.Adapter() == "DIRECT"
	})
	last := china[len(china)-1]
	if !hasGeoSite || last.RuleType() != C.MATCH || last.Adapter() != lockdownGroup {
		t.Errorf("china rules missing embedded cn geosite or trailing MATCH,%s", lockdownGroup)
	}
}

func TestLockdownGlobalRoutingRejectsTheLANThenTakesTheProxy(t *testing.T) {
	want := []string{
		"IP-CIDR6,::/0,REJECT,no-resolve",
		"IP-CIDR,0.0.0.0/8,DIRECT,no-resolve",
		"IP-CIDR,10.0.0.0/8,REJECT,no-resolve",
		"IP-CIDR,127.0.0.0/8,DIRECT,no-resolve",
		"IP-CIDR,169.254.0.0/16,REJECT,no-resolve",
		"IP-CIDR,172.16.0.0/12,REJECT,no-resolve",
		"IP-CIDR,192.168.0.0/16,REJECT,no-resolve",
		"IP-CIDR,224.0.0.0/4,REJECT,no-resolve",
		"IP-CIDR,255.255.255.255/32,REJECT,no-resolve",
		"NETWORK,UDP," + udpCarrierName,
		"MATCH," + lockdownGroup,
	}

	if got := lockdownRules(routingGlobal); !slices.Equal(got, want) {
		t.Errorf("global rules = %v, want %v", got, want)
	}
}

func TestLockdownRejectsTheLANOnlyWhereAnAllowListCanReopenIt(t *testing.T) {
	previous := lanRejected
	t.Cleanup(func() { lanRejected = previous })
	nas := &C.Metadata{NetWork: C.TCP, DstIP: netip.MustParseAddr("192.168.1.10"), DstPort: 445}

	for _, test := range []struct {
		rejected bool
		want     string
	}{{rejected: true, want: "REJECT"}, {rejected: false, want: "DIRECT"}} {
		lanRejected = test.rejected

		if got := routeOf(parsedLockdownRules(t, routingGlobal), nas); got != test.want {
			t.Errorf("lanRejected %t: %s goes %q, want %q", test.rejected, nas.RemoteAddress(), got, test.want)
		}
		if rules := lockdownRules(routingGlobal); rules[0] != "IP-CIDR6,::/0,REJECT,no-resolve" {
			t.Errorf("lanRejected %t: rules = %v, want IPv6 rejected first", test.rejected, rules)
		}
	}
}

func TestLockdownSendsTheAllowedLANDirectBeforeRejectingTheRest(t *testing.T) {
	previous := allowedLAN.Load()
	t.Cleanup(func() { allowedLAN.Store(previous) })
	lan, err := killswitch.ParseLAN([]string{"192.168.1.10", "fd00::/8"})
	if err != nil {
		t.Fatal(err)
	}
	allowedLAN.Store(&lan)

	rules := lockdownRules(routingGlobal)
	direct := slices.Index(rules, "IP-CIDR,192.168.1.10/32,DIRECT,no-resolve")
	reject := slices.Index(rules, "IP-CIDR,192.168.0.0/16,REJECT,no-resolve")
	if direct < 0 || reject < 0 || direct > reject {
		t.Errorf("rules = %v, want the allowed host DIRECT ahead of its range's REJECT", rules)
	}
	if slices.ContainsFunc(rules, func(rule string) bool { return strings.Contains(rule, "fd00::") }) {
		t.Errorf("rules = %v, want IPv6 entries left to the IPv6 REJECT", rules)
	}
}

func TestLockdownChinaRulesFollowTheAllowedLAN(t *testing.T) {
	withEmptyHomeDir(t)
	previous := allowedLAN.Load()
	t.Cleanup(func() { allowedLAN.Store(previous) })
	lan, err := killswitch.ParseLAN([]string{"192.168.1.10", "10.1.2.3/16", "fd00::/8"})
	if err != nil {
		t.Fatal(err)
	}
	allowedLAN.Store(&lan)

	china := parsedLockdownRules(t, routingChina)
	geosite := slices.IndexFunc(china, func(rule C.Rule) bool {
		return rule.RuleType() == C.GEOSITE && rule.Payload() == "cn"
	})
	lanEnd := len(lockdownLanRules())
	if geosite != lanEnd+len(safeguardRuleLines()) {
		t.Fatalf("China rules start at %d, want after the %d LAN and %d safeguard rules", geosite, lanEnd, len(safeguardRuleLines()))
	}
	for _, rule := range china[:lanEnd] {
		if rule.RuleType() != C.IPCIDR {
			t.Errorf("LAN block holds %s,%s", rule.RuleType(), rule.Payload())
		}
	}
	var lastLocal netip.Prefix
	for _, prefix := range localPrefixes {
		if prefix.Addr().Is4() {
			lastLocal = prefix
		}
	}
	if last := china[lanEnd-1]; last.Payload() != lastLocal.String() {
		t.Errorf("last LAN rule is %s, want the last local prefix %s", last.Payload(), lastLocal)
	}
	if last := china[geosite-1]; last.Adapter() != safeguardGroup {
		t.Errorf("rule before the China ones is %s,%s, want a Safeguard one", last.RuleType(), last.Payload())
	}
}

func TestLANAllowListTakesOnlyLocalNetworks(t *testing.T) {
	for _, entry := range []string{"8.8.8.8", "1.0.0.0/8", "0.0.0.0/0", "::/0", "2001:db8::1", "nonsense", "10.0.0.0/7"} {
		if _, err := killswitch.ParseLAN([]string{entry}); err == nil {
			t.Errorf("%q was accepted", entry)
		}
	}
	lan, err := killswitch.ParseLAN([]string{" 192.168.1.10 ", "192.168.1.10/32", "10.1.2.3/16", "fe80::1"})
	if err != nil {
		t.Fatal(err)
	}
	want := []netip.Prefix{
		netip.MustParsePrefix("192.168.1.10/32"),
		netip.MustParsePrefix("10.1.0.0/16"),
		netip.MustParsePrefix("fe80::1/128"),
	}
	if !slices.Equal(lan, want) {
		t.Errorf("lan = %v, want %v", lan, want)
	}
}

func TestLockdownChinaRoutingListsTencentOverseasDirect(t *testing.T) {
	if len(as132203Prefixes) == 0 {
		t.Fatal("no AS132203 prefixes")
	}
	for _, text := range as132203Prefixes {
		prefix, err := netip.ParsePrefix(text)
		if err != nil || !prefix.Addr().Is4() || prefix != prefix.Masked() {
			t.Errorf("AS132203 prefix %q is not a masked IPv4 prefix", text)
		}
	}

	china := parsedLockdownRules(t, routingChina)

	udp := slices.IndexFunc(china, func(rule C.Rule) bool {
		return rule.RuleType() == C.Network && rule.Adapter() == udpCarrierName
	})
	asIdx := slices.IndexFunc(china, func(rule C.Rule) bool {
		return rule.RuleType() == C.IPCIDR && rule.Payload() == "AS132203" && rule.Adapter() == "DIRECT"
	})
	if asIdx < 0 || asIdx > udp {
		t.Errorf("AS132203 rule sits at %d, want it before the UDP carrier at %d", asIdx, udp)
	}
}

func withEmptyHomeDir(t *testing.T) string {
	t.Helper()
	home := t.TempDir()
	previous := C.Path.HomeDir()
	C.SetHomeDir(home)
	t.Cleanup(func() { C.SetHomeDir(previous) })
	return home
}

func parsedLockdownRules(t *testing.T, r routing) []C.Rule {
	t.Helper()
	rules, err := parseLockdownRules(r)
	if err != nil {
		t.Fatalf("routing %d: %v", r, err)
	}
	return rules
}

func routeOf(rules []C.Rule, metadata *C.Metadata) string {
	for _, rule := range rules {
		if matched, adapter := rule.Match(metadata, C.RuleMatchHelper{}); matched {
			return adapter
		}
	}
	return ""
}

func TestLockdownChinaRoutingDialsTencentOverseasDirect(t *testing.T) {
	withEmptyHomeDir(t)
	china := parsedLockdownRules(t, routingChina)
	global := parsedLockdownRules(t, routingGlobal)
	tencent := []*C.Metadata{{NetWork: C.TCP, Host: "rumt-sg.com", DstPort: 443}}
	for _, text := range as132203Prefixes {
		addr := netip.MustParsePrefix(text).Addr()
		tencent = append(tencent, &C.Metadata{NetWork: C.TCP, DstIP: addr, DstPort: 443})
	}

	for _, metadata := range tencent {
		if got := routeOf(china, metadata); got != "DIRECT" {
			t.Errorf("china routes %s to %q, want DIRECT", metadata.RemoteAddress(), got)
		}
		if got := routeOf(global, metadata); got != lockdownGroup {
			t.Errorf("global routes %s to %q, want %s", metadata.RemoteAddress(), got, lockdownGroup)
		}
	}
	elsewhere := &C.Metadata{NetWork: C.TCP, DstIP: netip.MustParseAddr("192.0.2.1"), DstPort: 443}
	if got := routeOf(china, elsewhere); got != lockdownGroup {
		t.Errorf("china routes %s to %q, want %s", elsewhere.RemoteAddress(), got, lockdownGroup)
	}
}

func TestLockdownKeepsOnlyLocalExclusions(t *testing.T) {
	got := keepLocalPrefixes([]netip.Prefix{
		netip.MustParsePrefix("10.1.0.0/16"),
		netip.MustParsePrefix("0.0.0.0/0"),
		netip.MustParsePrefix("1.1.1.1/32"),
		netip.MustParsePrefix("fe80::/64"),
	})

	want := []netip.Prefix{netip.MustParsePrefix("10.1.0.0/16"), netip.MustParsePrefix("fe80::/64")}
	if !slices.Equal(got, want) {
		t.Errorf("kept = %v, want %v", got, want)
	}
}
