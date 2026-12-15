import AudioToolbox
import FirebaseCore
import FirebaseMessaging
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {

  private let channel = "com.example.app/sound"
  private var pendingAPNSToken: Data?
  private var apnsRetries = 0

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    pendingAPNSToken = deviceToken
    apnsRetries = 0
    applyPendingAPNSToken()
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }

  override func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    NSLog("APNs registration failed: \(error.localizedDescription)")
    super.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
  }

  private func applyPendingAPNSToken() {
    guard let token = pendingAPNSToken else { return }
    if FirebaseApp.app() != nil {
      Messaging.messaging().setAPNSToken(token, type: .prod)
      pendingAPNSToken = nil
      return
    }
    apnsRetries += 1
    if apnsRetries > 60 { return }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
      self?.applyPendingAPNSToken()
    }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    UIApplication.shared.registerForRemoteNotifications()

    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BixSystemSound") else { return }
    let methodChannel = FlutterMethodChannel(name: channel, binaryMessenger: registrar.messenger())
    methodChannel.setMethodCallHandler { (call, result) in
      if call.method == "playSystemSound" {
        if let args = call.arguments as? [String: Any],
           let soundId = args["soundId"] as? UInt32 {
          AudioServicesPlaySystemSound(soundId)
          result(nil)
        } else {
          result(FlutterError(code: "INVALID_ARGUMENTS",
                              message: "Invalid arguments provided",
                              details: nil))
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
