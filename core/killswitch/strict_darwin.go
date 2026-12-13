//go:build !ios

package killswitch

import (
	"errors"
	"fmt"
	"net/netip"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"syscall"
	"time"
)

var (
	strictFlag    = "/Library/Application Support/Myntra/strict"
	allowanceFile = "/Library/Application Support/Myntra/allow-direct"
)

func strict() (bool, []netip.Prefix, error) {
	content, err := readRootFile(strictFlag)
	if errors.Is(err, os.ErrNotExist) {
		return false, nil, nil
	}
	if err != nil {
		return false, nil, err
	}
	lan, err := parseStrictLAN(strings.Fields(content))
	return true, lan, err
}

// A record whose block a restart would drop is no strict mode, so the boot
// block is written first.
func enableStrict(lan []netip.Prefix) error {
	mu.Lock()
	err := installBootGuard(lan, false)
	mu.Unlock()
	if err != nil {
		return err
	}
	return writeRootFile(strictFlag, strings.Join(append(strictLANLines(lan), ""), "\n"))
}

func disableStrict() error {
	var errs []error
	for _, path := range []string{strictFlag, allowanceFile} {
		if err := os.Remove(path); err != nil && !errors.Is(err, os.ErrNotExist) {
			errs = append(errs, err)
		}
	}
	return errors.Join(errs...)
}

func writeAllowance(now time.Time) error {
	return writeRootFile(allowanceFile, strconv.FormatInt(now.Unix(), 10)+"\n")
}

func takeAllowance() (time.Time, error) {
	content, err := readRootFile(allowanceFile)
	if err != nil {
		return time.Time{}, err
	}
	if err := os.Remove(allowanceFile); err != nil {
		return time.Time{}, err
	}
	at, err := strconv.ParseInt(strings.TrimSpace(content), 10, 64)
	if err != nil {
		return time.Time{}, err
	}
	return time.Unix(at, 0), nil
}

// A file another account could have planted, or swapped through its
// directory, does not count.
func readRootFile(path string) (string, error) {
	info, err := os.Lstat(path)
	if err != nil {
		return "", err
	}
	if err := rootOnly(filepath.Dir(path)); err != nil {
		return "", err
	}
	stat, ok := info.Sys().(*syscall.Stat_t)
	if !info.Mode().IsRegular() || !ok || stat.Uid != 0 || info.Mode().Perm()&0o022 != 0 {
		return "", fmt.Errorf("%s is not a file only root wrote", path)
	}
	content, err := os.ReadFile(path)
	return string(content), err
}
