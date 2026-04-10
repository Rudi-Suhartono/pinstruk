import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:pinstruk/models/database_model.dart';
import 'package:pinstruk/data/database_helper.dart';

class DatabaseService {
  final _dbHelper = DatabaseHelper.instance;
  
  Future<void> restoreDatabase(File backupFile) async {
    await _dbHelper.closeDatabase();

    String databasesPath = await getDatabasesPath();
    String dbPath = join(databasesPath, 'receipt.db');

    await backupFile.copy(dbPath);

    await _dbHelper.database;
  }

  Future<int> saveFullOrder(Customers customer, List<Items> items) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      // Masukkan customer dan ambil ID-nya
      int orderId = await txn.insert('customers', customer.toMap());

      for (var item in items) {
        Map<String, dynamic> itemMap = item.toMap();
        itemMap['order_id'] = orderId;
        await txn.insert('items', itemMap);
      }

      return orderId;
    });
  }

  Future<Map<String, dynamic>?> getRecordById(int customerId) async {
    final db = await _dbHelper.database;

    List<Map<String, dynamic>> customerMaps = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [customerId],
      limit: 1,
    );

    if (customerMaps.isEmpty) return null;

    List<Map<String, dynamic>> itemMaps = await db.query(
      'items',
      where: 'order_id = ?',
      whereArgs: [customerId]
    );

    return {
      ...customerMaps.first,
      'items': itemMaps,
    };
  }

  Future<List<Map<String, dynamic>>> getCustomersByDate(String date) async {
    final db = await _dbHelper.database;
    return await db.query(
      'customers', 
      where: 'date = ?', 
      whereArgs: [date],
      orderBy: 'is_exported ASC'
    );
  }

  Future<void> deleteCustomerData(int customerId) async {
    final db = await _dbHelper.database;
    // Karena kita pakai ON DELETE CASCADE, cukup hapus customer-nya saja
    // Item yang terkait akan terhapus otomatis oleh database
    await db.delete(
      'customers',
      where: 'id = ?',
      whereArgs: [customerId],
    );
  }

  Future<List<Map<String, dynamic>>> getAllRecords() async {
    final db = await _dbHelper.database;
    return await db.query('customers');
  }

  Future<void> updateCustomerData(Customers customer, List<Items> items) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      await txn.update(
        'customers',
        customer.toMap(),
        where: 'id = ?',
        whereArgs: [customer.id],
      );

      // Refresh Items: Hapus yang lama, masukkan yang baru
      await txn.delete('items', where: 'order_id = ?', whereArgs: [customer.id]);

      for (var item in items) {
        final itemMap = item.toMap();
        itemMap['order_id'] = customer.id; 
        await txn.insert('items', itemMap);
      }
    });
  }

  Future<List<Items>> getItemsByDate(String date) async {
    final db = await _dbHelper.database;
    
    // Kita ambil semua kolom dari items (items.*) 
    // dan hanya kolom customer_name dari tabel customers
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        items.*, 
        customers.customer_name 
      FROM items
      INNER JOIN customers ON items.order_id = customers.id
      WHERE items.date = ?
      ORDER BY items.is_purchased ASC, items.item_name COLLATE NOCASE ASC
    ''', [date]);

    return maps.map((map) => Items.fromMap(map)).toList();
  }

  Future<void> isPurchaseTrue(Items item) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      await txn.update(
        'items',
        item.toMap(),
        where: 'id = ?',
        whereArgs: [item.id], // Sekarang item.id tidak null karena terbawa dari atas
      );
    });
  }

  Future<void> markAsExported(int customerId) async {
    final db = await _dbHelper.database;
    await db.update(
      'customers',
      {'is_exported': 1},
      where: 'id = ?',
      whereArgs: [customerId],
    );
  }

  Future<String> getCustomerName(int customerId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [customerId],
    );

    if (maps.isNotEmpty) {
      return maps.first['name']; // Sesuaikan dengan nama kolom di tabel customer kamu
    }
    return "Tanpa Nama";
  }

  Future<List<Map<String, dynamic>>> getSpecificData() async {
    final db = await _dbHelper.database;

    return await db.query(
      "customers",
      columns: ['id', 'customer_name', 'customer_address', 'date', 'total_price'],
    );
  }
}