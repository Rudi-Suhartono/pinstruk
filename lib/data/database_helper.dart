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

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_name TEXT NOT NULL,
        customer_address TEXT,
        date TEXT NOT NULL,
        total_price REAL NOT NULL
      )
  ''');

    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        item_name TEXT NOT NULL,
        quantity TEXT NOT NULL,
        price REAL NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
  ''');

  }

  Future<void> saveFullOrder(Customers customer, List<Items> items) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      int orderId = await txn.insert('customers', customer.toMap());

      for (var item in items) {
        Map<String, dynamic> itemMap = item.toMap();
        itemMap['order_id'] = orderId;

        await txn.insert('items', itemMap);
      }
    });
  }
}