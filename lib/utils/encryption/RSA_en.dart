import 'dart:convert';
import 'dart:typed_data';
import 'package:asn1lib/asn1lib.dart';
import 'package:pointycastle/asymmetric/pkcs1.dart';
import 'package:pointycastle/export.dart';

class AppRSA {
  static RSAPrivateKey parsePrivateKeyFromPem(String pem) {
    // Remove PEM headers and footers

    final cleanPem = pem
        .replaceAll('-----BEGIN RSA PRIVATE KEY-----', '')
        .replaceAll('-----END RSA PRIVATE KEY-----', '')
        .replaceAll('\n', '')
        .replaceAll('\r', '')
        .trim();

    // Decode the Base64 key
    final base64Key = base64Decode(cleanPem);
    // Decode Base64 key data
    // final base64Key = base64.decode(lines.join());
    final asn1Parser = ASN1Parser(base64Key);

    // Parse the ASN.1 sequence
    final sequence = asn1Parser.nextObject() as ASN1Sequence;

    // Extract key components
    final modulus = (sequence.elements![1] as ASN1Integer).valueAsBigInteger!;
    final privateExponent =
        (sequence.elements![3] as ASN1Integer).valueAsBigInteger!;
    final p = (sequence.elements[4] as ASN1Integer).valueAsBigInteger!;
    final q = (sequence.elements![5] as ASN1Integer).valueAsBigInteger!;

    // Construct and return the private key
    return RSAPrivateKey(modulus, privateExponent, p, q);
  }

  static Uint8List rsaDecrypt(RSAPrivateKey privateKey, Uint8List data) {
    final decryptor = PKCS1Encoding(RSAEngine())
      ..init(
          false, // false = decryption
          PrivateKeyParameter<RSAPrivateKey>(privateKey));
    return decryptor.process(data);
  }

  static run(String encryptedBase64Data, String privateKeyPem) {
//   privateKeyPem = '''
// $privateKeyPem
// ''';

    try {
      // Parse the private key
      final privateKey = parsePrivateKeyFromPem(privateKeyPem);

      // Decode the encrypted data
      final encryptedData = base64Decode(encryptedBase64Data);

      // Decrypt the data
      final decryptedData = rsaDecrypt(privateKey, encryptedData);

      print("Decrypted Data: Fateh - ${utf8.decode(decryptedData)}");
      return utf8.decode(decryptedData);
    } catch (e) {
      print("Error during decryption: $e");
    }
  }
}
