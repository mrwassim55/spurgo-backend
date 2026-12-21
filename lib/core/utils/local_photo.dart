import 'dart:io';
import 'package:dio/dio.dart' show MultipartFile;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/painting.dart';
import 'package:image_picker/image_picker.dart' show XFile;

// A photo picked on this device and not uploaded yet: a file path on phones, a `blob:` URL in the
// browser, where every dart:io File call throws.

bool isLocalPhoto(String path) => kIsWeb ? path.startsWith('blob:') : File(path).existsSync();

ImageProvider localPhoto(String path) =>
    kIsWeb ? NetworkImage(path) : FileImage(File(path)) as ImageProvider;

/// The multipart body for POST /upload.
Future<MultipartFile> photoPart(String path) async {
  if (!kIsWeb) return MultipartFile.fromFile(path, filename: path.split(RegExp(r'[/\\]')).last);
  final bytes = await XFile(path).readAsBytes();
  return MultipartFile.fromBytes(bytes, filename: 'photo.${photoExtension(bytes)}');
}

/// The server names the stored file after its extension, and a `blob:` URL has none: read it from the content.
String photoExtension(List<int> b) {
  if (b.length > 3 && b[0] == 0x89 && b[1] == 0x50) return 'png';
  if (b.length > 11 && b[0] == 0x52 && b[8] == 0x57) return 'webp'; // RIFF....WEBP
  if (b.length > 2 && b[0] == 0x47 && b[1] == 0x49) return 'gif';
  return 'jpg';
}
