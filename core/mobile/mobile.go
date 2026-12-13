//go:build android || ios

// Every callback returns an error so that gobind clears a Java exception and
// hands it over as that error; a method without one leaves the exception
// pending, and the next JNI call on that thread aborts the process.
package mobile

import (
	"core"
	_ "core/timezone"
)

type ResultHandler interface {
	OnResult(data []byte) error
}

func InvokeMethod(data string, handler ResultHandler) {
	core.InvokeMethod(data, func(result []byte) {
		_ = handler.OnResult(result)
	})
}

func QuickSetup(initParams, setupParams string, handler ResultHandler) {
	core.QuickSetup(initParams, setupParams, func(message string) {
		_ = handler.OnResult([]byte(message))
	})
}

func SetEventListener(handler ResultHandler) {
	if handler == nil {
		core.SetEventListener(nil)
		return
	}
	core.SetEventListener(func(data []byte) {
		_ = handler.OnResult(data)
	})
}

func StopTun() {
	core.StopTun()
}

func StartListener() {
	core.StartListener()
}

func StopListener() {
	core.StopListener()
}

func ForceGC() {
	core.ForceGC()
}

func ResetNetwork() {
	core.ResetNetwork()
}

func GetTraffic(onlyStatisticsProxy bool) string {
	return core.GetTraffic(onlyStatisticsProxy)
}

func GetTotalTraffic(onlyStatisticsProxy bool) string {
	return core.GetTotalTraffic(onlyStatisticsProxy)
}
