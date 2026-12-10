import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:wallet/main.dart';

class AuthDataSourceImpl {
  static Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  static Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/walletfile.txt');
  }

  static deleteFile() async {
    final file = await _localFile;
    await file.delete();
  }

  static writeToFile(String email, String encryptedPassword) async {
    final file = await _localFile;
    file.writeAsString('$email,$encryptedPassword');
  }

  static Future<String> readFromFile() async {
    try {
      final file = await _localFile;
      final contents = await file.readAsString();
      return contents;
    } catch (e) {
      return '';
    }
  }
}

class UserStorage {
  static bool hasUser() {
    String? data = sharedPreferences.getString("cwallethef/user");
    return data != null;
  }

  static User getUser() {
    String data = sharedPreferences.getString("cwallethef/user") ?? "";
    return User.fromJson(jsonDecode(data));
  }

  static void setUser(User user) {
    sharedPreferences.setString("cwallethef/user", jsonEncode(user.toJson()));
  }

  static void clearUser() {
    sharedPreferences.remove(
      "cwallethef/user",
    );
  }
}

User userFromJson(String str) => User.fromJson(json.decode(str));

String userToJson(User data) => json.encode(data.toJson());

class User {
  String? key;
  String? name;
  String? mobile;
  String? email;
  String? image;
  String? id;
  String? webLogin;
String? webLoginUrl;
  User({this.key, this.name, this.mobile, this.email, this.image, this.id,this.webLogin, this.webLoginUrl});

  User copyWith(
          {String? key,
          String? name,
          String? mobile,
          String? email,
          String? image,
          String? id,
          String? webLogin,
          String? webLoginUrl
          }) =>
      User(
          key: key ?? this.key,
          name: name ?? this.name,
          mobile: mobile ?? this.mobile,
          email: email ?? this.email,
          image: image ?? this.email,
          webLogin: webLogin??this.webLogin,
          webLoginUrl: webLoginUrl??this.webLoginUrl,
          id: id ?? this.id);

  factory User.fromJson(Map<String, dynamic> json) => User(
        key: json["key"],
        name: json["name"],
        webLogin: json["webLogin"],
        mobile: json["mobile"],
        email: json["email"],
        image: json["image"],
        webLoginUrl: json["webLoginUrl"],
      );

  Map<String, dynamic> toJson() => {
        "key": key,
        "name": name,
        "webLogin":webLogin,
        "mobile": mobile,
        "email": email,
        "image": image,
        "webLoginUrl":webLoginUrl
      };
}
