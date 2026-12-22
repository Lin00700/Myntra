import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
    private var hiddenAtLaunch = false

    override func awakeFromNib() {
        let flutterViewController = FlutterViewController()
        let windowFrame = self.frame
        self.contentViewController = flutterViewController
        self.setFrame(windowFrame, display: true)
        
        RegisterGeneratedPlugins(registry: flutterViewController)
        let sessionChannel = FlutterMethodChannel(
            name: "com.follow.clash/session",
            binaryMessenger: flutterViewController.engine.binaryMessenger
        )
        sessionChannel.setMethodCallHandler { call, result in
            guard call.method == "isSessionEnding" else {
                result(FlutterMethodNotImplemented)
                return
            }
            result((NSApp.delegate as? AppDelegate)?.isSessionEnding ?? false)
        }
        LoginKeyChannel.register(with: flutterViewController.engine.binaryMessenger)
        DefaultBrowserChannel.register(with: flutterViewController.engine.binaryMessenger)
        super.awakeFromNib()
    }
    override public func order(_ place: NSWindow.OrderingMode, relativeTo otherWin: Int) {
        super.order(place, relativeTo: otherWin)
        // Only the first order hides the window, which Dart shows once it is configured.
        if !hiddenAtLaunch {
            hiddenAtLaunch = true
            setIsVisible(false)
        }
    }
}
