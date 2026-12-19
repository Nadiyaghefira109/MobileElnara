// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

/// Memilih gambar dari perangkat pada Flutter Web lalu mengompresinya agar
/// ringan disimpan di SharedPreferences / localStorage (maks lebar 1080px).
Future<String?> pickImageAsBase64() async {
  final completer = Completer<String?>();
  final input = web.document.createElement('input') as web.HTMLInputElement
    ..type = 'file'
    ..accept = 'image/*';

  input.addEventListener(
    'cancel',
    ((web.Event _) {
      if (!completer.isCompleted) completer.complete(null);
    }).toJS,
  );

  input.onchange = ((web.Event _) {
    final files = input.files;
    if (files == null || files.length == 0) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    final file = files.item(0);
    if (file == null) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }

    final dataUrlReader = web.FileReader();
    dataUrlReader.onload = ((web.Event _) {
      final dataUrl = (dataUrlReader.result as JSString?)?.toDart;
      if (dataUrl == null || !dataUrl.contains(',')) {
        if (!completer.isCompleted) completer.complete(null);
        return;
      }

      final img = web.HTMLImageElement();
      img.onload = ((web.Event _) {
        try {
          const maxDim = 1080;
          var targetW = img.naturalWidth;
          var targetH = img.naturalHeight;
          if (targetW <= 0 || targetH <= 0) {
            if (!completer.isCompleted) {
              completer.complete(dataUrl.split(',').last);
            }
            return;
          }
          if (targetW > maxDim || targetH > maxDim) {
            if (targetW >= targetH) {
              targetH = (targetH * maxDim / targetW).round();
              targetW = maxDim;
            } else {
              targetW = (targetW * maxDim / targetH).round();
              targetH = maxDim;
            }
          }
          final canvas = web.document.createElement('canvas') as web.HTMLCanvasElement
            ..width = targetW
            ..height = targetH;
          final ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D?;
          if (ctx == null) {
            if (!completer.isCompleted) {
              completer.complete(dataUrl.split(',').last);
            }
            return;
          }
          ctx.drawImage(img, 0, 0, targetW.toDouble(), targetH.toDouble());
          final compressed = canvas.toDataURL('image/jpeg', 0.82.toJS);
          if (!completer.isCompleted) {
            completer.complete(compressed.split(',').last);
          }
        } catch (_) {
          if (!completer.isCompleted) {
            completer.complete(dataUrl.split(',').last);
          }
        }
      }).toJS;
      img.onerror = ((web.Event _) {
        final rawReader = web.FileReader();
        rawReader.onload = ((web.Event _) {
          final result = rawReader.result;
          if (result != null) {
            final bytes = Uint8List.view((result as JSArrayBuffer).toDart);
            if (!completer.isCompleted) completer.complete(base64Encode(bytes));
          } else if (!completer.isCompleted) {
            completer.complete(null);
          }
        }).toJS;
        rawReader.readAsArrayBuffer(file);
      }).toJS;
      img.src = dataUrl;
    }).toJS;

    dataUrlReader.onerror = ((web.Event _) {
      if (!completer.isCompleted) completer.complete(null);
    }).toJS;
    dataUrlReader.readAsDataURL(file);
  }).toJS;

  input.click();
  return completer.future;
}
