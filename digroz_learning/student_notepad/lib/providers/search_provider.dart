import 'dart:async';
import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../services/database_service.dart';

class SearchProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService.instance;
  Timer? _debounce;
  
  String _searchQuery = '';
  String _activeFilter = ''; 
  List<Note> _searchResults = [];
  List<String> _recentSearches = [];
  List<String> _suggestions = [];
  bool _isSearching = false;
  
  // Getters
  String get searchQuery => _searchQuery;
  String get activeFilter => _activeFilter; // FIX: Added missing getter
  List<Note> get searchResults => _searchResults;
  List<String> get recentSearches => _recentSearches;
  List<String> get suggestions => _suggestions;
  bool get isSearching => _isSearching;
  
  // Handles text input
  void performSearch(String query) {
    _searchQuery = query;
    _executeSearch();
  }

  // Handles quick filter chips
  void toggleFilter(String filter) {
    if (_activeFilter == filter) {
      _activeFilter = ''; // Deselect if tapped again
    } else {
      _activeFilter = filter;
    }
    _executeSearch();
  }
  
  // Core search logic with Debounce
  Future<void> _executeSearch() async {
    // Cancel the previous timer if the user is still typing
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    
    // Wait 300ms after the user stops typing to hit the database
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      _isSearching = true;
      notifyListeners();
      
      try {
        if (_searchQuery.isEmpty && _activeFilter.isEmpty) {
          _searchResults = [];
        } else {
          // This calls the updated database method
          _searchResults = await _databaseService.searchNotes(
            query: _searchQuery, 
            filter: _activeFilter
          );
          
          if (_searchQuery.isNotEmpty) {
            _updateRecentSearches(_searchQuery);
            _generateSuggestions(_searchQuery);
          }
        }
      } finally {
        _isSearching = false;
        notifyListeners();
      }
    });
  }
  
  void _updateRecentSearches(String query) {
    if (query.isNotEmpty) {
      _recentSearches.remove(query);
      _recentSearches.insert(0, query);
      if (_recentSearches.length > 10) {
        _recentSearches = _recentSearches.sublist(0, 10);
      }
    }
  }
  
  void _generateSuggestions(String query) {
    _suggestions = [];
    if (query.isNotEmpty) {
      final commonTerms = [
        'meeting notes',
        'lecture notes',
        'homework',
        'exam preparation',
        'study guide',
        'project ideas',
        'research notes',
        'important',
      ];
      
      _suggestions = commonTerms
          .where((term) => term.toLowerCase().contains(query.toLowerCase()))
          .toList();
      
      for (var recent in _recentSearches) {
        if (recent.toLowerCase().contains(query.toLowerCase()) &&
            !_suggestions.contains(recent)) {
          _suggestions.add(recent);
        }
      }
    }
  }
  
  void clearSearch() {
    _searchQuery = '';
    _activeFilter = '';
    _searchResults = [];
    _suggestions = [];
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    notifyListeners();
  }
  
  void removeRecentSearch(String query) {
    _recentSearches.remove(query);
    notifyListeners();
  }
  
  void clearRecentSearches() {
    _recentSearches.clear();
    notifyListeners();
  }
}