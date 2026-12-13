import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<bool> saveProfileImage(
  Uint8List bytes, {
  required String fileName,
}) async {
  await FilePicker.platform.saveFile(
    fileName: fileName,
    type: FileType.image,
    allowedExtensions: const ['jpg', 'png', 'webp', 'gif'],
    bytes: bytes,
  );
  return true;
}
