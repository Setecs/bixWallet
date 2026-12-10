// import 'package:crypton/crypton.dart';
import 'dart:core';

import 'package:crypton/crypton.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet/test.dart';
import 'package:wallet/utils/encryption/RSA_en.dart';
import 'package:wallet/utils/firebase_notifications.dart';
import 'package:wallet/widgets/app/app.dart';
import 'firebase_options.dart';
import 'package:encrypt/encrypt.dart';

late SharedPreferences sharedPreferences;

void testEn(String a, String p) {
  print("Private $a , Public $p");
  RSAPrivateKey _key = RSAPrivateKey.fromPEM(a);
  String encrypted1 = RSAPublicKey.fromPEM(p).encrypt('12345678');
  String decrypted = _key.decrypt(encrypted1);
  print("Text is : $decrypted ${encrypted1}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sharedPreferences = await SharedPreferences.getInstance();
  try {
    
    //  testEn();
  } catch (e, s) {
    print("Error $e $s");
  }

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  try {
    await FirebaseNotifications.init();
  } catch (e) {}
  runApp(const Application());
}
