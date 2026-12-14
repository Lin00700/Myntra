//go:build !ios

package core

import (
	"bytes"
	"core/killswitch"
	"errors"
	"fmt"
	"net"
	"os"
	"path/filepath"

	"golang.org/x/sys/unix"
)

const hostName = "Myntra"

func verifyHost(conn net.Conn) error {
	socket, ok := conn.(*net.UnixConn)
	if !ok {
		return fmt.Errorf("host connection %T is not a unix socket", conn)
	}
	raw, err := socket.SyscallConn()
	if err != nil {
		return err
	}
	var pid int
	var peerErr error
	if err := raw.Control(func(fd uintptr) {
		pid, peerErr = unix.GetsockoptInt(int(fd), unix.SOL_LOCAL, unix.LOCAL_PEERPID)
	}); err != nil {
		return err
	}
	if peerErr != nil {
		return fmt.Errorf("socket peer process: %w", peerErr)
	}
	path, err := processPath(pid)
	if err != nil {
		return err
	}
	return matchHost(path)
}

// kern.procargs2 starts with argc and then the path the process was executed from.
func processPath(pid int) (string, error) {
	args, err := unix.SysctlRaw("kern.procargs2", pid)
	if err != nil {
		return "", fmt.Errorf("arguments of process %d: %w", pid, err)
	}
	if len(args) <= 4 {
		return "", errors.New("process arguments carry no path")
	}
	path, _, _ := bytes.Cut(args[4:], []byte{0})
	return string(path), nil
}

func coreDir() (string, error) {
	exe, err := os.Executable()
	if err != nil {
		return "", err
	}
	return coreDirOf(exe, isElevated())
}

// A setuid core anywhere but the installed copy is a link to it, or to a copy
// it replaced, and would look for its host beside that link.
func coreDirOf(exe string, elevated bool) (string, error) {
	if elevated && !killswitch.IsInstalledCore(exe) {
		return "", fmt.Errorf("privileged core runs from %s, not the installed copy", exe)
	}
	bundled, err := killswitch.BundledCore(exe)
	if err != nil {
		return "", err
	}
	return filepath.Dir(bundled), nil
}

func sameHostPath(path, want string) bool {
	return filepath.Clean(path) == want
}

func localHostPath(path string) (string, bool) {
	return path, filepath.IsAbs(path)
}
