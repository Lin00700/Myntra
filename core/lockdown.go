package core

import (
	"fmt"
	"net/netip"
	"os"
	"runtime"
	"slices"
	"strings"
	"sync/atomic"

	"core/killswitch"

	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/features"
	LC "github.com/metacubex/mihomo/listener/config"
	R "github.com/metacubex/mihomo/rules"
	RC "github.com/metacubex/mihomo/rules/common"
	RW "github.com/metacubex/mihomo/rules/wrapper"
	"github.com/metacubex/mihomo/tunnel"
)

// A profile contributes its nodes and the rules that pin sites to them
// (pinned_rules.go): its other rules, DNS, TUN, inbounds and controller are
// replaced here, before and after parsing.

const lockdownGroup = "Myntra"

type routing int32

const (
	routingGlobal routing = iota
	routingChina
)

var (
	currentRouting atomic.Int32
	lockdownOn     atomic.Bool
)

func setLockdown(on bool) {
	lockdownOn.Store(on)
	tunnel.FailClosed.Store(on)
}

// The host's mode picks the routing; the tunnel itself only ever runs Rule, so
// neither Global (whose GLOBAL group starts at DIRECT) nor Direct can leak.
func routingOf(mode tunnel.TunnelMode) routing {
	if mode == tunnel.Rule {
		return routingChina
	}
	return routingGlobal
}

var tunInet6 = netip.MustParsePrefix("fdfe:dcba:9876::1/126")

var localPrefixes = []netip.Prefix{
	netip.MustParsePrefix("0.0.0.0/8"),
	netip.MustParsePrefix("10.0.0.0/8"),
	netip.MustParsePrefix("127.0.0.0/8"),
	netip.MustParsePrefix("169.254.0.0/16"),
	netip.MustParsePrefix("172.16.0.0/12"),
	netip.MustParsePrefix("192.168.0.0/16"),
	netip.MustParsePrefix("224.0.0.0/4"),
	netip.MustParsePrefix("255.255.255.255/32"),
	netip.MustParsePrefix("fc00::/7"),
	netip.MustParsePrefix("fe80::/10"),
	netip.MustParsePrefix("ff00::/8"),
}

func init() {
	setLockdown(true)
	// mihomo drops the TUN's IPv6 address on hosts without global IPv6, and
	// IPv6 that misses the TUN leaves through the physical NIC.
	_ = os.Setenv("SKIP_SYSTEM_IPV6_CHECK", "true")
}

func isLocalPrefix(prefix netip.Prefix) bool {
	return slices.ContainsFunc(localPrefixes, func(local netip.Prefix) bool {
		return local.Bits() <= prefix.Bits() && local.Contains(prefix.Addr())
	})
}

func keepLocalPrefixes(prefixes []netip.Prefix) []netip.Prefix {
	return slices.DeleteFunc(slices.Clone(prefixes), func(prefix netip.Prefix) bool {
		return !isLocalPrefix(prefix)
	})
}

// Android and iOS hand the Core a TUN of their own, and have neither the
// filters nor an allowlist to reopen a device with.
const hostOwnsTun = features.Android || runtime.GOOS == "ios"

var lanRejected = !hostOwnsTun

// lockdownLanRules open the lockdown rules: IPv6 is rejected, the LAN
// allowlist goes direct, and then each IPv4 local prefix goes direct or is
// rejected.
func lockdownLanRules() []string {
	rules := []string{"IP-CIDR6,::/0,REJECT,no-resolve"}
	for _, prefix := range lanAllowList() {
		if prefix.Addr().Is4() {
			rules = append(rules, fmt.Sprintf("IP-CIDR,%s,DIRECT,no-resolve", prefix))
		}
	}
	for _, prefix := range localPrefixes {
		if !prefix.Addr().Is4() {
			continue
		}
		target := "DIRECT"
		if lanRejected && slices.Contains(killswitch.LocalPrefixes, prefix) {
			target = "REJECT"
		}
		rules = append(rules, fmt.Sprintf("IP-CIDR,%s,%s,no-resolve", prefix, target))
	}
	return rules
}

// lockdownLanRuleEnd is the index the safeguarded set occupies in the parsed
// rule list; the China-direct rules follow both. configMu keeps the allowlist
// the same between building the rules and splicing them in.
func lockdownLanRuleEnd() int {
	return len(lockdownLanRules())
}

func chinaDirectRuleIndex() int {
	return lockdownLanRuleEnd() + len(safeguardRuleLines())
}

func lockdownRules(_ routing) []string {
	return append(lockdownLanRules(), "NETWORK,UDP,"+udpCarrierName, "MATCH,"+lockdownGroup)
}

