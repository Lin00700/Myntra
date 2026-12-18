//go:build !ios

package killswitch

import (
	"fmt"
	"path/filepath"
	"strings"
	"sync"
)

const (
	installedCore   = "/Library/Application Support/Myntra/Core/MyntraCore"
	installedSource = "/Library/Application Support/Myntra/Core/source"
)

var (
	bundledMu  sync.Mutex
	bundled    string
	readSource = func() (string, error) { return readRootFile(installedSource) }
)

func IsInstalledCore(exe string) bool {
	return filepath.Clean(exe) == installedCore
}

// BundledCore is the Core inside the app exe serves. The installed copy keeps
// the one its record named when first asked, since another build can rewrite it.
func BundledCore(exe string) (string, error) {
	if !IsInstalledCore(exe) {
		return exe, nil
	}
	bundledMu.Lock()
	defer bundledMu.Unlock()
	if bundled != "" {
		return bundled, nil
	}
	source, err := readSource()
	if err == nil {
		source, err = bundledSource(source)
	}
	if err != nil {
		return "", err
	}
	bundled = source
	return source, nil
}

func bundledSource(source string) (string, error) {
	if !filepath.IsAbs(source) || filepath.Clean(source) != source || filepath.Dir(source) == filepath.Dir(installedCore) ||
		strings.HasPrefix(source, "/Volumes/") || strings.Contains(source, "/AppTranslocation/") {
		return "", fmt.Errorf("installed core records %q, not a core on the startup disk", source)
	}
	return source, nil
}
