package core

import (
	"fmt"
	"io"
	"maps"
	"slices"
	"strings"
	"sync/atomic"

	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	R "github.com/metacubex/mihomo/rules"
	RB "github.com/metacubex/mihomo/rules/bundle"
	RC "github.com/metacubex/mihomo/rules/common"
	"github.com/metacubex/mihomo/rules/logic"
	RP "github.com/metacubex/mihomo/rules/provider"
)

// A profile's rules that pin sites to one of its groups or nodes decide ahead
// of the selected server. Nothing they reach may leave without a server.

var (
	activePins atomic.Pointer[[]string]

	serverlessTypes = []string{"direct", "dns", "pass", "rematch", "compatible", udpCarrierType}
	// serverlessTypes and PASS-RULE as the adapter types exclude-type names; Pair is the UDP carrier's.
	serverlessAdapters = "Direct|Compatible|Pass|PassRule|Dns|Rematch|Pair"
	allMembers         = []string{"include-all", "include-all-proxies", "include-all-providers"}
)

type reach int

const (
	reachesNothing reach = iota
	reachesReject
	reachesServer
)

func currentPins() []string {
	if pinned := activePins.Load(); pinned != nil {
		return *pinned
	}
	return nil
}

// The safeguarded set decides after the LAN rules and the pins after it and
// the China-direct set, before the UDP carrier and the final MATCH, the last
// two of lockdownRules.
func routedRules(r routing, pinned []string) []string {
	rules := lockdownRules(r)
	tail := len(rules) - 2
	return slices.Concat(rules[:tail], safeguardRuleLines(), pinned, rules[tail:])
}

type pinTargets struct {
	nodes  map[string]reach
	groups map[string]map[string]any
}

func pinTargetsOf(raw *config.RawConfig) pinTargets {
	o := pinTargets{
		nodes:  map[string]reach{"REJECT": reachesReject, "REJECT-DROP": reachesReject},
		groups: map[string]map[string]any{},
	}
	for _, proxy := range raw.Proxy {
		name, _ := proxy["name"].(string)
		kind, _ := proxy["type"].(string)
		switch kind = strings.ToLower(kind); {
		case kind == "reject":
			o.nodes[name] = reachesReject
		case !slices.Contains(serverlessTypes, kind):
			o.nodes[name] = reachesServer
		}
	}
	for _, group := range raw.ProxyGroup {
		name, _ := group["name"].(string)
		o.groups[name] = group
	}
	return o
}

func stringsOf(value any) []string {
	switch value := value.(type) {
	case []string:
		return slices.Clone(value)
	case []any:
		names := make([]string, 0, len(value))
		for _, item := range value {
			names = append(names, fmt.Sprint(item))
		}
		return names
	}
	return nil
}

func takesMembersAtRuntime(group map[string]any) bool {
	return len(stringsOf(group["use"])) > 0 || slices.ContainsFunc(allMembers, func(key string) bool {
		return fmt.Sprint(group[key]) == "true"
	})
}

func excludesMembers(group map[string]any) bool {
	filter, _ := group["exclude-filter"].(string)
	types, _ := group["exclude-type"].(string)
	return filter != "" || types != ""
}

func (o pinTargets) reach(name string, seen []string) reach {
	group, ok := o.groups[name]
	switch {
	case !ok:
		return o.nodes[name]
	case takesMembersAtRuntime(group):
		return reachesServer
	case slices.Contains(seen, name):
		return reachesNothing
	}
	seen = append(slices.Clip(seen), name)
	best := reachesNothing
	for _, member := range stringsOf(group["proxies"]) {
		best = max(best, o.reach(member, seen))
	}
	return best
}

// A select group starts on its first member, unless an exclusion drops it.
func (o pinTargets) defaultPath(name string) []string {
	path := []string{name}
	for {
		group := o.groups[name]
		members := stringsOf(group["proxies"])
		if group["type"] != "select" || len(members) == 0 || excludesMembers(group) {
			return path
		}
		name = members[0]
		if slices.Contains(path, name) {
			return path
		}
		path = append(path, name)
	}
}

// A rule that starts the way the profile's final MATCH does follows the
// profile's main pick, which the selected server stands in for.
func (o pinTargets) keeps(target string, catchAll []string) bool {
	path := o.defaultPath(target)
	switch o.reach(path[len(path)-1], nil) {
	case reachesReject:
		return true
	case reachesServer:
		return !slices.ContainsFunc(path, func(name string) bool { return slices.Contains(catchAll, name) })
	}
	return false
}