var nonProxyTypes = []string{"direct", "reject", "dns", "pass", "rematch", "compatible", udpCarrierType}

var udpOnlyTypes = []string{"hysteria2", "hysteria", "tuic"}

// A server's hy2 node stays out of the list when a naive node shares that
// server: it still carries the server's UDP.
func pairedUDPNode(proxy map[string]any, naiveServers map[string]bool) bool {
	kind, _ := proxy["type"].(string)
	server, _ := proxy["server"].(string)
	return slices.Contains(udpOnlyTypes, strings.ToLower(kind)) && naiveServers[serverHost(server)]
}

func lockdownGroupMapping(raw *config.RawConfig) map[string]any {
	naiveServers := map[string]bool{}
	for _, proxy := range raw.Proxy {
		kind, _ := proxy["type"].(string)
		server, _ := proxy["server"].(string)
		if strings.EqualFold(kind, "naive") {
			naiveServers[serverHost(server)] = true
		}
	}
	var members []string
	for _, proxy := range raw.Proxy {
		kind, _ := proxy["type"].(string)
		name, _ := proxy["name"].(string)
		if name != "" && !slices.Contains(nonProxyTypes, strings.ToLower(kind)) && !pairedUDPNode(proxy, naiveServers) {
			members = append(members, name)
		}
	}
	group := map[string]any{"name": lockdownGroup, "type": "select", "empty-fallback": "REJECT"}
	if len(raw.ProxyProvider) > 0 {
		group["include-all-providers"] = true
		group["exclude-type"] = "Direct|Reject|RejectDrop|Dns|Pass|Rematch|Compatible"
	} else if len(members) == 0 {
		members = []string{"REJECT"}
	}
	if len(members) > 0 {
		group["proxies"] = members
	}
	return group
}

var (
	remoteNameservers = []string{"https://1.1.1.1/dns-query", "https://8.8.8.8/dns-query"}
	chinaNameservers  = []string{"https://223.5.5.5/dns-query", "https://1.12.12.12/dns-query"}
)

func lockdownDNS() config.RawDNS {
	dns := config.DefaultRawConfig().DNS
	dns.Enable = true
	dns.IPv6 = false
	dns.Listen = ""
	dns.EnhancedMode = C.DNSFakeIP
	dns.FakeIPRange = "198.18.0.1/16"
	dns.FakeIPRange6 = ""
	dns.FakeIPFilter = []string{
		"+.lan", "+.local", "+.localdomain", "+.home.arpa",
		"+.msftconnecttest.com", "+.msftncsi.com",
	}
	dns.RespectRules = true
	dns.NameServer = slices.Clone(remoteNameservers)
	dns.DefaultNameserver = []string{"223.5.5.5", "119.29.29.29"}
	dns.ProxyServerNameserver = slices.Clone(chinaNameservers)
	dns.DirectNameServer = slices.Clone(chinaNameservers)
	dns.Fallback = nil
	dns.NameServerPolicy = safeguardNameServerPolicy()
	dns.ProxyServerNameserverPolicy = nil
	return dns
}

