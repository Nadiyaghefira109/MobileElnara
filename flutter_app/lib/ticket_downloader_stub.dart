import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const MethodChannel _downloaderChannel = MethodChannel('com.elnara.rumahsunat/downloader');

Future<bool> downloadTicketPng(Uint8List bytes, String fileName) async {
  if (!kIsWeb && Platform.isAndroid) {
    try {
      final saved = await _downloaderChannel.invokeMethod<bool>(
        'savePng',
        <String, dynamic>{
          'bytes': bytes,
          'fileName': fileName,
        },
      );
      return saved ?? false;
    } catch (_) {
      return false;
    }
  }
  return false;
}