func (o pinTargets) serverOnly(group map[string]any) map[string]any {
	group = maps.Clone(group)
	members := slices.DeleteFunc(stringsOf(group["proxies"]), func(name string) bool {
		_, isGroup := o.groups[name]
		return !isGroup && o.nodes[name] == reachesNothing
	})
	if len(members) == 0 && !takesMembersAtRuntime(group) {
		members = []string{"REJECT"}
	}
	excluded, _ := group["exclude-type"].(string)
	group["proxies"] = members
	group["exclude-type"] = strings.Trim(excluded+"|"+serverlessAdapters, "|")
	group["empty-fallback"] = "REJECT"
	return group
}

func (o pinTargets) collectGroups(name string, into map[string]bool) {
	group, ok := o.groups[name]
	if !ok || into[name] {
		return
	}
	into[name] = true
	for _, member := range stringsOf(group["proxies"]) {
		o.collectGroups(member, into)
	}
}

func ruleType(line string) string {
	tp, _, _, _ := RC.ParseRulePayload(line, true)
	return tp
}

func usableRuleProvider(name string, mapping map[string]any) bool {
	if mapping == nil {
		return false
	}
	provider, err := RP.ParseRuleProvider(name, mapping, R.ParseRule, RB.MakeBundleFile)
	if closer, ok := provider.(io.Closer); ok {
		_ = closer.Close()
	}
	return err == nil
}

// A provider downloads through the proxy it names, DIRECT included, or else
// through the rules, which China-direct routing can send out directly.
func downloadThroughServer(providers map[string]map[string]any) {
	for name, provider := range providers {
		provider = maps.Clone(provider)
		if provider["type"] == "http" {
			provider["proxy"] = lockdownGroup
		}
		providers[name] = provider
	}
}

func usesExternalGeoRule(tp, payload string) bool {
	switch strings.ToUpper(tp) {
	case "GEOSITE", "IP-ASN", "SRC-IP-ASN":
		return true
	case "GEOIP", "SRC-GEOIP":
		return !strings.EqualFold(strings.TrimSpace(payload), "lan")
	case "AND", "OR", "NOT":
		external := false
		_, _ = logic.NewAND(payload, "", func(tp, payload, _ string, _ []string, _ map[string][]C.Rule) (C.Rule, error) {
			external = external || usesExternalGeoRule(tp, payload)
			return nil, nil
		})
		return external
	}
	return false
}

func pinProfileRules(raw *config.RawConfig) []string {
	o := pinTargetsOf(raw)
	rules := raw.Rule
	var catchAll []string
	if end := slices.IndexFunc(rules, func(line string) bool { return ruleType(line) == "MATCH" }); end >= 0 {
		_, _, target, _ := RC.ParseRulePayload(rules[end], true)
		catchAll = o.defaultPath(target)
		rules = rules[:end]
	}
	downloadThroughServer(raw.RuleProvider)
	downloadThroughServer(raw.ProxyProvider)
	var pinned []string
	usable, used, reached := map[string]bool{}, map[string]bool{}, map[string]bool{}
	for _, line := range rules {
		tp, payload, target, params := RC.ParseRulePayload(line, true)
		if tp == "SUB-RULE" || usesExternalGeoRule(tp, payload) || !o.keeps(target, catchAll) {
			continue
		}
		rule, err := R.ParseRule(tp, payload, target, params, nil)
		if err != nil {
			continue
		}
		providers := rule.ProviderNames()
		for _, name := range providers {
			if _, checked := usable[name]; !checked {
				usable[name] = usableRuleProvider(name, raw.RuleProvider[name])
			}
		}
		if slices.ContainsFunc(providers, func(name string) bool { return !usable[name] }) {
			continue
		}
		for _, name := range providers {
			used[name] = true
		}
		o.collectGroups(target, reached)
		pinned = append(pinned, line)
	}
	maps.DeleteFunc(raw.RuleProvider, func(name string, _ map[string]any) bool { return !used[name] })
	// A group no pin reaches is at most a dialer-proxy, whose DIRECT is a
	// node's own way to its server.
	for i, group := range raw.ProxyGroup {
		if name, _ := group["name"].(string); reached[name] {
			raw.ProxyGroup[i] = o.serverOnly(group)
		}
	}
	activePins.Store(&pinned)
	return pinned
}
