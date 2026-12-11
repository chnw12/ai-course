import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('optimal_route.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    final db = await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );

    return db;
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE daily_addresses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        day_of_week TEXT NOT NULL,
        address_name TEXT,
        full_address TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // 주소 추가
  Future<int> insertAddress(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('daily_addresses', row);
  }

  // 모든 주소 가져오기
  Future<List<Map<String, dynamic>>> queryAllAddresses() async {
    final db = await instance.database;
    return await db.query('daily_addresses');
  }

  // 요일별로 주소 가져오기
  Future<List<Map<String, dynamic>>> getAddressesByDay(String day) async {
    final db = await instance.database;
    return await db.query(
      'daily_addresses',
      where: 'day_of_week = ?',
      whereArgs: [day],
    );
  }

  // 주소 삭제
  Future<int> deleteAddress(int id) async {
    final db = await instance.database;
    return await db.delete(
      'daily_addresses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
