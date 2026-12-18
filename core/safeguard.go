package core

import (
	"slices"

	"github.com/metacubex/mihomo/common/orderedmap"
	"github.com/metacubex/mihomo/config"
)

const safeguardGroup = "Safeguard"

var safeguardedDomains = []string{
	"anthropic.com",
	"claude.ai",
	"claude.com",
	"claudeusercontent.com",
	"sentry.io",
}

// Case-folded: the .exe spelling and the app's helpers are covered.
var safeguardedProcesses = []string{"claude*"}

func safeguardRuleLines() []string {
	lines := make([]string, 0, len(safeguardedDomains)+len(safeguardedProcesses))
	for _, domain := range safeguardedDomains {
		lines = append(lines, "DOMAIN-SUFFIX,"+domain+","+safeguardGroup)
	}
	for _, pattern := range safeguardedProcesses {
		lines = append(lines, "PROCESS-NAME-WILDCARD,"+pattern+","+safeguardGroup)
	}
	return lines
}

// The lockdown group as the first member keeps an untouched Safeguard on the main pick.
func safeguardGroupMapping(raw *config.RawConfig) map[string]any {
	group := lockdownGroupMapping(raw)
	group["name"] = safeguardGroup
	members, _ := group["proxies"].([]string)
	group["proxies"] = append([]string{lockdownGroup}, members...)
	return group
}

func safeguardNameServerPolicy() *orderedmap.OrderedMap[string, any] {
	policy := orderedmap.New[string, any](len(safeguardedDomains))
	for _, domain := range safeguardedDomains {
		policy.Store("+."+domain, slices.Clone(remoteNameservers))
	}
	return policy
}
