//go:build !windows && (!darwin || ios)

package killswitch

import (
	"errors"
	"net/netip"
	"time"
)

func strict() (bool, []netip.Prefix, error) { return false, nil, nil }

func enableStrict([]netip.Prefix) error { return errors.ErrUnsupported }

func disableStrict() error { return errors.ErrUnsupported }

func writeAllowance(time.Time) error { return errors.ErrUnsupported }

func takeAllowance() (time.Time, error) { return time.Time{}, errors.ErrUnsupported }
