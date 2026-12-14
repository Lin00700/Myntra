//go:build android

package mobile

import "core"

type TunHandler interface {
	Protect(fd int32) (bool, error)
	ResolveUid(protocol int32, source, target string) (int32, error)
	ResolvePackage(uid int32) (string, error)
}

type tunCallbacks struct {
	handler TunHandler
}

func (c tunCallbacks) Protect(fd int) bool {
	protected, err := c.handler.Protect(int32(fd))
	return err == nil && protected
}

func (c tunCallbacks) ResolveUid(protocol int, source, target string) int {
	uid, err := c.handler.ResolveUid(int32(protocol), source, target)
	if err != nil {
		return -1
	}
	return int(uid)
}

func (c tunCallbacks) ResolvePackage(uid int) string {
	packageName, err := c.handler.ResolvePackage(int32(uid))
	if err != nil {
		return ""
	}
	return packageName
}

func StartTun(fd int32, handler TunHandler, stack, address, dns, options string) bool {
	return core.StartTun(tunCallbacks{handler}, int(fd), stack, address, dns, options)
}

func SetMitmPressure(level int32) {
	core.SetMitmPressure(level)
}

func UpdateDns(value string) {
	core.UpdateDns(value)
}
