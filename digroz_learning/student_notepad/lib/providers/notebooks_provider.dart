import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/notebook_model.dart';
import '../services/database_service.dart';

class NotebooksProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService.instance;
  final Uuid _uuid = const Uuid();
  
  List<Notebook> _notebooks = [];
  bool _isLoading = false;
  
  List<Notebook> get notebooks => _notebooks;
  bool get isLoading => _isLoading;
  
  NotebooksProvider() {
    loadNotebooks();
  }
  
  Future<void> loadNotebooks() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _notebooks = await _databaseService.getAllNotebooks();
      
      // Create default notebook if none exists
      if (_notebooks.isEmpty) {
        await createDefaultNotebooks();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> createDefaultNotebooks() async {
    final defaults = [
      Notebook(
        id: _uuid.v4(),
        name: 'General',
        description: 'General notes and ideas',
        color: Colors.blue,
        icon: Icons.book_rounded,
        isDefault: true,
      ),
      Notebook(
        id: _uuid.v4(),
        name: 'Study',
        description: 'Study materials and lecture notes',
        color: Colors.green,
        icon: Icons.school_rounded,
      ),
      Notebook(
        id: _uuid.v4(),
        name: 'Projects',
        description: 'Project ideas and planning',
        color: Colors.orange,
        icon: Icons.work_rounded,
      ),
      Notebook(
        id: _uuid.v4(),
        name: 'Personal',
        description: 'Personal journal and thoughts',
        color: Colors.purple,
        icon: Icons.person_rounded,
      ),
    ];
    
    for (var notebook in defaults) {
      await _databaseService.insertNotebook(notebook);
      _notebooks.add(notebook);
    }
  }
  
  Future<Notebook> createNotebook({
    required String name,
    String description = '',
    Color color = Colors.blue,
    IconData icon = Icons.book_rounded,
  }) async {
    final notebook = Notebook(
      id: _uuid.v4(),
      name: name,
      description: description,
      color: color,
      icon: icon,
    );
    
    await _databaseService.insertNotebook(notebook);
    _notebooks.add(notebook);
    notifyListeners();
    
    return notebook;
  }
  
  Future<void> updateNotebook(Notebook notebook) async {
    await _databaseService.updateNotebook(notebook);
    final index = _notebooks.indexWhere((n) => n.id == notebook.id);
    if (index != -1) {
      _notebooks[index] = notebook;
      notifyListeners();
    }
  }
  
  Future<void> deleteNotebook(String id) async {
    await _databaseService.deleteNotebook(id);
    _notebooks.removeWhere((n) => n.id == id);
    notifyListeners();
  }
  
  Future<void> updateNoteCount(String notebookId) async {
    final notes = await _databaseService.getNotesByNotebook(notebookId);
    final notebook = _notebooks.firstWhere((n) => n.id == notebookId);
    notebook.noteCount = notes.length;
    await _databaseService.updateNotebook(notebook);
    notifyListeners();
  }
}