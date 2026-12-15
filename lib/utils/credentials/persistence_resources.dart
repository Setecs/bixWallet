import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/credentials/address_model.dart';
import 'package:wallet/utils/encryption/app_encrypter.dart';
import 'package:wallet/utils/encryption/key_vault.dart';
import 'package:wallet/utils/logger/app_logger.dart';
import 'package:wallet/utils/network/http_client_impl.dart';

//===================================================
class PersistenceResources {
  static String bixid = ".bixID";
  static String certificatePem = "certificate.pem";
  static String privatekey = "privatekey.der";
  static String bankCard = "bankcard.file";
  static String bankAccount = "bankaccount.file";
  static String bankCardDetail = "bankcardDetail.file";
  static String bankAccountDetail = "bankaccountDetail.file";
  static String debitCard = "debitcard.file";
  static String debitCardDetail = "debitcardDetail.file";
  static String creditCardData = "creditCardData.credit";
  static String debitCardData = "debitCardData.debit";
  static String bankAccountData = "bankAccountData.bank";
}

//=================================================================
class CredentialDataSourceImpl {
  static Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  static Future<File> getLocalFile(String fileName) async {
    final path = await _localPath;
    return File('$path/$fileName');
  }

  static Future<bool> isCredentialsExist(String fileName) async {
    final file = await getLocalFile(fileName);
    return file.exists();
  }

  static deleteFile(String fileName) async {
    final file = await getLocalFile(fileName);
    await file.delete();
  }

  static List<String> get protectedFiles => [
        PersistenceResources.bankCard,
        PersistenceResources.bankCardDetail,
        PersistenceResources.creditCardData,
        PersistenceResources.debitCard,
        PersistenceResources.debitCardDetail,
        PersistenceResources.debitCardData,
        PersistenceResources.bankAccount,
        PersistenceResources.bankAccountDetail,
        PersistenceResources.bankAccountData,
      ];

  static writeToFile(String fileName, String data) async {
    final file = await getLocalFile(fileName);
    final String contents = protectedFiles.contains(fileName)
        ? await KeyVault.sessionEncrypt(data)
        : data;
    await file.writeAsString(contents, flush: true);
  }

  static Future<String> readFromFile(String fileName) async {
    try {
      final file = await getLocalFile(fileName);
      final contents = await file.readAsString();
      if (KeyVault.isEncrypted(contents)) {
        return await KeyVault.sessionDecrypt(contents);
      }
      return contents;
    } catch (e) {
      return '';
    }
  }

  static bool isSuccessWithData(Map<String, dynamic>? reply, int count) {
    if (reply == null || reply['status'] != 'Success') return false;
    if (count == 0) return true;
    final dynamic list = reply['data'];
    if (list is! List || list.length < count) return false;
    for (int i = 0; i < count; i++) {
      if (list[i] == null || list[i].toString().isEmpty) return false;
    }
    return true;
  }

  static Future<bool> saveAll(Map<String, String> files) async {
    try {
      for (final MapEntry<String, String> entry in files.entries) {
        await writeToFile(entry.key, entry.value);
      }
      return true;
    } catch (_) {
      for (final String fileName in files.keys) {
        try {
          if (await isCredentialsExist(fileName)) await deleteFile(fileName);
        } catch (_) {}
      }
      return false;
    }
  }

  static Future<void> protectStoredFiles() async {
    for (final String fileName in protectedFiles) {
      try {
        if (!await isCredentialsExist(fileName)) continue;
        final file = await getLocalFile(fileName);
        final String contents = await file.readAsString();
        if (contents.isEmpty || KeyVault.isEncrypted(contents)) continue;
        String plain = contents;
        if (fileName == PersistenceResources.creditCardData ||
            fileName == PersistenceResources.debitCardData) {
          plain = CardCvv.protectCardJson(contents);
        }
        await writeToFile(fileName, plain);
      } catch (_) {}
    }
  }
}

//==================================================
class CardCvv {
  static String _digits(String value) => value.replaceAll(RegExp(r'\D'), '');

  static String encode(String cvv, String cardNumber) {
    final String c = _digits(cvv);
    final String n = _digits(cardNumber);
    if (c.isEmpty || n.length < c.length) return '';
    final int len = c.length;
    final int mod = len == 4 ? 10000 : 1000;
    final int tail = int.parse(n.substring(n.length - len));
    final int diff = ((int.parse(c) - tail) % mod + mod) % mod;
    return diff.toString().padLeft(len, '0');
  }

  static String decode(String diff, String cardNumber) {
    final String d = _digits(diff);
    final String n = _digits(cardNumber);
    if (d.isEmpty || n.length < d.length) return '';
    final int len = d.length;
    final int mod = len == 4 ? 10000 : 1000;
    final int tail = int.parse(n.substring(n.length - len));
    return ((tail + int.parse(d)) % mod).toString().padLeft(len, '0');
  }

