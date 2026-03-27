// lib/logic/capture_widget.dart

import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Fungsi inti untuk mengubah widget (melalui GlobalKey) menjadi bytes gambar PNG.
Future<Uint8List?> captureWidgetToPng(GlobalKey globalKey) async {
  try {
    // 1. Ambil RenderObject dari context
    final RenderRepaintBoundary? boundary = 
        globalKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    
    // Safety check: Pastikan widget sudah dirender dan RepaintBoundary ditemukan
    if (boundary == null) return null;

    // 2. Konversi ke Image (pixelRatio 3.0-4.0 sangat tajam)
    final ui.Image image = await boundary.toImage(pixelRatio: 4.0);
    
    // 3. Konversi Image ke ByteData (PNG format)
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    
    // 4. Kembalikan dalam bentuk Uint8List
    return byteData?.buffer.asUint8List();
  } catch (e) {
    debugPrint("Error saat capture widget ke PNG: $e");
    return null;
  }
}