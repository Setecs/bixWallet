// // import 'dart:convert';
// // import 'dart:typed_data';
// // import 'package:asn1lib/asn1lib.dart';
// // import 'package:pointycastle/export.dart';
// // import 'package:pointycastle/signers/rsa_signer.dart';
// // import 'package:crypto/crypto.dart' as crypto;
// // import 'dart:convert';
// // import 'package:pointycastle/asymmetric/api.dart';

// // RSAPublicKey parsePublicKeyFromPem(String pemString) {
// //  // Remove PEM headers and footers
// //   final rows = pemString
// //       .replaceAll("-----BEGIN PUBLIC KEY-----", "")
// //       .replaceAll("-----END PUBLIC KEY-----", "")
// //       .replaceAll("\n", "");
// //   final publicKeyBytes = base64Decode(rows);

// //   // Parse ASN.1 data
// //   final asn1Parser = ASN1Parser(publicKeyBytes);
// //   final topLevelSeq = asn1Parser.nextObject() as ASN1Sequence;

// //   // The second element of the top-level sequence contains the RSA key
// //   final bitString = topLevelSeq.elements![1] as ASN1BitString;
// //   final keyParser = ASN1Parser(bitString.stringValue as Uint8List);
// //   final publicKeySeq = keyParser.nextObject() as ASN1Sequence;

// //   // Extract modulus and exponent
// //   final modulus = (publicKeySeq.elements![0] as ASN1Integer).valueAsBigInteger!;
// //   final exponent = (publicKeySeq.elements![1] as ASN1Integer).valueAsBigInteger!;

// //   return RSAPublicKey(modulus, exponent);
// // }
// // class DigitalSignatureHelper {
// //   // Sign a message with a private key
// //   static String sign(String message, RSAPrivateKey privateKey) {
// //     final signer = RSASigner(SHA256Digest(), '0609608648016503040201');
// //     signer.init(true, PrivateKeyParameter<RSAPrivateKey>(privateKey));

// //     final signature =
// //         signer.generateSignature(Uint8List.fromList(utf8.encode(message)))
// //             as RSASignature;
// //     return base64Encode(signature.bytes);
// //   }

// //   // Verify a signature with a public key
// //   static bool verify(
// //     String message,
// //     String signature,
// //     String publicPem
// //   ) {
// //     final signer = RSASigner(SHA256Digest(), '0609608648016503040201');
// //     RSAPublicKey publicKey = parsePublicKeyFromPem(publicPem);
// //     signer.init(false, PublicKeyParameter<RSAPublicKey>(publicKey));

// //     final signatureBytes = base64Decode(signature);
// //     final sig = RSASignature(signatureBytes);

// //     return signer.verifySignature(
// //         Uint8List.fromList(utf8.encode(message)), sig);
// //   }
// // }

// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:asn1lib/asn1lib.dart';
// import 'package:pointycastle/asymmetric/api.dart';
// import 'package:pointycastle/export.dart';
// import 'package:pointycastle/digests/sha256.dart';
// import 'package:pointycastle/signers/rsa_signer.dart';
// import 'package:pointycastle/export.dart' as pointy;

// /// Sign the text using RSA private key
// String sign(String text, RSAPrivateKey privateKey) {
//   final signer = RSASigner(SHA256Digest(), '0609608648016503040201');
//   signer.init(true, PrivateKeyParameter<RSAPrivateKey>(privateKey));
//   final signature =
//       signer.generateSignature(Uint8List.fromList(utf8.encode(text)));
//   return base64Encode(signature.bytes);
// }

// /// Verify the signature using RSA public key
// bool verify(String text, String signature, RSAPublicKey publicKey) {
//   final signer = RSASigner(SHA256Digest(), '0609608648016503040201');
//   signer.init(false, PublicKeyParameter<RSAPublicKey>(publicKey));
//   final sigBytes = base64Decode(signature);
//   final sig = RSASignature(sigBytes);
//   return signer.verifySignature(Uint8List.fromList(utf8.encode(text)), sig);
// }

// void testVerify() {
//   // Parse the keys

//   // Sign the text
//   // final signature = sign('text', privateKey);
//   // print("Signature: $signature");

//   // Verify the signature
//   final verificationResult = verify(
//       'Fateh',
//       'ID+fRUYVMgJ2FpZyzfcrk6hhyG8HtaZNsN0OsDF/2ILnIFHV2YgoZLRxVlwZ4LLoLw5W3HMLe+PdoCyM9D5aMrCV2j307asYHnYIH5ydhrh2TwIy0vG0rIh56I91XLGda6iqlj28LcbzPf2lxGxrWGI/iGIXUWzKntncciwP3tl8BFJL2M7TSWjcO0Ua04T4eeISrigISSLCrw3nvJLmoB8j7vX7WruPmHFvWvFAK4zfvkqGCtCJB9FRpzVXp+yR2FqjS1eI7zjSJjMTeKLRywCIdUKcNIblMNqlB+qJ4g4ZQGlVm9jv90ic6lBo7WUwao1eBv7okh3hANniXUf2h29FLBtpSwbsPDpoo4b/DS3b4osgqSZbBOVkr77Ss9u3ow6zvp2tTB/pcD+GJgedaHbCZm5oT66TrlHURYbOgL1JyDaaj2R43RPgFrHuyN83biQJv9z8XVb7/AXCeEdP90933CBia3dEJDyM9yemiM9bJd/7H4LOHM29eUkJPwMv8MwROoFdq/6ajJN+6iSDGrbIZNDUQdDIMxYFyUsQoZAtd+KnFm8IOHnAMSgDNTddWyzBZ60C15UyUQqmdFdthUnK11dy6KkMxTDgPeQUWGytbnuTBFwFSAn7/OzU3i362vZaHjemajG4sFgCpwANshkC0k6htHieYJ34neE0FdI=',
//       fromPEM(''));
//   print("Verification result: $verificationResult");
// }

// _keyFromString(String publicKeyString) {
//   List<int> publicKeyDER = base64Decode(publicKeyString);
//   final asn1Parser = ASN1Parser(publicKeyDER as Uint8List);
//   final topLevelSeq = asn1Parser.nextObject() as ASN1Sequence;
//   final publicKeyBitString = topLevelSeq.elements[1];

//   final publicKeyAsn = ASN1Parser(publicKeyBitString.contentBytes());
//   final publicKeySeq = publicKeyAsn.nextObject() as ASN1Sequence;
//   final modulus = publicKeySeq.elements[0] as ASN1Integer;
//   final exponent = publicKeySeq.elements[1] as ASN1Integer;

//   return pointy.RSAPublicKey(
//       modulus.valueAsBigInteger, exponent.valueAsBigInteger);
// }

// /// Create an [RSAPrivateKey] from the given PEM-String.
// RSAPublicKey fromPEM(String pemString1) {
//   const pemString = '''-----BEGIN PUBLIC KEY-----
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
//   final rows = pemString.trim().split(RegExp(r'\r\n?|\n'));
//   final privateKeyString = rows
//       .skipWhile((row) => row.startsWith('-----BEGIN'))
//       .takeWhile((row) => !row.startsWith('-----END'))
//       .map((row) => row.trim())
//       .join('');
//   // return RSAPublicKey.fromString(privateKeyString);
//   // final rows = pemString.trim().split(RegExp(r'\r\n?|\n'));
//   // final privateKeyString = rows
//   //     .skipWhile((row) => row.startsWith('-----BEGIN'))
//   //     .takeWhile((row) => !row.startsWith('-----END'))
//   //     .map((row) => row.trim())
//   //     .join('');
//   return _keyFromString(privateKeyString);
// }
