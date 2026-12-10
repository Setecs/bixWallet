import AudioToolbox
import UIKit
import Flutter


@main
@objc class AppDelegate: FlutterAppDelegate {

  private let channel = "com.example.app/sound"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    let controller = window?.rootViewController as! FlutterViewController
    let methodChannel = FlutterMethodChannel(name: channel, binaryMessenger: controller.binaryMessenger)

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

        // AudioServicesPlaySystemSound(1053)  // Play the sound with ID 1104
        // result(nil)  // Send a response back
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
