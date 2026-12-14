//go:build !windows && (!darwin || ios)

package killswitch

import (
	"errors"
	"net/netip"
	"testing"
)

func TestReopenFollowsOnlyAnOpenedKillSwitch(t *testing.T) {
	t.Cleanup(Forget)
	lan := []netip.Prefix{netip.MustParsePrefix("192.168.1.10/32")}

	Forget()
	if err := Reopen(lan); err != nil || engaged != released || engagedLAN != "" {
		t.Fatalf("reopen before any open: err %v, engaged %v, lan %q", err, engaged, engagedLAN)
	}

	if err := Engage(netip.Addr{}, nil); err != nil && !errors.Is(err, ErrNoTun) {
		t.Fatal(err)
	}
	if err := Reopen(lan); err != nil || engaged == opened || engagedLAN != "" {
		t.Fatalf("reopen while engaged: err %v, engaged %v, lan %q", err, engaged, engagedLAN)
	}

	if err := Open(nil); err != nil {
		t.Fatal(err)
	}
	if err := Reopen(lan); err != nil || engaged != opened || engagedLAN != lanKey(lan) {
		t.Fatalf("reopen after open: err %v, engaged %v, lan %q", err, engaged, engagedLAN)
	}
}
