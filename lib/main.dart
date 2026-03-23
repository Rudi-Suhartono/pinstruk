

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pinstruk/app.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inisialisasi khusus untuk Linux/Windows
  if (Platform.isLinux || Platform.isWindows) {
    sqfliteFfiInit(); // Inisialisasi engine ffi
    databaseFactory = databaseFactoryFfi; // Set factory database ke FFI
  }
  
  runApp(const MyApp());
}