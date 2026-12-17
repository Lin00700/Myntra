package killswitch

import (
	"errors"
	"fmt"
	"net"
	"net/netip"
	"os"
	"slices"
	"unsafe"

	"github.com/tailscale/wf"
	"golang.org/x/sys/windows"
	"golang.org/x/sys/windows/registry"
)

// Fixed IDs let a later core find and replace filters an earlier one left.
var (
	providerID = wf.ProviderID(windows.GUID{Data1: 0x6d796e74, Data2: 0x7261, Data3: 0x0001, Data4: [8]byte{0x6b, 0x69, 0x6c, 0x6c, 0x73, 0x77, 0x69, 0x74}})
	sublayerID = wf.SublayerID(windows.GUID{Data1: 0x6d796e74, Data2: 0x7261, Data3: 0x0002, Data4: [8]byte{0x6b, 0x69, 0x6c, 0x6c, 0x73, 0x77, 0x69, 0x74}})
)

const (
	weightOwn   = 15
	weightDNS   = 13
	weightKnown = 12
	weightBlock = 0
)

var (
	iphlpapi                    = windows.NewLazySystemDLL("iphlpapi.dll")
	convertInterfaceIndexToLuid = iphlpapi.NewProc("ConvertInterfaceIndexToLuid")
)

func interfaceLUID(index int) (uint64, error) {
	var luid uint64
	ret, _, _ := convertInterfaceIndexToLuid.Call(uintptr(uint32(index)), uintptr(unsafe.Pointer(&luid)))
	if ret != 0 {
		return 0, fmt.Errorf("ConvertInterfaceIndexToLuid: %w", windows.Errno(ret))
	}
	return luid, nil
}

const (
	errFilterNotFound   = windows.Errno(0x80320003)
	errProviderNotFound = windows.Errno(0x80320005)
	errSublayerNotFound = windows.Errno(0x80320007)
	errAlreadyExists    = windows.Errno(0x80320009)
)

type ruleSession interface {
	Rules() ([]*wf.Rule, error)
	AddProvider(*wf.Provider) error
	AddSublayer(*wf.Sublayer) error
	AddRule(*wf.Rule) error
	DeleteRule(wf.RuleID) error
	DeleteSublayer(wf.SublayerID) error
	DeleteProvider(wf.ProviderID) error
}

// Not dynamic, so the filters outlive the core; the persistent ones outlive a restart.
func openSession() (*wf.Session, error) {
	return wf.New(&wf.Options{Name: "Myntra kill switch", Dynamic: false})
}

func release() error {
	session, err := openSession()
	if err != nil {
		return err
	}
	defer session.Close()
	return clear(session)
}

func installed() (bool, error) {
	session, err := openSession()
	if err != nil {
		return false, err
	}
	defer session.Close()
	ids, err := ownRules(session)
	return len(ids) > 0, err
}

// Set by `add_rule` in services/helper/src/killswitch/windows.rs.
const (
	concordRule    = "Myntra Concord kill switch"
	concordService = `SYSTEM\CurrentControlSet\Services\MyntraConcordHelper`
)

func foreign() (bool, error) {
	session, err := openSession()
	if err != nil {
		return false, err
	}
	defer session.Close()
	set, err := setByConcord(session)
	if err != nil || !set {
		return false, err
	}
	key, err := registry.OpenKey(registry.LOCAL_MACHINE, concordService, registry.QUERY_VALUE)
	if err != nil {
		return false, nil
	}
	return true, key.Close()
}

func setByConcord(session ruleSession) (bool, error) {
	rules, err := session.Rules()
	return slices.ContainsFunc(rules, func(rule *wf.Rule) bool {
		return rule.Sublayer == sublayerID && rule.Name == concordRule
	}), err
}

func ownRules(session ruleSession) ([]wf.RuleID, error) {
	rules, err := session.Rules()
	if err != nil {
		return nil, err
	}
	var ids []wf.RuleID
	for _, rule := range rules {
		if rule.Sublayer == sublayerID {
			ids = append(ids, rule.ID)
		}
	}
	return ids, nil
}

func clear(session ruleSession) error {
	ids, err := ownRules(session)
	if err != nil {
		return err
	}
	for _, id := range ids {
		if err := session.DeleteRule(id); err != nil {
			return err
		}
	}
	if err := session.DeleteSublayer(sublayerID); err != nil && !errors.Is(err, errSublayerNotFound) {
		return err
	}
	if err := session.DeleteProvider(providerID); err != nil && !errors.Is(err, errProviderNotFound) {
		return err
	}
	return nil
}

// The new rules go in before the old ones come out, so at every moment a whole
// set with its block is in place, and a set that fails to go in leaves the old.
func swap(session ruleSession, add func(*filters)) error {
	stale, err := ownRules(session)
	if err != nil {
		return err
	}
	if err := session.AddProvider(&wf.Provider{ID: providerID, Name: "Myntra", Persistent: true}); err != nil && !errors.Is(err, errAlreadyExists) {
		return err
	}
	if err := session.AddSublayer(&wf.Sublayer{ID: sublayerID, Name: "Myntra kill switch", Provider: providerID, Weight: 0xFFFF, Persistent: true}); err != nil && !errors.Is(err, errAlreadyExists) {
		return err
	}
	f := &filters{session: session}
	add(f)
	if f.err != nil {
		for _, id := range f.added {
			_ = session.DeleteRule(id)
		}
		return f.err
	}
	for _, id := range stale {
		if err := session.DeleteRule(id); err != nil && !errors.Is(err, errFilterNotFound) {
			return err
		}
	}
	return nil
}

type corePermit int

