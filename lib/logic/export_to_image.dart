import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

Future<void> exportToImage(
  BuildContext context,
  GlobalKey globalKey,
) async {
  try {
    final boundary =
        globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

    final image = await boundary.toImage(pixelRatio: 4.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return;

    final pngBytes = byteData.buffer.asUint8List();

    // Path yang diinginkan
    // final dirPath = '/storage/emulated/0/Pictures/pinstruk';
    final dirPath = '/home/rudy/Documents';
    final directory = Directory(dirPath);

    // Buat folder jika belum ada
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final filePath =
        '$dirPath/flutter_export_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File(filePath);
    await file.writeAsBytes(pngBytes);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Gambar disimpan di: $filePath')),
    );
  } catch (e) {
    print("Error saat export: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Gagal menyimpan gambar: $e')),
    );
  }
}