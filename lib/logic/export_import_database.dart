import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pinstruk/data/database_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:csv/csv.dart';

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

// ... import lainnya sudah benar
Future<void> exportToCSV(BuildContext context) async {
  try {
    final dbService = DatabaseService();
    List<Map<String, dynamic>> data = await dbService.getSpecificData();

    if (data.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Tidak ada data untuk diekspor")),
        );
      }
      return;
    }

    // 1. Konversi data ke String CSV menggunakan API baru (v8.0.0)
    String csvData = convertToCsv(data);

    // 2. Tulis string tersebut ke file sementara (XFile butuh path file asli)
    final directory = await getApplicationDocumentsDirectory(); 
    final path = "${directory.path}/data_pinstruk.csv";
    final file = File(path);
    await file.writeAsString(csvData); // PENTING: Tulis datanya dulu!

    // 3. Siapkan XFile
    final xFile = XFile(path, name: 'data_pinstruk.csv', mimeType: 'text/csv');

    // 4. Gunakan API SharePlus terbaru (Tanpa Warning Deprecated)
    final params = ShareParams(
      text: 'Berikut adalah data ekspor PinStruk.',
      subject: 'Ekspor Data CSV',
      files: [xFile],
    );
    
    // Memanggil via Singleton instance
    await SharePlus.instance.share(params);

  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')),
      );
    }
  }
}

String convertToCsv(List<Map<String, dynamic>> data) {
  if (data.isEmpty) return "";

  List<List<dynamic>> rows = [];
  
  // 1. Tambahkan Header
  rows.add(data.first.keys.toList());

  // 2. Tambahkan Data
  for (var map in data) {
    rows.add(map.values.toList());
  }

  // 3. Cara Baru di Versi 8.0.0
  // Cukup panggil method encoder.convert() dari objek csv
  return csv.encoder.convert(rows);
}

Future<void> saveCSVToInternal(BuildContext context) async {
  try {
    final dbService = DatabaseService();
    List<Map<String, dynamic>> data = await dbService.getSpecificData();

    if (data.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Tidak ada data untuk diekspor")),
        );
      }
      return;
    }

    // 1. Konversi data ke String CSV menggunakan API baru (v8.0.0)
    String csvData = convertToCsv(data);
    String dirPath = '/storage/emulated/0/Documents';

    final String fileName = 'data_pinstruk_${DateTime.now().millisecondsSinceEpoch}.csv';
    final String filePath = join(dirPath, fileName);

    final File file = File(filePath);
    await file.writeAsString(csvData); // PENTING: Tulis datanya dulu!

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $filePath')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')),
      );
    }
  }
}