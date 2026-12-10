import 'dart:convert';
// import 'package:crypton/crypton.dart';
import 'package:crypton/crypton.dart';
import 'package:encrypt/encrypt.dart';
import 'package:crypto/crypto.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:typed_data';

// import 'package:pointycastle/asymmetric/rsa.dart';
// import 'package:pointycastle/asymmetric/pkcs1.dart';
// import 'package:pointycastle/export.dart';
// import 'package:asn1lib/asn1lib.dart';
// import 'package:pointycastle/export.dart' as pointy;
// import 'package:fast_rsa/fast_rsa.dart' as frsa;
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/credentials/persistence_resources.dart';

class AppEncryter {
  static String encrypt(String plainText, String pin) {
    try {
      final encrypter =
          Encrypter(AES(Key.fromUtf8(pin * 4), mode: AESMode.cbc));
      final encrypted = encrypter.encrypt(plainText, iv: IV.fromUtf8(pin * 2));
      return encrypted.base64;
    } catch (e) {
      throw AppError(message1: 'Error', message2: 'Please enter correct PIN',code: 10000);
      // throw AppError.common();
    }
  }

  static String decrypt(String encryptedText, String pin) {
    try {
      final encrypter =
          Encrypter(AES(Key.fromUtf8(pin * 4), mode: AESMode.cbc));
      final decrypted =
          encrypter.decrypt64(encryptedText, iv: IV.fromUtf8(pin * 2));
      return decrypted;
    } catch (e) {
      throw AppError(message1: 'Error', message2: 'Please enter correct PIN',code: 10000);
    }
  }

  static Future<String> hash(String data) async {
    try {
      final bytes = utf8.encode(data);
      final digest = sha256.convert(bytes);
      return digest.bytes
          .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
          .join('');
    } catch (e) {
      throw AppError.common();
    }
  }

  static encryptUsingRSA(String encryptedMessage) async {
    // try {
    //   String publicKey = (await CredentialDataSourceImpl.readFromFile(
    //       PersistenceResources.certificatePem));
    //   String encrypted1 = RSAPublicKey.fromPEM(publicKey).encrypt('12345678');
    //   return encrypted1;
    // } catch (e,s) {
    //   print("Error ${e} $s") ;
    // }
  }

