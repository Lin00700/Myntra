//go:build windows || (darwin && !ios)

package core

import (
	"os"
	"path/filepath"
	"testing"
)

func TestHostMustBeTheAppBesideTheCore(t *testing.T) {
	dir := t.TempDir()
	host := filepath.Join(dir, hostName)
	other := filepath.Join(dir, "Other")
	for _, path := range []string{host, other} {
		if err := os.WriteFile(path, nil, 0o755); err != nil {
			t.Fatal(err)
		}
	}

	if err := matchHostIn(dir, host); err != nil {
		t.Errorf("host %s refused: %v", host, err)
	}
	for _, path := range []string{other, hostName, filepath.Join(t.TempDir(), hostName)} {
		if err := matchHostIn(dir, path); err == nil {
			t.Errorf("host %s accepted in place of %s", path, host)
		}
	}
}
