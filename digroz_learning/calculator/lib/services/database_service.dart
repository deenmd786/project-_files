import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _database;
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'calculator.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE history(
        id TEXT PRIMARY KEY,
        expression TEXT NOT NULL,
        result TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        isFavorite INTEGER DEFAULT 0
      )
    ''');
    
    await db.execute('''
      CREATE TABLE settings(
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }
  
  Future<void> saveHistory(List<String> history) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('history');
      for (var i = 0; i < history.length; i++) {
        await txn.insert('history', {
          'id': DateTime.now().millisecondsSinceEpoch.toString() + i.toString(),
          'expression': history[i].split(' = ')[0],
          'result': history[i].split(' = ')[1],
          'timestamp': DateTime.now().toIso8601String(),
          'isFavorite': 0,
        });
      }
    });
  }
  
  Future<List<String>> getHistory() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'history',
      orderBy: 'timestamp DESC',
      limit: 50,
    );
    
    return List.generate(maps.length, (i) {
      return '${maps[i]['expression']} = ${maps[i]['result']}';
    });
  }
  
  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('history');
  }
  
  Future<void> saveSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<String?> getSetting(String key) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    
    if (maps.isNotEmpty) {
      return maps.first['value'] as String;
    }
    return null;
  }
}