  static decryptUsingRSA(String encryptedMessage) async {
    try {
      String pri = (await CredentialDataSourceImpl.readFromFile(
          PersistenceResources.privatekey));
      String publicKey = (await CredentialDataSourceImpl.readFromFile(
          PersistenceResources.certificatePem));
//       pri = '''
// -----BEGIN PRIVATE KEY-----
// MIIJQQIBADANBgkqhkiG9w0BAQEFAASCCSswggknAgEAAoICAQC2p/PL2usWxhKU
// +MjD0Q+HbjfCdP5IxVSegcWX5aJfEt+J6OdJIcN/QdzcJjEjPaVAaiTz7oVY6ZYD
// 8GNITkckOw0oXFZnGKUZsZCdwe7cZKgo3dfxk6PCyL9L0+qHX5Lne2qUXGmwYyDM
// o9KrtlMVxCbew4ocNGL9qML21OBpQBgz7TCu83wUWZaV+VHp+UZBfAzVc8E3BTe0
// bKWVL+MFewHmBZ+nFE5/yBsHbuBj0y2GeCzT8wK6UhA/mM99mcyY3KVmp9xGEWoI
// 9C1dQVd4uEKkkpS+CvobF+jC5KCS+8tU9JCCqRpk+/fzfcH4QnwJ1DCTrygSSnxs
// 7DcwOihti68NI2tl3DgrNs6YcD4w/uKGfhqM/MkL1v4JwW5uUFV9teAQh49JkHrE
// h3FM8Um8cwiiSpliTGHrqWkw60xKhHa3t7H3hw6eY7FpXosPt6HhNg/kMI4OXuSH
// be4oDPimL5oYSv7PaT/zlvIOqamMCfle83fy0L5QPzxk5qv7p5X940KKX7zTlzRq
// 1lyw5cSQyaW8iMXhA/XdtkJh8aPMO6JJ+1bXCnzxkMLyeuRaT3jtkJZo7YjeW0l6
// Wv+Pr5Wa9P9IImzAvKCoWRYohBNCcQTMqbTeue3ERM0aGuFfSyFVM/gSShEQiLEL
// a3etp86eg9meIQ5Cssil+F7fWZFk/QIDAQABAoICAAWQmbWM6+X7uYvfBdmBaw8I
// j/EADic6wS3lwkFdy6lIh+r0X5IzfHifZxKF+gVFgYgJiSqtX6lVJIQ7igAlR7br
// iFEXJG1rq3axmY2qNOlzX57ZyL8hbQx9f+aC2ahaLxLtCFLmJd+BME9LxnADfrCG
// aLDCFa5voiccQc8HWUxGREvWCXUAZ2KvVWPS/r3kIacpF7MBHdKGpCspDDppWmn2
// VMPPSWKWacssK4v5ws2ycgv2FAI5FczbZzH+KS7TGrqlg5yHDLJNzC84UTwqxiF1
// a60GkjrgAWgF6HTXm6oeuxPRh6g+GAHE83RFppKLuVULU+zhRJVEvlm121CVf68Z
// hLzuH6J7PgFnpcus0BY7fStCuxgwCe7as2Bx/KV/epR7qo9spJs/q0WfRUO2vYW6
// q4u7/soUxq0NP4kT4LBWXYd5hVDh/nSkSXoo/ZSoKo4yh8HbSk3+/85UlTN+s4Wq
// rmzwk/UKmj8XmHUn8BXJNSVeVLq+zf+8eH2kz55nnA+sMwkSLuJx9ZPU7WHogDwx
// DAwRVEtxpeQYDW+bBs8m0yfXft1wHDnRCw46+gaeSADai5GQ+WgY1H+G54psPJ+T
// G3i/ZffrXwDet053q1+P3Q54aMbPZT3ifUUBDdWf5zY6YJEMY2uXHSYelJ6Q7n+h
// TN3c/ldlCJNl9r9kodbBAoIBAQDMmi3OajayQI9D8GNjhOhURdKaoLAF48bbj2H8
// xBBSpkPK2rFo/DaT/EpPODbBOkwSWh83Wd7hEL2bCdzh/41waK6s7Dc+UaHUplrk
// omdHH4RGuumVasvLk5sPi9grgY2j2yhNFRZkdegtUtMaEsUXZfpfJS7UZRB/e2ja
// HB7Ai2BAlaiOgf8ICc3CI1eg1i4KFgNFeRpn79H7bxHLCSo7MPR3EoF8A2qDGmF6
// J8qhU7JznPkEyzUcDhtaJEOe9NivO+IUFh85dFsJf9x9J2ipetMQhlhyAkRr4FAR
// npDRNU6uJjGMQv9q4clC35U9kmRpY/wIcwRQlT/GYN3HpGTZAoIBAQDkim33VhHR
// m7mnPSwVC6JMql5BMotGdURjV1gvtlB4Pywf97n/M3DNrAqaqbP5tczWeYz2t665
// xbSa0b0TanTjGCRYXlvwRSdJc117OWRu5pRa3casYhc+NSTnYFYMKH8XOwLsngo8
// Ay56WPXu0iH8B5DsQ+z9BcFbCMUBtzJkSgucAL3uo6DovgAqjGjXP1P3sDuFwOx7
// iuiFYLvgYA8dotMVJKyIBYvZJmT6jKlImyChfkCSSRsSBj6vQuUCec5b8DThoNNt
// 8TUSXSIEzghgSlaUPDcbuOeQYQQIYlh3w2hcF1ueYA/v0HfJXWW+Hxfadb2NQTAa
// k2srTm+SR9rFAoIBAGDXqU7GX1VH0YfqxGBajE03L1QZMrfW9E0ANPUbKE62e+gM
// U2TJ3Ft3UwTkKqaTHWaiWZwtYZ1N+zDjHjWqbBwEsIkQ1aUdpmesxeDqLdAwTr/b
// wKwEfKnDF+Xn303YaF5iYVT64jpyxI6PYXQ55igJENTwGJZXr9Nnal2yaavhTJHF
// RJ8PUNNRMJ7vc46hUfFcMfg0Nhd0IAPOsrFTiTWzGkMx8y/rvgKH/hN/uh1aLGEk
// r4lhVaYN10x3VbprUhS/V2cCgY0EUgLRDl/+wz9U74omzL5J7HDTH5L3Zrxfavpr
// AZDONW81p7mLcmxOWlC4DpdBOY2a1zDisJbKbSECggEAV2c5tyYLmoZb8kHK4iGY
// 6Ikfkv+plEC07ukwqM6o59QBJBix4Y/izEXHqG7OjemhdUT3TEPjZtjdwXgFP6+v
// FErfW4x6zOElrUmZrs68Qk2c30OB/9tj2D6q5nJJdkzmjhPbgnLOpzTwSYpMRBHJ
// PYIHQtSXhgz1bcNk1MsjUoee+QKvoNyjZV+E4MDiN6/YhRm5KeYmivkNBDWCpMUY
// AtWKtMNZ2IuGeH3ekJPLCiGJ0TlfqJKc77/DqXOD8fZznWW4U7IWKi3dhjBoGj5R
// pcHIati8mrWUmfsAd9Rk0SjCeLXWLDPA5I5twW0exB9QGBR/cc5Ef2VxzxYoRWGF
// oQKCAQAelKKcSR1sfYi+iqYmN8vkYJ8hNGr5nKxr8QfLhuZkex/9X25g32M367cy
// wow9HzzSqC2ZBeVPIBGwyFMsp/+J9fjR9RLOIK4qMI9J43Ppv0r9PIrp330YRLv1
// mjn91H6c2OvU04928fhkVsvY2zSOEt+BJR6TMv3BChVu1V63fN8VXKHZb3O1PMOO
// OFVNsZfS0RxYVs4zAsk0dvlwo41wj3nVMPxft/Glvs+koBLUUUhTs3FgPG6ePO49
// IA6QLv0cPe3WkqleitDDbphQFL8vJh2nP5rtj5cVq3kcc4mknQSSIyJWJpExRP33
// W5GuIaHhZje1ldpUNRezS9y1vEGB
// -----END PRIVATE KEY-----
// ''';
//   publicKey = '''
// -----BEGIN PUBLIC KEY-----
// MIICIjANBgkqhkiG9w0BAQEFAAOCAg8AMIICCgKCAgEAtqfzy9rrFsYSlPjIw9EP
// h243wnT+SMVUnoHFl+WiXxLfiejnSSHDf0Hc3CYxIz2lQGok8+6FWOmWA/BjSE5H
// JDsNKFxWZxilGbGQncHu3GSoKN3X8ZOjwsi/S9Pqh1+S53tqlFxpsGMgzKPSq7ZT
// FcQm3sOKHDRi/ajC9tTgaUAYM+0wrvN8FFmWlflR6flGQXwM1XPBNwU3tGyllS/j
// BXsB5gWfpxROf8gbB27gY9Mthngs0/MCulIQP5jPfZnMmNylZqfcRhFqCPQtXUFX
// eLhCpJKUvgr6GxfowuSgkvvLVPSQgqkaZPv3833B+EJ8CdQwk68oEkp8bOw3MDoo
// bYuvDSNrZdw4KzbOmHA+MP7ihn4ajPzJC9b+CcFublBVfbXgEIePSZB6xIdxTPFJ
// vHMIokqZYkxh66lpMOtMSoR2t7ex94cOnmOxaV6LD7eh4TYP5DCODl7kh23uKAz4
// pi+aGEr+z2k/85byDqmpjAn5XvN38tC+UD88ZOar+6eV/eNCil+805c0atZcsOXE
// kMmlvIjF4QP13bZCYfGjzDuiSftW1wp88ZDC8nrkWk947ZCWaO2I3ltJelr/j6+V
// mvT/SCJswLygqFkWKIQTQnEEzKm03rntxETNGhrhX0shVTP4EkoREIixC2t3rafO
// noPZniEOQrLIpfhe31mRZP0CAwEAAQ==
// -----END PUBLIC KEY-----
// ''';
      // testEn(pri, publicKey);
      String privateKeyString = pri;
      // print("Decrypting $privateKeyString $encryptedMessage");
      //  RSAPrivateKey _key = RSAPrivateKey.fromPEM(privateKeyString);
      //  String decrypted = _key.decrypt(encryptedMessage);
      // var result =
      //     await frsa.RSA.decryptPKCS1v15(encryptedMessage, privateKeyString);
      // print(result);
      print("privateKeyString $privateKeyString");
      // var privateKey = parsePrivateKeyFromPem(privateKeyString);
      // final encryptedData = base64Decode(encryptedMessage);
      // final decryptedData = rsaDecrypt(privateKey, encryptedData);
      // print("decryptedData $decryptedData");
    } catch (e, s) {
      print("Problem while decryption $s");
    }
  }

