import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pinstruk/logic/capture_widget.dart';
import 'package:share_plus/share_plus.dart';

Future<void> exportToImage(
  BuildContext context,
  GlobalKey globalKey,
) async {
  try {
    final Uint8List? pngBytes = await captureWidgetToPng(globalKey);

    if (pngBytes == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengambil gambar widget.')),
        );
      }
      return;
    }

    const String dirPath = '/storage/emulated/0/Pictures/pinstruk'; // Release HP
    // const String dirPath = '/home/rudy/Documents'; // Test Linux
    
    final Directory directory = Directory(dirPath);

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final String fileName = 'flutter_export_${DateTime.now().millisecondsSinceEpoch}.png';
    final String filePath = join(dirPath, fileName);
    
    final File file = File(filePath);
    await file.writeAsBytes(pngBytes);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gambar disimpan di: $filePath')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan gambar: $e')),
      );
    }
  }
}

Future<void> shareImage(
  BuildContext context,
  GlobalKey globalKey,
) async {
  try {
    // 1. Ambil bytes dari widget (Fungsi extract yang sudah kita buat)
    final Uint8List? pngBytes = await captureWidgetToPng(globalKey);

    if (pngBytes == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengambil gambar widget.')),
        );
      }
      return;
    }

    // 2. Simpan bytes ke folder Temporary (bukan folder permanen)
    // Folder temp akan otomatis dibersihkan oleh sistem HP nanti
    final directory = await getTemporaryDirectory();
    final String fileName = 'struk_${DateTime.now().millisecondsSinceEpoch}.png';
    final String filePath = join(directory.path, fileName);
    
    final File tempFile = File(filePath);
    await tempFile.writeAsBytes(pngBytes);

    // 3. Masukkan ke ShareParams
    if (await tempFile.exists()) {
      final xFile = XFile(tempFile.path, name: fileName);
      
      final params = ShareParams(
        text: 'Halo! Ini struk belanja PinStruk saya.',
        subject: 'Struk Belanja',
        files: [xFile],
      );

      // 4. Jalankan Share
      await SharePlus.instance.share(params);
      
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal menyiapkan file gambar")),
        );
      }
    }
  } catch (e) {
    debugPrint("Error saat share gambar: $e");
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    }
  }
}