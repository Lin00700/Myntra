package core

import (
	"slices"
	"testing"

	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
)

func TestSafeguardedNamesRouteToTheSafeguardGroup(t *testing.T) {
	withEmptyHomeDir(t)
	for _, r := range []routing{routingGlobal, routingChina} {
		rules := parsedLockdownRules(t, r)
		for _, host := range []string{
			"api.anthropic.com",
			"claude.ai",
			"app.claude.com",
			"claudeusercontent.com",
			"o1.ingest.us.sentry.io",
		} {
			metadata := &C.Metadata{NetWork: C.TCP, Host: host, DstPort: 443}
			if got := routeOf(rules, metadata); got != safeguardGroup {
				t.Errorf("routing %d: %s goes %q, want %s", r, host, got, safeguardGroup)
			}
		}
	}
}

func TestSafeguardedProcessRoutesWhateverItDials(t *testing.T) {
	withEmptyHomeDir(t)
	for _, r := range []routing{routingGlobal, routingChina} {
		rules := parsedLockdownRules(t, r)
		for _, process := range []string{"claude", "claude.exe", "Claude Helper (GPU)", "claude-code"} {
			metadata := &C.Metadata{NetWork: C.TCP, Host: "example.test", DstPort: 443, Process: process}
			if got := routeOf(rules, metadata); got != safeguardGroup {
				t.Errorf("routing %d: %s dialing example.test goes %q, want %s", r, process, got, safeguardGroup)
			}
		}
		other := &C.Metadata{NetWork: C.TCP, Host: "example.test", DstPort: 443, Process: "curl"}
		if got := routeOf(rules, other); got == safeguardGroup {
			t.Errorf("routing %d: curl goes %q, want it past the safeguarded set", r, got)
		}
	}
}

func TestSafeguardRulesDecideBeforeTheChinaSetAndThePins(t *testing.T) {
	withEmptyHomeDir(t)
	pinned := []string{"DOMAIN,api.anthropic.com,REJECT"}
	previous := activePins.Load()
	t.Cleanup(func() { activePins.Store(previous) })
	activePins.Store(&pinned)

	china := parsedLockdownRules(t, routingChina)

	lastSafeguard := -1
	for i, rule := range china {
		if rule.Adapter() == safeguardGroup {
			lastSafeguard = i
		}
	}
	if lastSafeguard < 0 {
		t.Fatal("no Safeguard rule")
	}
	geosite := slices.IndexFunc(china, func(rule C.Rule) bool { return rule.RuleType() == C.GEOSITE })
	pin := slices.IndexFunc(china, func(rule C.Rule) bool { return rule.Payload() == "api.anthropic.com" })
	if geosite >= 0 && geosite < lastSafeguard {
		t.Errorf("geosite cn at %d precedes the last Safeguard rule at %d", geosite, lastSafeguard)
	}
	if pin >= 0 && pin < lastSafeguard {
		t.Errorf("the pin at %d precedes the last Safeguard rule at %d", pin, lastSafeguard)
	}
	metadata := &C.Metadata{NetWork: C.TCP, Host: "api.anthropic.com", DstPort: 443}
	if got := routeOf(china, metadata); got != safeguardGroup {
		t.Errorf("a pin to REJECT reroutes api.anthropic.com to %q, want %s", got, safeguardGroup)
	}
}

func TestSafeguardGroupOpensOnTheMainPick(t *testing.T) {
	raw := config.DefaultRawConfig()
	raw.Proxy = []map[string]any{
		{"name": "node-a", "type": "socks5"},
		{"name": "escape", "type": "direct"},
	}

	group := safeguardGroupMapping(raw)
	members, _ := group["proxies"].([]string)

	if len(members) == 0 || members[0] != lockdownGroup {
		t.Errorf("first member = %v, want the lockdown group so it follows the main pick", members)
	}
	if !slices.Contains(members, "node-a") {
		t.Errorf("members = %v, want a node to pin", members)
	}
	if slices.Contains(members, "escape") {
		t.Errorf("members = %v, want no serverless adapter", members)
	}
	if group["empty-fallback"] != "REJECT" {
		t.Errorf("empty-fallback = %v, want REJECT so nothing falls through to the main pick", group["empty-fallback"])
	}
}

func TestSafeguardGroupPullsProviderMembers(t *testing.T) {
	raw := config.DefaultRawConfig()
	raw.ProxyProvider = map[string]map[string]any{"sub": {"type": "http", "url": "https://example.test"}}

	group := safeguardGroupMapping(raw)
	members, _ := group["proxies"].([]string)

	if !slices.Equal(members, []string{lockdownGroup}) {
		t.Errorf("proxies = %v, want only the lockdown group beside the provider members", members)
	}
	if group["include-all-providers"] != true {
		t.Error("provider members are not included")
	}
}

func TestLockdownDropsProfileEntriesNamedSafeguard(t *testing.T) {
	withLockdown(t)
	raw := config.DefaultRawConfig()
	raw.Proxy = []map[string]any{
		{"name": safeguardGroup, "type": "direct"},
		{"name": "node-a", "type": "socks5"},
	}
	raw.ProxyGroup = []map[string]any{
		{"name": safeguardGroup, "type": "select", "proxies": []any{"DIRECT"}},
	}

	lockdownRaw(raw)

	if slices.ContainsFunc(raw.Proxy, func(proxy map[string]any) bool { return proxy["name"] == safeguardGroup }) {
		t.Error("a profile proxy kept the Safeguard name, which shadows the group")
	}
	count := 0
	for _, group := range raw.ProxyGroup {
		if group["name"] == safeguardGroup {
			count++
			members, _ := group["proxies"].([]string)
			if len(members) == 0 || members[0] != lockdownGroup {
				t.Errorf("Safeguard opens on %v, want the lockdown group", members)
			}
		}
	}
	if count != 1 {
		t.Errorf("%d groups named Safeguard, want exactly the built-in one", count)
	}
}

func TestSafeguardedNamesResolveOnlyRemotely(t *testing.T) {
	policy := lockdownDNS().NameServerPolicy

	for _, domain := range safeguardedDomains {
		servers, ok := policy.Load("+." + domain)
		if !ok {
			t.Errorf("no nameserver policy for %s", domain)
			continue
		}
		got, _ := servers.([]string)
		if !slices.Equal(got, remoteNameservers) {
			t.Errorf("%s resolves through %v, want the remote nameservers", domain, got)
		}
	}
}
