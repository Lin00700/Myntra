//go:build !windows && (!darwin || ios)

package killswitch

import (
	"net"
	"net/netip"
)

func engage(*net.Interface, []netip.Prefix, bool) error { return nil }

func hold([]netip.Prefix) error { return nil }

func open([]netip.Prefix, bool) error { return nil }

func release() error { return nil }

func installed() (bool, error) { return false, nil }

func foreign() (bool, error) { return false, nil }
