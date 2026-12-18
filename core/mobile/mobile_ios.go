//go:build ios

package mobile

import "core"

func StartTun(fd int32, stack, address, dns, options string) bool {
	return core.StartTun(int(fd), stack, address, dns, options)
}

func TunnelFileDescriptor() int32 {
	return int32(core.TunnelFileDescriptor())
}

func BindCacheFile(dir string) {
	core.BindCacheFile(dir)
}

func LimitMemory(bytes int64) {
	core.LimitMemory(bytes)
}