func lockdownRaw(raw *config.RawConfig) {
	if !lockdownOn.Load() {
		return
	}
	r := routingOf(raw.Mode)
	currentRouting.Store(int32(r))

	raw.Mode = tunnel.Rule
	raw.IPv6 = false
	stripGeoConfig(raw)
	raw.ExternalController = ""
	raw.ExternalControllerTLS = ""
	raw.ExternalControllerUnix = ""
	raw.ExternalControllerPipe = ""
	raw.ExternalUI = ""
	raw.ExternalDohServer = ""
	raw.Listeners = nil
	raw.Tunnels = nil
	raw.IPTables = config.RawIPTables{}

	raw.SubRules = nil
	raw.Proxy = slices.DeleteFunc(raw.Proxy, func(proxy map[string]any) bool {
		return proxy["name"] == udpCarrierName || proxy["name"] == safeguardGroup
	})
	raw.ProxyGroup = slices.DeleteFunc(raw.ProxyGroup, func(group map[string]any) bool {
		return group["name"] == lockdownGroup || group["name"] == udpCarrierName || group["name"] == safeguardGroup
	})
	raw.Rule = routedRules(r, pinProfileRules(raw))
	raw.ProxyGroup = append(raw.ProxyGroup, lockdownGroupMapping(raw), safeguardGroupMapping(raw))
	raw.Proxy = append(raw.Proxy, map[string]any{"name": udpCarrierName, "type": udpCarrierType})

	raw.DNS = lockdownDNS()
	raw.Sniffer = config.RawSniffer{}
	// The NTP client dials from the Core straight through the NIC, outside every
	// rule; the system's own clock sync goes through the TUN instead.
	raw.NTP = config.RawNTP{}

	tun := &raw.Tun
	tun.Enable = true
	tun.AutoRoute = true
	tun.StrictRoute = true
	// A forwarded ping leaves the Core straight from the NIC, outside every rule.
	tun.DisableICMPForwarding = true
	tun.AutoDetectInterface = true
	tun.DNSHijack = []string{"any:53", "tcp://any:53"}
	tun.Inet6Address = []netip.Prefix{tunInet6}
	tun.RouteAddress = nil
	tun.RouteAddressSet = nil
	tun.Inet4RouteAddress = nil
	tun.Inet6RouteAddress = nil
	tun.RouteExcludeAddressSet = nil
	tun.RouteExcludeAddress = keepLocalPrefixes(tun.RouteExcludeAddress)
	tun.Inet4RouteExcludeAddress = keepLocalPrefixes(tun.Inet4RouteExcludeAddress)
	tun.Inet6RouteExcludeAddress = keepLocalPrefixes(tun.Inet6RouteExcludeAddress)
	tun.IncludeInterface = nil
	tun.ExcludeInterface = nil
	tun.IncludeUID = nil
	tun.IncludeUIDRange = nil
	tun.ExcludeUID = nil
	tun.ExcludeUIDRange = nil
	tun.ExcludeSrcPort = nil
	tun.ExcludeSrcPortRange = nil
	tun.ExcludeDstPort = nil
	tun.ExcludeDstPortRange = nil
	tun.IncludeAndroidUser = nil
	tun.IncludePackage = nil
	tun.ExcludePackage = nil
	tun.IncludeMACAddress = nil
	tun.ExcludeMACAddress = nil
}

func spliceChinaDirectRules(rules []C.Rule) ([]C.Rule, error) {
	china, err := chinaDirectRules()
	if err != nil {
		return nil, err
	}
	at := min(chinaDirectRuleIndex(), len(rules))
	return slices.Concat(rules[:at], china, rules[at:]), nil
}

// parseIPV6 clears the TUN's IPv6 address whenever general IPv6 is off, which
// Myntra keeps off so nothing resolves or dials over IPv6.
func lockdownParsed(cfg *config.Config) (*config.Config, error) {
	if !lockdownOn.Load() {
		return cfg, nil
	}
	cfg.General.Mode = tunnel.Rule
	lockdownTun(&cfg.General.Tun)
	if routing(currentRouting.Load()) == routingChina {
		rules, err := spliceChinaDirectRules(cfg.Rules)
		if err != nil {
			return nil, err
		}
		cfg.Rules = rules
	}
	return cfg, nil
}

func lockdownTun(tun *LC.Tun) {
	if !lockdownOn.Load() {
		return
	}
	tun.Enable = true
	tun.AutoRoute = true
	tun.StrictRoute = true
	tun.DisableICMPForwarding = true
	if len(tun.Inet6Address) == 0 {
		tun.Inet6Address = []netip.Prefix{tunInet6}
	}
}

func parseLockdownRules(r routing) ([]C.Rule, error) {
	lines := routedRules(r, currentPins())
	parsed := make([]C.Rule, 0, len(lines)+3)
	for _, line := range lines {
		tp, payload, target, params := RC.ParseRulePayload(line, true)
		rule, err := R.ParseRule(tp, payload, target, params, nil)
		if err != nil {
			return nil, fmt.Errorf("lockdown rule %q: %w", line, err)
		}
		parsed = append(parsed, RW.NewRuleWrapper(rule))
	}
	if r == routingChina {
		return spliceChinaDirectRules(parsed)
	}
	return parsed, nil
}

// switchRouting swaps the rule set in place, so changing between global and
// China-direct never passes through a config without Myntra's rules.
func switchRouting(mode tunnel.TunnelMode) (bool, error) {
	r := routingOf(mode)
	if routing(currentRouting.Load()) == r {
		return false, nil
	}
	rules, err := parseLockdownRules(r)
	if err != nil {
		return false, err
	}
	tunnel.UpdateRules(rules, nil, tunnel.RuleProviders())
	currentRouting.Store(int32(r))
	if r == routingChina {
		scheduleLoadMemoryRelease()
	}
	return true, nil
}

func applyMode(general *config.General, mode tunnel.TunnelMode) (bool, error) {
	if !lockdownOn.Load() {
		moved := general.Mode != mode
		general.Mode = mode
		tunnel.SetMode(mode)
		return moved, nil
	}
	switched, err := switchRouting(mode)
	general.Mode = tunnel.Rule
	tunnel.SetMode(tunnel.Rule)
	return switched, err
}
