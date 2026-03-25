import 'package:pinstruk/models/database_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
      _database = await _initDB('struct.db');
      return _database!;
  }

  Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path, 
      version: 2, 
      onCreate: _createDB, 
      onConfigure: _onConfigure
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_name TEXT NOT NULL,
        customer_address TEXT,
        date TEXT NOT NULL,
        total_price INTEGER NOT NULL
      )
  ''');

    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        item_name TEXT NOT NULL,
        quantity TEXT NOT NULL,
        price INTEGER NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES customers (id) ON DELETE CASCADE
      )
  ''');
  }

  Future<void> saveFullOrder(Customers customer, List<Items> items) async {
    final db = await instance.database;
    final customerTable = 'customers';
    final itemTable = 'items';

    await db.transaction((txn) async {
      int orderId = await txn.insert(customerTable, customer.toMap());

      for (var item in items) {
        Map<String, dynamic> itemMap = item.toMap();
        itemMap['order_id'] = orderId;

        await txn.insert(itemTable, itemMap);
      }
    });
  }

  Future<Map<String, dynamic>?> getRecordById(
    int customerId,
  ) async {
    final db = await instance.database;
    final customerTable = 'customers';
    final itemTable = 'items';

    List<Map<String, dynamic>> customerMaps = await db.query(
      customerTable,
      where: 'id = ?',
      whereArgs: [customerId],
      limit: 1,
    );

    if (customerMaps.isEmpty) return null;

    List<Map<String, dynamic>> itemMaps = await db.query(
      itemTable,
      where: 'order_id = ?',
      whereArgs: [customerId]
    );

    Map<String, dynamic> fullData = {
      'id': customerMaps.first['id'],
      'customer_name': customerMaps.first['customer_name'],
      'customer_address': customerMaps.first['customer_address'],
      'total_price': customerMaps.first['total_price'],
      'items': itemMaps, 
    };

    return fullData;
  }

  Future<List<Map<String, dynamic>>> getCustomersByDate(String nowTime) async {
    final db = await instance.database;
    final customerTable = 'customers';

    final results = await db.query(
      customerTable,
      where: 'date = ?',
      whereArgs: [nowTime],
    );

    return results;
  }

  Future<void> deleteCustomerData(int customerId) async {
    final db = await instance.database;
    const customerTable = 'customers';
    const itemTable = 'items';

    await db.transaction((txn) async {
      await txn.delete(
        itemTable,
        where: 'order_id = ?',
        whereArgs: [customerId],
      );

      await txn.delete(
        customerTable,
        where: 'id = ?',
        whereArgs: [customerId],
      );
    });
  }

  Future<List<Map<String, dynamic>>> getAllRecords() async {
    final db = await instance.database;
    return await db.query('customers');
  }

  Future<void> updateCustomerData(Customers customer, List<Items> items) async {
    final db = await instance.database;
    final customerTable = 'customers';
    final itemTable = 'items';

    // Menggunakan transaction agar jika salah satu gagal, semua dibatalkan (aman)
    await db.transaction((txn) async {
      // 1. Update data Customer
      await txn.update(
        customerTable,
        customer.toMap(),
        where: 'id = ?',
        whereArgs: [customer.id], // Pastikan model Customer punya field id
      );

      // 2. Hapus semua items lama berdasarkan order_id (customer.id)
      await txn.delete(
        itemTable,
        where: 'order_id = ?',
        whereArgs: [customer.id],
      );

      // 3. Masukkan daftar items yang baru
      for (var item in items) {
        // Pastikan order_id item diatur ke id customer yang sedang diupdate
        final itemMap = item.toMap();
        itemMap['order_id'] = customer.id; 

        await txn.insert(itemTable, itemMap);
      }
    });
  }
}
