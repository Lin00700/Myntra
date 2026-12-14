//go:build !ios

package core

import "testing"

func TestHostIsFoundOnlyByTheInstalledPrivilegedCore(t *testing.T) {
	bundled := "/Applications/Myntra.app/Contents/MacOS/MyntraCore"
	if dir, err := coreDirOf(bundled, false); err != nil || dir != "/Applications/Myntra.app/Contents/MacOS" {
		t.Fatalf("coreDirOf(%q) = %q, %v", bundled, dir, err)
	}
	for _, link := range []string{bundled, "/Users/carol/x"} {
		if _, err := coreDirOf(link, true); err == nil {
			t.Errorf("a privileged core at %s found a host", link)
		}
	}
}
