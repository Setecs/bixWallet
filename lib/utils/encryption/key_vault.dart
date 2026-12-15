import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:pointycastle/export.dart';

class KeyVault {
  static const String _prefix = 'BIXKV1';
  static const int _iterations = 100000;

  static String? _pin;
  static Uint8List? _sessionSalt;
  static Uint8List? _sessionKey;
  static final Map<String, Uint8List> _keyCache = {};

  static bool get isUnlocked => _pin != null;

  static void unlock(String pin) {
    if (_pin == pin) return;
    lock();
    _pin = pin;
  }

  static void lock() {
    _pin = null;
    _sessionSalt = null;
    _sessionKey = null;
    _keyCache.clear();
  }

  static bool isEncrypted(String stored) => stored.startsWith('$_prefix:');

  static Future<String> encrypt(String plain, String pin) =>
      compute(_encrypt, <String>[plain, pin]);

  static Future<String> decrypt(String stored, String pin) =>
      compute(_decrypt, <String>[stored, pin]);

  static Future<String> sessionEncrypt(String plain) async {
    final String? pin = _pin;
    if (pin == null) throw StateError('Wallet is locked');
    if (_sessionKey == null) {
      final Uint8List salt = _random(16);
      final Uint8List key = await _deriveInBackground(pin, salt, _iterations);
      _sessionSalt = salt;
      _sessionKey = key;
      _keyCache['$_iterations:${base64Encode(salt)}'] = key;
    }
    final Uint8List nonce = _random(12);
    final Uint8List cipherText =
        _gcm(true, _sessionKey!, nonce, Uint8List.fromList(utf8.encode(plain)));
    return [
      _prefix,
      _iterations.toString(),
      base64Encode(_sessionSalt!),
      base64Encode(nonce),
      base64Encode(cipherText),
    ].join(':');
  }

  static Future<String> sessionDecrypt(String stored) async {
    final String? pin = _pin;
    if (pin == null) throw StateError('Wallet is locked');
    final List<String> parts = _split(stored);
    final String cacheKey = '${parts[1]}:${parts[2]}';
    Uint8List? key = _keyCache[cacheKey];
    if (key == null) {
      key = await _deriveInBackground(
          pin, base64Decode(parts[2]), int.parse(parts[1]));
      _keyCache[cacheKey] = key;
    }
    return utf8.decode(
        _gcm(false, key, base64Decode(parts[3]), base64Decode(parts[4])));
  }

  static Future<Uint8List> _deriveInBackground(
      String pin, Uint8List salt, int iterations) async {
    final String key = await compute(
        _deriveB64, <String>[pin, base64Encode(salt), iterations.toString()]);
    return base64Decode(key);
  }

  static String _deriveB64(List<String> args) => base64Encode(
      _deriveKey(args[0], base64Decode(args[1]), int.parse(args[2])));

  static List<String> _split(String stored) {
    final List<String> parts = stored.trim().split(':');
    if (parts.length != 5 || parts[0] != _prefix) {
      throw const FormatException('Unknown encrypted file format');
    }
    return parts;
  }

  static Uint8List _random(int length) {
    final Random rnd = Random.secure();
    return Uint8List.fromList(List<int>.generate(length, (_) => rnd.nextInt(256)));
  }

  static Uint8List _deriveKey(String pin, Uint8List salt, int iterations) {
    final PBKDF2KeyDerivator kdf = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(Pbkdf2Parameters(salt, iterations, 32));
    return kdf.process(Uint8List.fromList(utf8.encode(pin)));
  }

  static Uint8List _gcm(bool forEncryption, Uint8List key, Uint8List nonce, Uint8List input) {
    final GCMBlockCipher cipher = GCMBlockCipher(AESEngine())
      ..init(forEncryption, AEADParameters(KeyParameter(key), 128, nonce, Uint8List(0)));
    return cipher.process(input);
  }

  static String _encrypt(List<String> args) {
    final Uint8List salt = _random(16);
    final Uint8List nonce = _random(12);
    final Uint8List key = _deriveKey(args[1], salt, _iterations);
    final Uint8List cipherText =
        _gcm(true, key, nonce, Uint8List.fromList(utf8.encode(args[0])));
    return [
      _prefix,
      _iterations.toString(),
      base64Encode(salt),
      base64Encode(nonce),
      base64Encode(cipherText),
    ].join(':');
  }

  static String _decrypt(List<String> args) {
    final List<String> parts = _split(args[0]);
    final Uint8List key =
        _deriveKey(args[1], base64Decode(parts[2]), int.parse(parts[1]));
    final Uint8List plain =
        _gcm(false, key, base64Decode(parts[3]), base64Decode(parts[4]));
    return utf8.decode(plain);
  }
}
