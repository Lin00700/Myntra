//go:build ios

package core

import (
	"core/platform"
	"runtime/debug"
	"syscall"

	"github.com/metacubex/mihomo/component/dialer"
	"github.com/metacubex/mihomo/component/profile/cachefile"
	"github.com/metacubex/mihomo/constant"
	"golang.org/x/sys/unix"
)

// A Network Extension's own sockets never enter its tunnel, and iOS names no
// app behind a connection, so the tunnel takes no callbacks.
type TunCallbacks interface{}

func init() {
	dialer.DefaultSocketHook = func(network, address string, conn syscall.RawConn) error {
		if platform.ShouldBlockConnection() {
			return errBlocked
		}
		return nil
	}
}

func (th *TunHandler) attach() {}

func (th *TunHandler) detach() {}

// The utun descriptor stays NEPacketTunnelProvider's: the TUN runs on a copy,
// since tun.Start closes the one it is handed.
func StartTun(fd int, stack, address, dns, options string) bool {
	defer recoverExport("startTun")
	owned, err := syscall.Dup(fd)
	if err != nil {
		logError("startTun could not copy the tun descriptor: %v", err)
		return false
	}
	return startTun(nil, owned, stack, address, dns, options)
}

const utunControlName = "com.apple.net.utun_control"

// TunnelFileDescriptor finds the utun socket NEPacketTunnelProvider opened in
// this process, which its packetFlow never hands out, or answers -1.
func TunnelFileDescriptor() int {
	info := &unix.CtlInfo{}
	copy(info.Name[:], utunControlName)
	for fd := 0; fd < 1024; fd++ {
		addr, err := unix.Getpeername(fd)
		if err != nil {
			continue
		}
		ctl, ok := addr.(*unix.SockaddrCtl)
		if !ok {
			continue
		}
		if info.Id == 0 && unix.IoctlCtlInfo(fd, info) != nil {
			continue
		}
		if ctl.ID == info.Id {
			return fd
		}
	}
	return -1
}

// BindCacheFile opens mihomo's cache.db under dir rather than the home dir,
// for good: the store opens once per process and keeps that path. The app's
// own Core must keep its lock out of the App Group container, where iOS ends
// a suspended app that holds one (0xdead10cc).
func BindCacheFile(dir string) {
	defer recoverExport("bindCacheFile")
	configMu.Lock()
	defer configMu.Unlock()
	home := constant.Path.HomeDir()
	constant.SetHomeDir(dir)
	cachefile.Cache()
	constant.SetHomeDir(home)
}

// LimitMemory holds the heap under the ceiling iOS sets a Network Extension,
// past which it ends the tunnel without warning.
func LimitMemory(bytes int64) {
	debug.SetMemoryLimit(bytes)
}
