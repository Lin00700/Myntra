//go:build windows || (darwin && !ios)

package core

import (
	"fmt"
	"os"
	"path/filepath"
)

func matchHost(path string) error {
	dir, err := coreDir()
	if err != nil {
		return err
	}
	return matchHostIn(dir, path)
}

// matchHostIn touches the file system only for a path that names the local
// disk, so a host cannot make the privileged core reach out to a share.
func matchHostIn(dir, path string) error {
	want := filepath.Join(dir, hostName)
	if sameHostPath(path, want) {
		return nil
	}
	local, ok := localHostPath(path)
	if !ok {
		return fmt.Errorf("host %s is not %s", path, want)
	}
	wantInfo, err := os.Stat(want)
	if err != nil {
		return err
	}
	gotInfo, err := os.Stat(local)
	if err != nil {
		return err
	}
	if !os.SameFile(wantInfo, gotInfo) {
		return fmt.Errorf("host %s is not %s", path, want)
	}
	return nil
}
