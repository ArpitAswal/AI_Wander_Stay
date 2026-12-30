import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "UpiAppsDetectorPlugin") {
      let channel = FlutterMethodChannel(
        name: "com.example.wander_stay/upi_apps",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { call, result in
        if call.method == "getInstalledUpiApps" {
          result(Self.findInstalledUpiApps())
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  private static func findInstalledUpiApps() -> [[String: String]] {
    let candidates: [(String, String, String)] = [
      ("gpay", "Google Pay", "tez://upi/pay"),
      ("phonepe", "PhonePe", "phonepe://pay"),
      ("paytm", "Paytm", "paytmmp://pay"),
      ("bhim", "BHIM", "bhim://upi/pay"),
      ("cred", "CRED", "credpay://upi/pay"),
    ]
    return candidates.compactMap { key, label, scheme in
      guard let url = URL(string: scheme), UIApplication.shared.canOpenURL(url) else {
        return nil
      }
      return ["id": key, "name": label]
    }
  }
}
