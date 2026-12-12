import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_scalable_ocr/flutter_scalable_ocr.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

import 'package:wallet/utils/themes/app_theme.dart';

class OCRScanner {
  static show(BuildContext context, final Function getScannedText) async {
    XFile? file = await ImagePicker().pickImage(source: ImageSource.camera);
    InputImage inputImage = InputImage.fromFile(File(file!.path));

    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    List _list = [];
    final RecognizedText recognizedText =
        await textRecognizer.processImage(inputImage);

    String text = recognizedText.text;
    for (TextBlock block in recognizedText.blocks) {
      final Rect rect = block.boundingBox;
      final List<Point<int>> cornerPoints = block.cornerPoints;
      final String text = block.text;
      final List<String> languages = block.recognizedLanguages;

      for (TextLine line in block.lines) {
        // Same getters as TextBlock
        for (TextElement element in line.elements) {
          // Same getters as TextBlock
          print(element.text);
          _list.add(element.text);
        }
      }
    }
    showDialog(
        context: context,
        builder: (_) {
          return Dialog(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Extracted list:',
                  ),
                  for (int i = 0; i < _list.length; i++)
                    Padding(
                      padding: const EdgeInsets.all(3.0),
                      child: Text(_list[i].toString()),
                    ),
                  IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.close))
                ],
              ),
            ),
          );
        });
    // showDialog(
    //     context: context,
    //     builder: (_) {
    //       return ScalableOCR(
    //           paintboxCustom: Paint()
    //             ..style = PaintingStyle.stroke
    //             ..strokeWidth = 4.0
    //             ..color = ColorPalette.primaryColor100,
    //           boxLeftOff: 4,
    //           boxBottomOff: 2.7,
    //           boxRightOff: 4,
    //           boxTopOff: 2.7,
    //           boxHeight: MediaQuery.of(context).size.height / 5,
    //           getRawData: (value) {
    //             print("value $value");
    //             // inspect(value);
    //           },
    //           getScannedText: getScannedText);
    //     });
  }
}

class AppImagePicker {
  static Future<File?> pickSelfie() async {
    XFile? file = await ImagePicker().pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 30);
    if (file != null) {
      final directory = await getTemporaryDirectory(); // Temporary storage
      final targetPath = path.join(directory.path, "compressed.jpg");
      var result = await FlutterImageCompress.compressAndGetFile(
        file.path,
        targetPath,
        quality: 30,
      );
      print("File Size: ${File(file!.path).lengthSync()} ${File(result!.path).lengthSync()}");
      return _mirrorLikePreview(File(result.path), directory.path);
    }
    if (file != null) {
      return File(file.path);
    }

    return null;
  }

  static Future<File> _mirrorLikePreview(File source, String dir) async {
    try {
      final decoded = img.decodeImage(await source.readAsBytes());
      if (decoded == null) return source;
      final mirrored = img.flipHorizontal(img.bakeOrientation(decoded));
      final target = File(path.join(
          dir, "selfie_${DateTime.now().millisecondsSinceEpoch}.jpg"));
      await target.writeAsBytes(img.encodeJpg(mirrored, quality: 90));
      return target;
    } catch (e) {
      return source;
    }
  }

  static getFileSize(String filepath, int decimals) async {
    var file = File(filepath);
    int bytes = await file.length();
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"];
    var i = (log(bytes) / log(1024)).floor();
    return ((bytes / pow(1024, i)).toStringAsFixed(decimals)) +
        ' ' +
        suffixes[i];
  }
}
