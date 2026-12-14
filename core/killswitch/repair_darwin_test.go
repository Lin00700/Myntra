//go:build !ios

package killswitch

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestRepairScriptNamesWhatTheBlockLeaves(t *testing.T) {
	script, err := os.ReadFile(filepath.Join("..", "cmd", "repair", "MyntraRepair.command"))
	if err != nil {
		t.Fatal(err)
	}
	for _, name := range []string{
		strictFlag, allowanceFile, bootRules, bootDaemon, anchor, tokenFile,
		filepath.Dir(installedCore), installedSource, filepath.Dir(strictFlag),
	} {
		if !strings.Contains(string(script), "'"+name+"'") {
			t.Errorf("MyntraRepair.command does not name '%s'", name)
		}
	}
}
