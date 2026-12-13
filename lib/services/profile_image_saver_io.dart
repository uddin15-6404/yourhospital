import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

Future<bool> saveProfileImage(
  Uint8List bytes, {
  required String fileName,
}) async {
  final isMobile =
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
  final path = await FilePicker.platform.saveFile(
    fileName: fileName,
    type: FileType.image,
    allowedExtensions: const ['jpg', 'png', 'webp', 'gif'],
    bytes: isMobile ? bytes : null,
  );
  if (path == null) return false;
  if (!isMobile) {
    await File(path).writeAsBytes(bytes, flush: true);
  }
  return true;
}
