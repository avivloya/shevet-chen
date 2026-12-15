import SwiftUI
import Capacitor
import LocalAuthentication

public struct CapacitorView: UIViewControllerRepresentable {
    public func makeUIViewController(context: Context) -> CAPBridgeViewController {
        ShevetBridgeViewController()
    }

    public func updateUIViewController(_ vc: CAPBridgeViewController, context: Context) {}
}

/// Registers the app's own native code with Capacitor.
class ShevetBridgeViewController: CAPBridgeViewController {
    override open func capacitorDidLoad() {
        bridge?.registerPluginInstance(ShevetBiometricPlugin())
        // Off-white behind the page, so there is never a white flash while it loads.
        let bg = UIColor(red: 0xfa / 255.0, green: 0xf7 / 255.0, blue: 0xf2 / 255.0, alpha: 1)
        view.backgroundColor = bg
        webView?.isOpaque = false
        webView?.backgroundColor = bg
        webView?.scrollView.backgroundColor = bg
        // The site has its own pull to refresh; no rubber-band zoom.
        webView?.scrollView.bouncesZoom = false
    }
}

/// Face ID / Touch ID lock, used by the website when it runs inside the app
/// (window.Capacitor.nativePromise("ShevetBiometric", "verify", {...})).
@objc(ShevetBiometricPlugin)
public class ShevetBiometricPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "ShevetBiometricPlugin"
    public let jsName = "ShevetBiometric"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "check", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "verify", returnType: CAPPluginReturnPromise)
    ]

    @objc func check(_ call: CAPPluginCall) {
        let ctx = LAContext()
        var err: NSError?
        let ok = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err)
        var type = "none"
        switch ctx.biometryType {
        case .faceID: type = "faceId"
        case .touchID: type = "touchId"
        default: type = "none"
        }
        call.resolve(["available": ok, "type": type])
    }

    @objc func verify(_ call: CAPPluginCall) {
        let ctx = LAContext()
        ctx.localizedCancelTitle = call.getString("cancel")
        if let fb = call.getString("fallback") { ctx.localizedFallbackTitle = fb }
        let reason = call.getString("reason") ?? "Unlock Shevet Chen"
        // Face ID first; the phone's passcode works as the fallback.
        ctx.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { ok, error in
            DispatchQueue.main.async {
                if ok {
                    call.resolve(["ok": true])
                    return
                }
                let code = (error as? LAError)?.code
                let cancelled = code == .userCancel || code == .appCancel || code == .systemCancel
                call.reject(error?.localizedDescription ?? "Failed", cancelled ? "cancelled" : "failed")
            }
        }
    }
}
