import Flutter
import LocalAuthentication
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

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BiometricAuthPlugin") {
      let channel = FlutterMethodChannel(
        name: "com.example.wander_stay/biometric",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "canAuthenticate":
          result(Self.canAuthenticateStatus())
        case "authenticate":
          let args = call.arguments as? [String: Any]
          let reason = (args?["subtitle"] as? String)
            ?? (args?["title"] as? String)
            ?? "Verify your identity to sign in"
          let cancelTitle = args?["negativeButtonText"] as? String
          Self.authenticateWithBiometrics(
            reason: reason,
            cancelTitle: cancelTitle,
            result: result
          )
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  private static func canAuthenticateStatus() -> String {
    let context = LAContext()
    var error: NSError?
    if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
      return "available"
    }
    guard let laError = error as? LAError else {
      return "unavailable"
    }
    switch laError.code {
    case .biometryNotEnrolled, .passcodeNotSet:
      return "notEnrolled"
    case .biometryLockout:
      return "lockedOut"
    default:
      return "unavailable"
    }
  }

  private static func authenticateWithBiometrics(
    reason: String,
    cancelTitle: String?,
    result: @escaping FlutterResult
  ) {
    let context = LAContext()
    context.localizedFallbackTitle = ""
    if let cancelTitle, !cancelTitle.isEmpty {
      context.localizedCancelTitle = cancelTitle
    }
    var authError: NSError?
    guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &authError) else {
      result(Self.mapBiometricError(authError))
      return
    }
    context.evaluatePolicy(
      .deviceOwnerAuthenticationWithBiometrics,
      localizedReason: reason
    ) { success, error in
      DispatchQueue.main.async {
        if success {
          result(["status": "success"])
        } else {
          result(Self.mapBiometricError(error as NSError?))
        }
      }
    }
  }

  private static func mapBiometricError(_ error: NSError?) -> [String: Any] {
    guard let nsError = error else {
      return [
        "status": "error",
        "code": -1,
        "message": "Biometric authentication failed.",
      ]
    }
    let status: String
    if let laError = nsError as? LAError {
      switch laError.code {
      case .userCancel, .systemCancel, .appCancel, .userFallback:
        status = "cancelled"
      case .biometryLockout:
        status = "lockedOut"
      case .biometryNotEnrolled, .passcodeNotSet:
        status = "notEnrolled"
      case .biometryNotAvailable:
        status = "unavailable"
      case .authenticationFailed:
        status = "failed"
      default:
        status = "error"
      }
    } else {
      status = "error"
    }
    return [
      "status": status,
      "code": nsError.code,
      "message": nsError.localizedDescription,
    ]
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
