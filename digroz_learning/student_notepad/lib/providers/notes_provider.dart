import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/note_model.dart';
import '../services/database_service.dart';

class NotesProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService.instance;
  final Uuid _uuid = const Uuid();
  
  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  String _searchQuery = '';
  String _selectedNotebook = '';
  String _sortOrder = 'updated';
  bool _isLoading = false;
  
  // Gets either all notes or the filtered list based on search/notebook selection
  List<Note> get notes => _searchQuery.isEmpty && _selectedNotebook.isEmpty
      ? _notes
      : _filteredNotes;
      
  List<Note> get allNotes => _notes;
  bool get isLoading => _isLoading;
  
  // NEW: Exposes the selected notebook ID to the UI so the Home Screen knows what to display
  String? get selectedNotebookId => _selectedNotebook.isEmpty ? null : _selectedNotebook;
  
  NotesProvider() {
    loadNotes();
  }
  
  Future<void> loadNotes() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _notes = await _databaseService.getAllNotes();
      _applyFilters();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // FIXED: These now use 'notes' instead of '_notes' to respect active filters
  List<Note> get pinnedNotes =>
      notes.where((note) => note.isPinned && !note.isArchived).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  
  List<Note> get unpinnedNotes =>
      notes.where((note) => !note.isPinned && !note.isArchived).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  
  List<Note> get archivedNotes =>
      notes.where((note) => note.isArchived).toList();
  
  List<Note> get favoriteNotes =>
      notes.where((note) => note.isFavorite).toList();
  
  // FIXED: Note counts also use 'notes' so the counter on the Home Screen is accurate
  int get noteCount => notes.where((n) => !n.isArchived).length;
  int get archiveCount => notes.where((n) => n.isArchived).length;

  Future<Note> createNote() async {
    final note = Note(
      id: _uuid.v4(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      notebookId: _selectedNotebook.isNotEmpty ? _selectedNotebook : '', // Optionally auto-assign active notebook
    );
    
    await _databaseService.insertNote(note);
    _notes.insert(0, note);
    _applyFilters();
    notifyListeners();
    
    return note;
  }
  
  Future<void> updateNote(Note note) async {
    note.updatedAt = DateTime.now();
    await _databaseService.updateNote(note);
    
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _notes[index] = note;
      _applyFilters();
      notifyListeners();
    }
  }
  
  Future<void> deleteNote(String id) async {
    await _databaseService.deleteNote(id);
    _notes.removeWhere((note) => note.id == id);
    _applyFilters();
    notifyListeners();
  }
  
  Future<void> togglePin(String id) async {
    final note = _notes.firstWhere((n) => n.id == id);
    note.isPinned = !note.isPinned;
    note.updatedAt = DateTime.now();
    await _databaseService.updateNote(note);
    _applyFilters();
    notifyListeners();
  }
  
  Future<void> toggleFavorite(String id) async {
    final note = _notes.firstWhere((n) => n.id == id);
    note.isFavorite = !note.isFavorite;
    note.updatedAt = DateTime.now();
    await _databaseService.updateNote(note);
    _applyFilters();
    notifyListeners();
  }
  
  Future<void> toggleArchive(String id) async {
    final note = _notes.firstWhere((n) => n.id == id);
    note.isArchived = !note.isArchived;
    note.updatedAt = DateTime.now();
    await _databaseService.updateNote(note);
    _applyFilters();
    notifyListeners();
  }
  
  Future<void> duplicateNote(String id) async {
    final original = _notes.firstWhere((n) => n.id == id);
    final duplicate = Note(
      id: _uuid.v4(),
      title: '${original.title} (Copy)',
      content: original.content,
      notebookId: original.notebookId,
      tags: List.from(original.tags),
      color: original.color,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    await _databaseService.insertNote(duplicate);
    _notes.insert(0, duplicate);
    _applyFilters();
    notifyListeners();
  }
  
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }
  
  // This is the method your Home Screen UI uses to swap notebooks!
  void setSelectedNotebook(String? notebookId) {
    _selectedNotebook = notebookId ?? '';
    _applyFilters();
    notifyListeners();
  }
  
  void setSortOrder(String order) {
    _sortOrder = order;
    _applyFilters();
    notifyListeners();
  }
  
  void _applyFilters() {
    _filteredNotes = List.from(_notes);
    
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      _filteredNotes = _filteredNotes.where((note) {
        return note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            note.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            note.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()));
      }).toList();
    }
    
    // Apply notebook filter
    if (_selectedNotebook.isNotEmpty) {
      _filteredNotes = _filteredNotes
          .where((note) => note.notebookId == _selectedNotebook)
          .toList();
    }
    
    // Apply sort
    switch (_sortOrder) {
      case 'title':
        _filteredNotes.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'created':
        _filteredNotes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'updated':
      default:
        _filteredNotes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
  }
}