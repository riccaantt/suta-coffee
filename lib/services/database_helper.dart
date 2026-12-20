
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/order_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('suta_coffee.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        pickup TEXT NOT NULL,
        items TEXT NOT NULL,
        total INTEGER NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  // CREATE
  Future<int> insertOrder(OrderModel order) async {
    final db = await instance.database;

    return await db.insert('orders', order.toMap());
  }

  // READ
  Future<List<OrderModel>> getOrders() async {
    final db = await instance.database;

    final result = await db.query(
      'orders',
      orderBy: 'id DESC',
    );

    return result.map((map) => OrderModel.fromMap(map)).toList();
  }

  // UPDATE
  Future<int> updateOrder(OrderModel order) async {
    final db = await instance.database;
    final data = order.toMap()..remove('id');

    return await db.update(
      'orders',
      data,
      where: 'id = ?',
      whereArgs: [order.id],
    );
  }

  // DELETE
  Future<int> deleteOrder(int id) async {
    final db = await instance.database;

    return await db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
