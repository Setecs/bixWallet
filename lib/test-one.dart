import 'dart:convert';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart';
import 'package:pointycastle/export.dart';
import 'package:pointycastle/api.dart' as pc;

void testRSA(String p, public, enc) {
  try {
    print("In test");
    final message = "12345678";

    // Public and private keys (PEM format)
    final publicKeyPem = public;

    final privateKeyPem = p;

    // Parse keys
    final publicKey = parsePublicKeyFromPem(publicKeyPem);
    final privateKey = parsePrivateKeyFromPem(privateKeyPem);

    // Encrypt
    final encrypted = rsaEncrypt(publicKey, utf8.encode(message));
    print('Encrypted (Base64): ${base64.encode(encrypted)}');

    // Decrypt
    final decrypted = utf8.decode(rsaDecrypt(privateKey, encrypted));
    print('Decrypted: $decrypted');
  } catch (e,s) {
    print("Error $e $s");
  }
}

Uint8List rsaEncrypt(RSAPublicKey publicKey, Uint8List data) {
  final encryptor = OAEPEncoding(RSAEngine())
    ..init(
        true, // true = encrypt
        PublicKeyParameter<RSAPublicKey>(publicKey));
  return _processInBlocks(encryptor, data);
}

Uint8List rsaDecrypt(RSAPrivateKey privateKey, Uint8List data) {
  final decryptor = OAEPEncoding(RSAEngine())
    ..init(
        false, // false = decrypt
        PrivateKeyParameter<RSAPrivateKey>(privateKey));
  return _processInBlocks(decryptor, data);
}

Uint8List _processInBlocks(AsymmetricBlockCipher engine, Uint8List input) {
  final numBlocks = (input.length / engine.inputBlockSize).ceil();
  final output = <int>[];
  for (var i = 0; i < numBlocks; i++) {
    final start = i * engine.inputBlockSize;
    final end = (i + 1) * engine.inputBlockSize;
    output.addAll(engine.process(input.sublist(start, end)));
  }
  return Uint8List.fromList(output);
}

RSAPublicKey parsePublicKeyFromPem(String pem) {
  final parser = RSAKeyParser();
  return parser.parse(pem) as RSAPublicKey;
}

RSAPrivateKey parsePrivateKeyFromPem(String pem) {
  final parser = RSAKeyParser();
  return parser.parse(pem) as RSAPrivateKey;
}