  static String protectCardJson(String json) {
    try {
      final Map<String, dynamic> card = jsonDecode(json);
      if (card.containsKey('cardCVV')) {
        card['cvvDiff'] = encode(
            (card['cardCVV'] ?? '').toString(), (card['cardNumber'] ?? '').toString());
        card.remove('cardCVV');
      }
      return jsonEncode(card);
    } catch (_) {
      return json;
    }
  }

  static Future<String> recover({required bool isDebit}) async {
    try {
      final Map<String, dynamic> card = jsonDecode(
          await CredentialDataSourceImpl.readFromFile(isDebit
              ? PersistenceResources.debitCardData
              : PersistenceResources.creditCardData));
      return decode((card['cvvDiff'] ?? '').toString(),
          (card['cardNumber'] ?? '').toString());
    } catch (_) {
      return '';
    }
  }
}

//==================================================
class FinancialData {
  static String _text(dynamic value) {
    final String s = (value ?? '').toString().trim();
    return s.isEmpty ? '-' : s;
  }

  static Map<String, String> addressFields(
      Address address, String? mobileNumber) {
    return {
      'address1': address.address1,
      'address2': address.address2,
      'city': address.city,
      'state': address.state,
      'zipCode': address.zipCode,
      'country': address.country,
      'phone': mobileNumber == null ? '' : mobileNumber.toString(),
    };
  }

