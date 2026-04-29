import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/farmer_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    return _database ??= await _initDatabase();
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'krishiconnect.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE farmers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        phone TEXT,
        address TEXT,
        farmingType TEXT,
        district TEXT
      )
    ''');
  }

  Future<int> insertFarmer(Farmer farmer) async {
    final db = await database;
    return await db.insert('farmers', farmer.toMap());
  }

  static Future<List<Farmer>> getAllFarmers() async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('farmers');
    return List.generate(maps.length, (i) => Farmer.fromMap(maps[i]));
  }

  static Future<bool> isDuplicateFarmer(String name, String phone) async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> result = await db.query(
      'farmers',
      where: 'name = ? AND phone = ?',
      whereArgs: [name, phone],
    );
    return result.isNotEmpty;
  }

  static Future<void> deleteFarmer(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('farmers', where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> updateFarmer(Farmer farmer) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'farmers',
      farmer.toMap(),
      where: 'id = ?',
      whereArgs: [farmer.id],
    );
  }

  getFarmerCount() {}

  getFarmingTypeDistribution() {}

  getDistrictCount() {}

  clearLanguage() {}

  saveLanguage(String lang) {}
}
