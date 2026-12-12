import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class LocalPhoto {
  static const String fileName = 'photo.jpeg';
  static const int maxSide = 200;

  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(path.join(dir.path, fileName));
  }

  static Future<File?> load() async {
    final f = await _file();
    return await f.exists() ? f : null;
  }

  static Future<File?> save(File captured) async {
    try {
      final decoded = img.decodeImage(await captured.readAsBytes());
      if (decoded == null) return null;
      final small = decoded.width >= decoded.height
          ? img.copyResize(decoded, width: maxSide)
          : img.copyResize(decoded, height: maxSide);
      final f = await _file();
      await f.writeAsBytes(img.encodeJpg(small, quality: 80), flush: true);
      await FileImage(f).evict();
      return f;
    } catch (e) {
      return null;
    }
  }
}
