import 'package:flutter/services.dart';

class SystemSoundService {
  static const platform = MethodChannel('com.example.app/sound');

  static Future<void> playSystemSound() async {
    try {
      await platform.invokeMethod('playSystemSound',{'soundId': 1104});
    } on PlatformException catch (e) {
      print("Failed to play system sound: ${e.message}");
    }
  }
}
