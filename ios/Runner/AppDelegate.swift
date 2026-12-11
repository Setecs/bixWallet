import AudioToolbox
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {

  private let channel = "com.example.app/sound"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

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
