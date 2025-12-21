import 'package:flutter/material.dart';
import 'package:path/path.dart';
import '../product.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseProvider extends ChangeNotifier {
  DatabaseProvider._();

  static final DatabaseProvider instance = DatabaseProvider._();
  static String tableName = 'products';
  static int selectedId = 0;
  static Database? _database;
  static const int version = 2;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await initDB();
    return _database!;
  }

  Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'products.db');
    return openDatabase(
      path,
      version: version,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE $tableName (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT not null,
          quantity number not null,
          price REAL not null
          )
          ''');
      },
      onUpgrade: (Database db, int oldversion, int newversion) {},
    );
  }

  Future<int> addProduct(Product p) async {
    final db = await database;
    return await db.insert(tableName, p.toMap());
  }

  Future<List<Product>> getAllProducts() async {
    final db = await database;
    var results = await db.query(tableName);
    notifyListeners();
    return results.map((e) => Product.fromMap(e)).toList();
  }

  Future<int> removeProduct(int id) async {
    final db = await database;
    notifyListeners();
    return await db.delete(tableName, where: 'id=?', whereArgs: [id]);
  }

  Future<int> removeAll() async {
    final db = await database;
    notifyListeners();
    return await db.delete(tableName);
  }

  Future<int> updateProduct(Product p) async {
    final db = await database;
    notifyListeners();
    return await db.update(
      tableName,
      p.toMap(),
      where: 'id=?',
      whereArgs: [p.id],
    );
  }

  Future<Product> getProduct() async {
    final db = await database;
    List<Map<String, dynamic>> results = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [selectedId],
    );
    // db.rawQuery('''
    //   select * from product where id = $selectedId
    //     ''');
    Product prd = Product.fromMap(results[0]);

    return prd;
  }
}