  static Future<Map<String, String>?> cardFields(
      {required bool isDebit}) async {
    try {
      final String stored = await CredentialDataSourceImpl.readFromFile(
          isDebit
              ? PersistenceResources.debitCardData
              : PersistenceResources.creditCardData);
      if (stored.isEmpty) return null;
      final Map<String, dynamic> card = jsonDecode(stored);
      final String cardNumber = (card['cardNumber'] ?? '').toString();
      final String cvv = CardCvv.decode(
          (card['cvvDiff'] ?? '').toString(), cardNumber);
      if (cardNumber.isEmpty || cvv.isEmpty) return null;
      return {
        isDebit ? 'debitCardFriendlyName' : 'cardFriendlyName':
            _text(card['cardFriendlyName']),
        'cardOwner': _text(card['cardOwner']),
        'company': _text(card['company']),
        'cardNumber': cardNumber,
        'cardCVV': cvv,
        'expirationMonth': _text(card['expirationMonth']),
        'expirationYear': _text(card['expirationYear']),
        'cardType': isDebit ? 'Debit' : 'Credit',
      };
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, String>?> bankAccountFields() async {
    try {
      final String stored = await CredentialDataSourceImpl.readFromFile(
          PersistenceResources.bankAccountData);
      if (stored.isEmpty) return null;
      final Map<String, dynamic> account = jsonDecode(stored);
      if ((account['routingNumber'] ?? '').toString().isEmpty ||
          (account['accountNumber'] ?? '').toString().isEmpty) {
        return null;
      }
      return {
        'bankAccountFriendlyName': _text(account['bankAccountFriendlyName']),
        'bankName': _text(account['bankName']),
        'accountOwner': _text(account['accountOwner']),
        'routingNumber': account['routingNumber'].toString(),
        'accountNumber': account['accountNumber'].toString(),
        'accountType': _text(account['accountType']),
      };
    } catch (_) {
      return null;
    }
  }
}

//==================================================
class TestPersistanceResources {
  static display() async {
    String senderEmail =
        (await AuthDataSourceImpl.readFromFile()).split(',')[0];

    String bixid = (await CredentialDataSourceImpl.readFromFile(
        '$senderEmail${PersistenceResources.bixid}'));
    AppLogger.logMessage(bixid);

    String cert = (await CredentialDataSourceImpl.readFromFile(
        PersistenceResources.certificatePem));
    AppLogger.logMessage(cert);

  }
}

//================================================================
class Identityvalidator {
  static Future<bool> isIdentityFileExist() async {
    String senderEmail =
        (await AuthDataSourceImpl.readFromFile()).split(',')[0];
    bool isExist = await CredentialDataSourceImpl.isCredentialsExist(
        '$senderEmail${PersistenceResources.bixid}');
    if (isExist) {
      AppLogger.logMessage("BIXID existed !");
      return isExist;
    } else {
      AppLogger.logMessage("BIXID does not exist !");
      return isExist;
    }
  }

  static Future<bool> isIdentityAddressExist() async {
    String senderEmail =
        (await AuthDataSourceImpl.readFromFile()).split(',')[0];
    String bixid = (await CredentialDataSourceImpl.readFromFile(
        '$senderEmail${PersistenceResources.bixid}'));
    if (!isJsonValid(bixid)) {
      AppLogger.logMessage("Invalid BIXID !");
    }
    Map<String, dynamic> bixidMap = jsonDecode(bixid);
    //bixid
    String addressTag = bixidMap["Address"]; //: "--------------",
    if (addressTag.isEmpty) {
      AppLogger.logMessage(
          "Please enter address on https://bixportal.com !");
      return false;
    } else {
      return true;
    }
  }

  /*static Future<bool> checkOnTheFlyAddressExist(String bixid) async {
    Map<String, dynamic> bixidMap = jsonDecode(bixid);
    bool isValid = true;
    //bixid
    String error = "";
    String addressTag = bixidMap["Address"];//: "--------------",
    if(addressTag.isEmpty){
      AppLogger.logMessage("Please enter address on http://www.bixwallet.com !");
      error = "$error Address tag not found.";
      isValid = false;
    } 
    
    String address1 = bixidMap["address1"];
    //String address2 = bixidMap["address2"];
    String state = bixidMap["state"];
    String city = bixidMap["city"];
    String zipCode = bixidMap["zipCode"];
    String country = bixidMap["country"];

    if(address1.isEmpty){
      error = "$error \nAddress 1 is empty !";
      isValid = false;
    }

    if(state.isEmpty){
      error = "$error \nState is empty !";      
      isValid = false;
    }

    if(city.isEmpty){
      error = "$error \nCity is empty !";      
      isValid = false;
    }

    if(zipCode.isEmpty){
      error = "$error \nZipCode  is empty !";     
      isValid = false;
    }

    if(country.isEmpty){
      error = "$error \nCountry is empty !";      
      isValid = false;
    }
    AppLogger.logMessage("========== Errors in BIX ID Received ==========");
    AppLogger.logMessage(error);
    return isValid;
  }*/
  static bool isJsonValid(String jsonString) {
    try {
      jsonDecode(jsonString); // Attempt to decode the JSON string
      return true; // If no exception is thrown, it's valid JSON
    } catch (e) {
      return false; // If a FormatException occurs, the string is not valid JSON
    }
  }
}

//===================================================
class FetchCredentials {
  static Future<String> fetch(BuildContext context, String pin) async {
    KeyVault.unlock(pin);
    await CredentialDataSourceImpl.protectStoredFiles();
    String senderEmail =
        (await AuthDataSourceImpl.readFromFile()).split(',')[0];
    bool isExist = await CredentialDataSourceImpl.isCredentialsExist(
        '$senderEmail${PersistenceResources.bixid}');
    if (isExist) {
      AppLogger.logMessage("BIXID and Credentials alreay downloaded !");
      await _protectStoredKey(pin);
      return "";
    }
    AppLogger.logMessage(
        "BIXID and Credentials do not exisit so downloading !");
    var credentials;
    try {
      credentials = await HttpClientImpl.handleRequest(
        apiEndpoint: ApiEndpointProvider().wallet.fetchCredentials,
        body: {"senderEmail": senderEmail, 'sender': 'mobile'},
        responseConverter: (_) => _,
      );
    } catch (e) {
      AppLogger.logMessage("Error $e");
      return "Error $e";
    }
    if (credentials == null) {
      AppLogger.logMessage("Credentails are not available !");
      return "Problems when downloading credentails !";
    }

    if (credentials['status'] == 'Info' ||
        credentials['status'] == 'Error' ||
        credentials['data'] is! List ||
        (credentials['data'] as List).length < 3) {
      return "Problems when downloading credentails !";
    }
    final List data = credentials['data'];
    final dynamic chain = data[1];
    final String certificateChain = chain is List
        ? chain.map((c) => c.toString().trim()).join('\n')
        : chain.toString();

    AppLogger.logMessage("Storing Certificate chain  . . . . ");
    await CredentialDataSourceImpl.writeToFile(
        PersistenceResources.certificatePem, certificateChain);

    AppLogger.logMessage("Storing Private key . . . . ");
    await CredentialDataSourceImpl.writeToFile(PersistenceResources.privatekey,
        await KeyVault.encrypt(data[2].toString(), pin));

    AppLogger.logMessage("Storing BIXID . . . . ");
    await CredentialDataSourceImpl.writeToFile(
        '$senderEmail${PersistenceResources.bixid}', data[0].toString());

    return "";
  }

  static Future<void> _protectStoredKey(String pin) async {
    try {
      if (!await CredentialDataSourceImpl.isCredentialsExist(
          PersistenceResources.privatekey)) {
        return;
      }
      String stored = await CredentialDataSourceImpl.readFromFile(
          PersistenceResources.privatekey);
      if (stored.isEmpty || KeyVault.isEncrypted(stored)) {
        return;
      }
      await CredentialDataSourceImpl.writeToFile(
          PersistenceResources.privatekey, await KeyVault.encrypt(stored, pin));
    } catch (e) {
      AppLogger.logMessage("Private key protection failed");
    }
  }

  static Future<String> readPrivateKey(String pin) async {
    String stored = await CredentialDataSourceImpl.readFromFile(
        PersistenceResources.privatekey);
    if (!KeyVault.isEncrypted(stored)) {
      return stored;
    }
    return KeyVault.decrypt(stored, pin);
  }
}

//=======================================================
class DataExtractor {
  static Future<Address?> extractAddress() async {
    //AppLogger.logMessage("Fetching bixid from identity file !");
    if (!await Identityvalidator.isIdentityFileExist()) {
      //AppLogger.logMessage("Bixid does not exist !");
      return null;
    }

    //AppLogger.logMessage("Bixid exist and now fetching its contents !");
    String senderEmail =
        (await AuthDataSourceImpl.readFromFile()).split(',')[0];
    String bixid = (await CredentialDataSourceImpl.readFromFile(
        '$senderEmail${PersistenceResources.bixid}'));
    //AppLogger.logMessage("Bixid contents fetched and converting into JSON !");
    Map<String, dynamic> bixidMap = jsonDecode(bixid);
    //AppLogger.logMessage("Checking 'addressTag' exist !");
    /*if(!await Identityvalidator.isIdentityAddressExist()){
      AppLogger.logMessage("'addressTag' does not exist !");
        return null;
    }*/
    //AppLogger.logMessage("Extracting values !");
    String addressTag = bixidMap["Address"]; //: "--------------",
    String address1 = bixidMap["address1"];
    String address2 = bixidMap["address2"];
    String city = bixidMap["city"];
    String state = bixidMap["state"];
    String zipCode = bixidMap["zipCode"];
    String country = bixidMap["country"];
    //AppLogger.logMessage("Converting into address object !");
    Address address =
        Address(addressTag, address1, address2, city, state, zipCode, country);
    return address;
  }

  static Future<String?> extractMobile() async {
    //AppLogger.logMessage("Fetching bixid from identity file to extract mobile !");
    if (!await Identityvalidator.isIdentityFileExist()) {
      //  AppLogger.logMessage("Bixid does not exist !");
      return null;
    }

    // AppLogger.logMessage("Bixid exist and now fetching its contents !");
    String senderEmail =
        (await AuthDataSourceImpl.readFromFile()).split(',')[0];
    String bixid = (await CredentialDataSourceImpl.readFromFile(
        '$senderEmail${PersistenceResources.bixid}'));
    // AppLogger.logMessage("Bixid contents fetched and converting into JSON !");
    Map<String, dynamic> bixidMap = jsonDecode(bixid);
    // AppLogger.logMessage("**************************************");
    // AppLogger.logMessage(bixidMap);
    return bixidMap["mobileNumber"];
  }

  static Future<User?> extractData() async {
    //AppLogger.logMessage("Fetching bixid from identity file to extract mobile !");
    if (!await Identityvalidator.isIdentityFileExist()) {
      //  AppLogger.logMessage("Bixid does not exist !");
      return null;
    }

    // AppLogger.logMessage("Bixid exist and now fetching its contents !");
    String senderEmail =
        (await AuthDataSourceImpl.readFromFile()).split(',')[0];
    String bixid = (await CredentialDataSourceImpl.readFromFile(
        '$senderEmail${PersistenceResources.bixid}'));
    // AppLogger.logMessage("Bixid contents fetched and converting into JSON !");
    Map<String, dynamic> bixidMap = jsonDecode(bixid);
    // AppLogger.logMessage("**************************************");
    // AppLogger.logMessage(bixidMap);

    User user = User(
      email: bixidMap['email'],
      name: '${bixidMap['firstName']} ${bixidMap['lastName']}',
      mobile: bixidMap['mobileNumber'],
      id: bixidMap['bixID'],
    );
    return user;
  }

  static updateAddress(Address address) async {
    //AppLogger.logMessage("Fetching bixid from identity file to extract mobile !");

    // AppLogger.logMessage("Bixid exist and now fetching its contents !");
    String senderEmail =
        (await AuthDataSourceImpl.readFromFile()).split(',')[0];
    String bixid = (await CredentialDataSourceImpl.readFromFile(
        '$senderEmail${PersistenceResources.bixid}'));
    // AppLogger.logMessage("Bixid contents fetched and converting into JSON !");
    Map<String, dynamic> bixidMap = jsonDecode(bixid);
    // AppLogger.logMessage("**************************************");

    bixidMap["address1"] = address.address1;
    bixidMap["address2"] = address.address2;
    bixidMap["city"] = address.city;
    bixidMap["state"] = address.state;
    bixidMap["zipCode"] = address.zipCode;
    await CredentialDataSourceImpl.writeToFile(
        '$senderEmail${PersistenceResources.bixid}', jsonEncode(bixidMap));
  }
}
