import 'dart:convert';
import 'dart:math';

import 'package:wallet/main.dart';

class ContactStorage {
  static String keyData = "wallet/contact";
  static validateEntry(String email, String mobile) {
    List<String> _contacts = sharedPreferences.getStringList(keyData) ?? [];
    _contacts = _contacts
        .where((element) =>
            jsonDecode(element)["partnerEmail"] == email ||
            jsonDecode(element)["partnerMobileNumber"] == mobile)
        .toList();
    print("Contacts are${_contacts.length}");
    return _contacts.isNotEmpty;
  }

  static createContact(Map<String, dynamic> data) {
    List<String> _contacts = sharedPreferences.getStringList(keyData) ?? [];

    String name = (data['partnerEmail'].toString().split(',')[0]);
    print("Name is $name");
    data['partnerEmail'] = (data['partnerEmail'].toString().split(',')[1]);
    data['partnerName'] = "${name}";
    _contacts.add(jsonEncode(data));

    sharedPreferences.setStringList(keyData, _contacts);
  }

  static updateContact(
      Map<String, dynamic> data, Map<dynamic, dynamic> oldData) {
    List<String> _contacts = sharedPreferences.getStringList(keyData) ?? [];
    int index = _contacts.indexOf(jsonEncode(oldData));
    List<String> nameAndEmail = data['partnerEmail'].toString().split(',');
    data['partnerName'] = nameAndEmail[0];
    data['partnerEmail'] = nameAndEmail[1];
    if (index < 0) {
      _contacts.add(jsonEncode(data));
    } else {
      _contacts[index] = jsonEncode(data);
    }
    sharedPreferences.setStringList(keyData, _contacts);
  }

  static deleteContact(int index) {
    List<String> _contacts = sharedPreferences.getStringList(keyData) ?? [];
    _contacts.removeAt(index);
    sharedPreferences.setStringList(keyData, _contacts);
  }

  static List getContacts() {
    List<String> _contacts = sharedPreferences.getStringList(keyData) ?? [];

    
    _contacts.sort((a, b) =>
        jsonDecode(a)["partnerName"]!.compareTo(jsonDecode(b)["partnerName"]!));

    return _contacts.map((e) => jsonDecode(e)).toList();
  }
}

