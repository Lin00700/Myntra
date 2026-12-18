package killswitch

import (
	"errors"
	"net/netip"
	"slices"
	"testing"

	"github.com/tailscale/wf"
)

type fakeSession struct {
	t      *testing.T
	rules  []*wf.Rule
	adds   int
	failAt int
	guard  bool
}

func (s *fakeSession) Rules() ([]*wf.Rule, error) { return slices.Clone(s.rules), nil }

func (s *fakeSession) AddProvider(*wf.Provider) error { return errAlreadyExists }

func (s *fakeSession) AddSublayer(*wf.Sublayer) error { return errAlreadyExists }

func (s *fakeSession) AddRule(rule *wf.Rule) error {
	s.adds++
	if s.adds == s.failAt {
		return errors.New("filter engine full")
	}
	s.rules = append(s.rules, rule)
	s.checkBlocked()
	return nil
}

func (s *fakeSession) DeleteRule(id wf.RuleID) error {
	s.rules = slices.DeleteFunc(s.rules, func(rule *wf.Rule) bool { return rule.ID == id })
	s.checkBlocked()
	return nil
}

func (s *fakeSession) DeleteSublayer(wf.SublayerID) error { return nil }

func (s *fakeSession) DeleteProvider(wf.ProviderID) error { return nil }

func (s *fakeSession) blocks(layer wf.LayerID) bool {
	return slices.ContainsFunc(s.rules, func(rule *wf.Rule) bool {
		return rule.Layer == layer && rule.Action == wf.ActionBlock && len(rule.Conditions) == 0
	})
}

func (s *fakeSession) checkBlocked() {
	if !s.guard {
		return
	}
	for _, layer := range both.layers() {
		if !s.blocks(layer) {
			s.t.Fatalf("after %d adds, layer %v has no block", s.adds, layer)
		}
	}
}

func ruleSet(lan ...string) func(*filters) {
	return func(f *filters) {
		f.add("loopback", weightOwn, wf.ActionPermit, both, &wf.Match{Field: wf.FieldFlags, Op: wf.MatchTypeFlagsAllSet, Value: wf.ConditionFlagIsLoopback})
		for _, entry := range lan {
			prefix := netip.MustParsePrefix(entry)
			f.add("lan "+entry, weightKnown, wf.ActionPermit, familyOf(prefix), match(wf.FieldIPRemoteAddress, prefix))
		}
		f.add("everything else", weightBlock, wf.ActionBlock, both)
	}
}

func ids(rules []*wf.Rule) []wf.RuleID {
	out := make([]wf.RuleID, len(rules))
	for i, rule := range rules {
		out[i] = rule.ID
	}
	return out
}

func TestConcordsBlockIsToldApart(t *testing.T) {
	session := &fakeSession{t: t}
	if err := swap(session, ruleSet()); err != nil {
		t.Fatal(err)
	}
	if set, err := setByConcord(session); set || err != nil {
		t.Fatalf("own rules read as Concord's: %v %v", set, err)
	}
	session.rules = append(session.rules, &wf.Rule{Sublayer: sublayerID, Name: concordRule})
	if set, err := setByConcord(session); !set || err != nil {
		t.Fatalf("Concord's rules not recognized: %v %v", set, err)
	}
}

func TestSwapNeverLeavesTheMachineWithoutABlock(t *testing.T) {
	session := &fakeSession{t: t}
	if err := swap(session, ruleSet("192.168.1.10/32")); err != nil {
		t.Fatal(err)
	}
	session.guard = true
	if err := swap(session, ruleSet("192.168.1.0/24", "10.0.0.0/8", "fe80::/10")); err != nil {
		t.Fatal(err)
	}
	if got := len(session.rules); got != 2+3+2 {
		t.Fatalf("%d rules after the swap, want only the new set of 7", got)
	}
}

func TestSwapThatFailsKeepsTheOldRules(t *testing.T) {
	session := &fakeSession{t: t}
	if err := swap(session, ruleSet("192.168.1.10/32")); err != nil {
		t.Fatal(err)
	}
	before := ids(session.rules)
	session.guard = true
	session.failAt = session.adds + 3
	if err := swap(session, ruleSet("192.168.1.0/24", "10.0.0.0/8")); err == nil {
		t.Fatal("a failed add was not reported")
	}
	if after := ids(session.rules); !slices.Equal(after, before) {
		t.Fatalf("rules after a failed swap = %v, want the old %v", after, before)
	}
}
