import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note_model.dart';
import '../models/notebook_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  factory DatabaseService() => instance;
  DatabaseService._internal();
  
  static Database? _database;
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'notepad.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes(
        id TEXT PRIMARY KEY,
        title TEXT,
        content TEXT,
        notebookId TEXT,
        tags TEXT,
        color TEXT,
        createdAt TEXT,
        updatedAt TEXT,
        isPinned INTEGER DEFAULT 0,
        isArchived INTEGER DEFAULT 0,
        isFavorite INTEGER DEFAULT 0,
        attachments TEXT
      )
    ''');
    
    await db.execute('''
      CREATE TABLE notebooks(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        color TEXT,
        icon TEXT,
        createdAt TEXT,
        noteCount INTEGER DEFAULT 0,
        isDefault INTEGER DEFAULT 0
      )
    ''');
    
    await db.execute('''
      CREATE TABLE tags(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        color TEXT,
        noteCount INTEGER DEFAULT 0
      )
    ''');
    
    // Create indexes
    await db.execute('CREATE INDEX idx_notes_notebook ON notes(notebookId)');
    await db.execute('CREATE INDEX idx_notes_updated ON notes(updatedAt)');
    await db.execute('CREATE INDEX idx_notes_pinned ON notes(isPinned)');
  }
  
  // Note operations
  Future<List<Note>> getAllNotes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notes',
      orderBy: 'updatedAt DESC',
    );
    return maps.map((map) => Note.fromJson(map)).toList();
  }
  
  Future<Note?> getNote(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Note.fromJson(maps.first);
    }
    return null;
  }
  
  Future<void> insertNote(Note note) async {
    final db = await database;
    await db.insert('notes', note.toJson());
  }
  
  Future<void> updateNote(Note note) async {
    final db = await database;
    await db.update(
      'notes',
      note.toJson(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }
  
  Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
  
  // Update this method in database_service.dart
Future<List<Note>> searchNotes({String query = '', String filter = ''}) async {
  final db = await database;
  
  String whereClause = '';
  List<dynamic> whereArgs = [];

  // 1. Handle text query
  if (query.isNotEmpty) {
    whereClause = '(title LIKE ? OR content LIKE ?)';
    whereArgs.addAll(['%$query%', '%$query%']);
  }

  // 2. Handle quick filters
  if (filter.isNotEmpty) {
    String filterCond = '';
    
    switch (filter) {
      case 'pinned':
        filterCond = 'isPinned = ?';
        whereArgs.add(1);
        break;
      case 'favorites':
        filterCond = 'isFavorite = ?';
        whereArgs.add(1);
        break;
      case 'last 7 days':
        filterCond = 'updatedAt >= ?';
        // FIX: Calculate date in Dart to ensure the format perfectly matches your database strings!
        final weekAgo = DateTime.now().subtract(const Duration(days: 7)).toIso8601String();
        whereArgs.add(weekAgo);
        break;
      case 'last 30 days':
        filterCond = 'updatedAt >= ?';
        final monthAgo = DateTime.now().subtract(const Duration(days: 30)).toIso8601String();
        whereArgs.add(monthAgo);
        break;
      case 'with attachments':
        filterCond = 'attachments IS NOT NULL AND attachments != ? AND attachments != ?';
        whereArgs.addAll(['', '[]']);
        break;
    }

    if (filterCond.isNotEmpty) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += filterCond;
    }
  }

  final List<Map<String, dynamic>> maps = await db.query(
    'notes',
    where: whereClause.isEmpty ? null : whereClause,
    whereArgs: whereArgs.isEmpty ? null : whereArgs,
    orderBy: 'updatedAt DESC',
  );
  
  return maps.map((map) => Note.fromJson(map)).toList();
}
  
  Future<List<Note>> getNotesByNotebook(String notebookId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notes',
      where: 'notebookId = ?',
      whereArgs: [notebookId],
      orderBy: 'updatedAt DESC',
    );
    return maps.map((map) => Note.fromJson(map)).toList();
  }
  
  // Notebook operations
  Future<List<Notebook>> getAllNotebooks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('notebooks');
    return maps.map((map) => Notebook.fromJson(map)).toList();
  }
  
  Future<void> insertNotebook(Notebook notebook) async {
    final db = await database;
    await db.insert('notebooks', notebook.toJson());
  }
  
  Future<void> updateNotebook(Notebook notebook) async {
    final db = await database;
    await db.update(
      'notebooks',
      notebook.toJson(),
      where: 'id = ?',
      whereArgs: [notebook.id],
    );
  }
  
  Future<void> deleteNotebook(String id) async {
    final db = await database;
    await db.delete('notebooks', where: 'id = ?', whereArgs: [id]);
  }
}