const (
	coreKept corePermit = iota
	coreUntilRestart
	coreNone
)

// In strict mode nothing but the block outlives a restart.
func engage(tun *net.Interface, lan []netip.Prefix, strict bool) error {
	if strict {
		return install(tun, false, lan, coreUntilRestart)
	}
	return install(tun, false, lan, coreKept)
}

func hold(lan []netip.Prefix) error {
	return install(nil, false, lan, coreNone)
}

func open(lan []netip.Prefix, strict bool) error {
	if strict {
		return install(nil, true, lan, coreNone)
	}
	return install(nil, true, lan, coreKept)
}

const coreUsers = "O:SYD:(A;;CCRC;;;SY)(A;;CCRC;;;BA)"

func install(tun *net.Interface, open bool, lan []netip.Prefix, core corePermit) error {
	var luid uint64
	if tun != nil {
		var err error
		if luid, err = interfaceLUID(tun.Index); err != nil {
			return err
		}
	}
	exe, err := os.Executable()
	if err != nil {
		return err
	}
	appID, err := wf.AppID(exe)
	if err != nil {
		return fmt.Errorf("app id of %s: %w", exe, err)
	}
	users, err := windows.SecurityDescriptorFromString(coreUsers)
	if err == nil {
		// wf makes its own self-relative copy and refuses one that already is.
		users, err = users.ToAbsolute()
	}
	if err != nil {
		return err
	}

	session, err := openSession()
	if err != nil {
		return err
	}
	defer session.Close()
	err = swap(session, func(f *filters) {
		switch core {
		case coreKept:
			f.add("core", weightOwn, wf.ActionPermit, both, match(wf.FieldALEAppID, appID), match(wf.FieldALEUserID, users))
		case coreUntilRestart:
			f.addUntilRestart("core", weightOwn, wf.ActionPermit, both, match(wf.FieldALEAppID, appID), match(wf.FieldALEUserID, users))
		}
		if tun != nil {
			f.addUntilRestart("tun", weightOwn, wf.ActionPermit, both, match(wf.FieldIPLocalInterface, luid))
		}
		if open {
			f.addUntilRestart("open", weightOwn, wf.ActionPermit, both)
		}
		f.add("loopback", weightOwn, wf.ActionPermit, both, &wf.Match{Field: wf.FieldFlags, Op: wf.MatchTypeFlagsAllSet, Value: wf.ConditionFlagIsLoopback})
		f.add("dns outside the tun", weightDNS, wf.ActionBlock, both, match(wf.FieldIPRemotePort, uint16(53)))
		for _, server := range dhcpServers {
			client, port := uint16(68), uint16(67)
			if server.Addr().Is6() {
				client, port = 546, 547
			}
			f.add("dhcp "+server.String(), weightKnown, wf.ActionPermit, familyOf(server), match(wf.FieldIPProtocol, wf.IPProtoUDP),
				match(wf.FieldIPLocalPort, client), match(wf.FieldIPRemotePort, port), match(wf.FieldIPRemoteAddress, server))
		}
		for _, icmpType := range []uint16{133, 135, 136} {
			// WFP carries the ICMP type in the local port field.
			f.add(fmt.Sprintf("ndp %d", icmpType), weightKnown, wf.ActionPermit, v6,
				match(wf.FieldIPProtocol, wf.IPProtoICMPV6), match(wf.FieldIPLocalPort, icmpType))
		}
		for _, prefix := range lan {
			f.add("lan "+prefix.String(), weightKnown, wf.ActionPermit, familyOf(prefix), match(wf.FieldIPRemoteAddress, prefix))
		}
		f.add("everything else", weightBlock, wf.ActionBlock, both)
	})
	if err != nil {
		return err
	}
	return guardWSL()
}

func familyOf(prefix netip.Prefix) family {
	if prefix.Addr().Is6() {
		return v6
	}
	return v4
}

type family int

const (
	v4 family = iota
	v6
	both
)

func (f family) layers() []wf.LayerID {
	switch f {
	case v4:
		return []wf.LayerID{wf.LayerALEAuthConnectV4}
	case v6:
		return []wf.LayerID{wf.LayerALEAuthConnectV6}
	}
	return []wf.LayerID{wf.LayerALEAuthConnectV4, wf.LayerALEAuthConnectV6}
}

func match(field wf.FieldID, value any) *wf.Match {
	return &wf.Match{Field: field, Op: wf.MatchTypeEqual, Value: value}
}

type filters struct {
	session ruleSession
	added   []wf.RuleID
	err     error
}

func (f *filters) add(name string, weight uint64, action wf.Action, fam family, conditions ...*wf.Match) {
	f.addRule(name, weight, action, fam, true, conditions)
}

func (f *filters) addUntilRestart(name string, weight uint64, action wf.Action, fam family, conditions ...*wf.Match) {
	f.addRule(name, weight, action, fam, false, conditions)
}

func (f *filters) addRule(name string, weight uint64, action wf.Action, fam family, persistent bool, conditions []*wf.Match) {
	if f.err != nil {
		return
	}
	for _, layer := range fam.layers() {
		guid, err := windows.GenerateGUID()
		if err != nil {
			f.err = err
			return
		}
		rule := &wf.Rule{
			ID:         wf.RuleID(guid),
			Name:       "Myntra: " + name,
			Layer:      layer,
			Sublayer:   sublayerID,
			Provider:   providerID,
			Weight:     weight,
			Conditions: conditions,
			Action:     action,
			Persistent: persistent,
		}
		if err := f.session.AddRule(rule); err != nil {
			f.err = fmt.Errorf("add %s: %w", name, err)
			return
		}
		f.added = append(f.added, rule.ID)
	}
}
