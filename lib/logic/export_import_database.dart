import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pinstruk/data/database_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> exportDatabase(BuildContext context) async {
  try {
    String databasePath = await getDatabasesPath();
    String dbPath = join(databasePath, 'receipt.db');
    File dbFile = File(dbPath);

    if (await dbFile.exists()) {
      final xFile = XFile(dbPath, name: 'backup_pinstruk.db');
      
      final params = ShareParams(
        text: 'Berikut adalah cadangan database PinStruk.',
        subject: 'Backup Database PinStruk',
        files: [xFile],
      );

      // Panggil fungsi share dengan objek params tersebut
      await SharePlus.instance.share(params);
      
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("File database tidak ditemukan")),
        );
      }
    }
  } catch (e) {
    debugPrint("Error saat export: $e");
  }
}

Future<void> importDatabase(File backupFile) async {
  final DatabaseService dbService = DatabaseService();
  await dbService.restoreDatabase(backupFile);
}


Future<void> saveToInternal(BuildContext context) async {
  try {
    // 1. Ambil path database asli
    String databasePath = await getDatabasesPath();
    File dbFile = File(join(databasePath, 'receipt.db'));

    if (await dbFile.exists()) {
      // 2. Tentukan folder tujuan (Download)
      // Kita pakai path statis Android yang umum agar pasti ketemu
      String dirPath = '/storage/emulated/0/Download';
      Directory dir = Directory(dirPath);

      // Cek apakah folder Download bisa diakses (untuk jaga-jaga)
      if (!await dir.exists()) {
        // Jika gagal (misal di Linux), gunakan path dokumen
        dirPath = (await getApplicationDocumentsDirectory()).path;
      }

      // 3. Susun nama file baru
      String fileName = 'backup_pinstruk_${DateTime.now().millisecondsSinceEpoch}.db';
      String fullPath = join(dirPath, fileName);

      // 4. Proses Copy (Salin)
      await dbFile.copy(fullPath);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Berhasil! File ada di: $fullPath')),
        );
      }
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')),
      );
    }
  }
}