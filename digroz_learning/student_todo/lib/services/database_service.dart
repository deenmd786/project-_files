import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task_model.dart';
import '../models/category_model.dart';
import '../models/project_model.dart';
import '../config/constants.dart';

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
    String path = join(await getDatabasesPath(), AppConstants.databaseName);
    return await openDatabase(
      path,
      // Fix: Incremented database framework versioning safely to trigger upgrades
      version: AppConstants.databaseVersion + 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks(
        id TEXT PRIMARY KEY,
        title TEXT,
        description TEXT,
        isCompleted INTEGER DEFAULT 0,
        priority TEXT DEFAULT 'Medium',
        dueDate TEXT,
        reminderDate TEXT,
        categoryId TEXT,
        projectId TEXT,
        subtasks TEXT,
        tags TEXT,
        isPinned INTEGER DEFAULT 0,
        isRepeating INTEGER DEFAULT 0,
        repeatType TEXT DEFAULT 'Never',
        createdAt TEXT,
        updatedAt TEXT,
        completedAt TEXT,
        orderIndex INTEGER DEFAULT 0
      )
    ''');
    
    await db.execute('''
      CREATE TABLE categories(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        color TEXT,
        icon TEXT,
        taskCount INTEGER DEFAULT 0,
        createdAt TEXT
      )
    ''');
    
    await db.execute('''
      CREATE TABLE projects(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        color TEXT,
        icon TEXT,
        deadline TEXT,
        taskCount INTEGER DEFAULT 0,
        completedTaskCount INTEGER DEFAULT 0,
        isArchived INTEGER DEFAULT 0,
        createdAt TEXT,
        updatedAt TEXT
      )
    ''');
    
    // Create indexes
    await db.execute('CREATE INDEX idx_tasks_dueDate ON tasks(dueDate)');
    await db.execute('CREATE INDEX idx_tasks_priority ON tasks(priority)');
    await db.execute('CREATE INDEX idx_tasks_completed ON tasks(isCompleted)');
    await db.execute('CREATE INDEX idx_tasks_category ON tasks(categoryId)');
    await db.execute('CREATE INDEX idx_tasks_project ON tasks(projectId)');
  }

  // Fix: Added dynamic schema migration handling to prevent runtime column crash loops
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN orderIndex INTEGER DEFAULT 0');
      } catch (_) {
        // Safe check if column was partially written previously
      }
    }
  }
  
  // Task operations
  Future<List<Task>> getAllTasks() async {
    final db = await database;
    // Fix: Reconstructed query sorting logic to cleanly read from schema column keys
    final List<Map<String, dynamic>> maps = await db.query('tasks', orderBy: 'orderIndex ASC');
    return maps.map((map) {
      final mutableMap = Map<String, dynamic>.from(map);
      if (mutableMap.containsKey('orderIndex')) {
        mutableMap['order'] = mutableMap['orderIndex'];
      }
      return Task.fromJson(mutableMap);
    }).toList();
  }
  
  Future<Task?> getTask(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      final mutableMap = Map<String, dynamic>.from(maps.first);
      if (mutableMap.containsKey('orderIndex')) {
        mutableMap['order'] = mutableMap['orderIndex'];
      }
      return Task.fromJson(mutableMap);
    }
    return null;
  }
  
  Future<void> insertTask(Task task) async {
    final db = await database;
    final taskJson = task.toJson();
    
    // Fix: Dynamically re-map the model JSON string key "order" over to database field target "orderIndex"
    if (taskJson.containsKey('order')) {
      taskJson['orderIndex'] = taskJson.remove('order');
    }
    
    await db.insert('tasks', taskJson, conflictAlgorithm: ConflictAlgorithm.replace);
  }
  
  Future<void> updateTask(Task task) async {
    final db = await database;
    final taskJson = task.toJson();
    
    // Fix: Dynamically re-map the model JSON string key "order" over to database field target "orderIndex"
    if (taskJson.containsKey('order')) {
      taskJson['orderIndex'] = taskJson.remove('order');
    }

    await db.update(
      'tasks',
      taskJson,
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }
  
  Future<void> deleteTask(String id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
  
  Future<List<Task>> getTasksByCategory(String categoryId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'categoryId = ?',
      whereArgs: [categoryId],
      orderBy: 'orderIndex ASC'
    );
    return maps.map((map) {
      final mutableMap = Map<String, dynamic>.from(map);
      if (mutableMap.containsKey('orderIndex')) {
        mutableMap['order'] = mutableMap['orderIndex'];
      }
      return Task.fromJson(mutableMap);
    }).toList();
  }
  
  Future<List<Task>> getTasksByProject(String projectId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'projectId = ?',
      whereArgs: [projectId],
      orderBy: 'orderIndex ASC'
    );
    return maps.map((map) {
      final mutableMap = Map<String, dynamic>.from(map);
      if (mutableMap.containsKey('orderIndex')) {
        mutableMap['order'] = mutableMap['orderIndex'];
      }
      return Task.fromJson(mutableMap);
    }).toList();
  }
  
  Future<List<Task>> searchTasks(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'title LIKE ? OR description LIKE ? OR tags LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );
    return maps.map((map) {
      final mutableMap = Map<String, dynamic>.from(map);
      if (mutableMap.containsKey('orderIndex')) {
        mutableMap['order'] = mutableMap['orderIndex'];
      }
      return Task.fromJson(mutableMap);
    }).toList();
  }
  
  // Category operations
  Future<List<Category>> getAllCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('categories');
    return maps.map((map) => Category.fromJson(map)).toList();
  }
  
  Future<void> insertCategory(Category category) async {
    final db = await database;
    await db.insert('categories', category.toJson());
  }
  
  Future<void> updateCategory(Category category) async {
    final db = await database;
    await db.update(
      'categories',
      category.toJson(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }
  
  Future<void> deleteCategory(String id) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
  
  // Project operations
  Future<List<Project>> getAllProjects() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('projects');
    return maps.map((map) => Project.fromJson(map)).toList();
  }
  
  Future<void> insertProject(Project project) async {
    final db = await database;
    await db.insert('projects', project.toJson());
  }
  
  Future<void> updateProject(Project project) async {
    final db = await database;
    await db.update(
      'projects',
      project.toJson(),
      where: 'id = ?',
      whereArgs: [project.id],
    );
  }
  
  Future<void> deleteProject(String id) async {
    final db = await database;
    await db.delete('projects', where: 'id = ?', whereArgs: [id]);
  }
}