  // static Uint8List rsaDecrypt(RSAPrivateKey privateKey, Uint8List data) {
  //   final decryptor = PKCS1Encoding(RSAEngine())
  //     ..init(
  //         false, // false = decryption
  //         PrivateKeyParameter<RSAPrivateKey>(privateKey));
  //   return decryptor.process(data);
  // }

  // static RSAPrivateKey parsePrivateKeyFromPem(String pem) {
  //   final rows = pem.trim().split(RegExp(r'\r\n?|\n'));
  //   final privateKeyString = rows
  //       .skipWhile((row) => row.startsWith('-----BEGIN'))
  //       .takeWhile((row) => !row.startsWith('-----END'))
  //       .map((row) => row.trim())
  //       .join('');
  //   return psaFromS(privateKeyString);
  // }

  // static psaFromS(String privateKeyString) {
  //   List<int> privateKeyDER = base64Decode(privateKeyString);
  //   var asn1Parser = ASN1Parser(privateKeyDER as Uint8List);
  //   final topLevelSeq = asn1Parser.nextObject() as ASN1Sequence;
  //   final privateKey = topLevelSeq.elements[2];

  //   asn1Parser = ASN1Parser(privateKey.contentBytes());
  //   final pkSeq = asn1Parser.nextObject() as ASN1Sequence;

  //   final modulus = pkSeq.elements[1] as ASN1Integer;
  //   final privateExponent = pkSeq.elements[3] as ASN1Integer;
  //   final p = pkSeq.elements[4] as ASN1Integer;
  //   final q = pkSeq.elements[5] as ASN1Integer;

  //   return pointy.RSAPrivateKey(
  //       modulus.valueAsBigInteger,
  //       privateExponent.valueAsBigInteger,
  //       p.valueAsBigInteger,
  //       q.valueAsBigInteger);
  // }
}


// class TestAppEncryter {
//   static String encrypt(
//     String plainText,
//   ) {
//     try {
//       final key = Key.fromUtf8('12345678901234567890123456789012');
//       final iv = IV.fromUtf8('1234567890123456');

//       final encrypter = Encrypter(AES(key));

//       final encrypted = encrypter.encrypt(plainText, iv: iv);
//       return encrypted.base64;
//     } catch (e) {
//       print("Error");
//       throw AppError(
//           message1: 'Error', message2: 'Please enter correct PIN');
//       // throw AppError.common();
//     }
//   }

//   static String decrypt(
//     String encryptedText,
//   ) {
//     try {
//       final key = Key.fromUtf8(
//           '5334533453345334533453345334533453345334533453345334533453345334');
//       final iv = IV.fromUtf8(
//           '5334533453345334533453345334533453345334533453345334533453345334');

//       final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
//       final decrypted = encrypter.decrypt64(encryptedText, iv: iv);
//       return decrypted;
//     } catch (e) {
//       throw AppError(
//           message1: 'Error', message2: 'Please enter correct PIN');
//     }
//   }

//   static Future<String> hash(String data) async {
//     try {
//       final bytes = utf8.encode(data);
//       final digest = sha256.convert(bytes);
//       return digest.bytes
//           .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
//           .join('');
//     } catch (e) {
//       throw AppError.common();
//     }
//   }
// }
