import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../config/constants.dart';

class SettingsProvider extends ChangeNotifier {
  late Box _settingsBox;

  // Default values
  bool _autoSave = true;
  bool _confirmDelete = true;
  String _defaultPriority = AppConstants.priorities[1]; // 'Medium'
  String _defaultSortBy = AppConstants.sortOptions[0];  // 'Due Date'

  bool _isInitialized = false;

  // Getters
  bool get autoSave => _autoSave;
  bool get confirmDelete => _confirmDelete;
  String get defaultPriority => _defaultPriority;
  String get defaultSortBy => _defaultSortBy;
  bool get isInitialized => _isInitialized;

  SettingsProvider() {
    _initSettings();
  }

  Future<void> _initSettings() async {
    // Open the box defined in your AppConstants
    _settingsBox = await Hive.openBox(AppConstants.settingsBox);
    
    // Load saved values or fallback to defaults
    _autoSave = _settingsBox.get(AppConstants.autoSaveKey, defaultValue: true);
    _confirmDelete = _settingsBox.get('confirm_delete', defaultValue: true);
    _defaultPriority = _settingsBox.get('default_priority', defaultValue: AppConstants.priorities[1]);
    _defaultSortBy = _settingsBox.get('default_sort_by', defaultValue: AppConstants.sortOptions[0]);
    
    _isInitialized = true;
    notifyListeners();
  }

  // Setters (Updates state AND saves to database)
  void toggleAutoSave(bool value) {
    _autoSave = value;
    _settingsBox.put(AppConstants.autoSaveKey, value);
    notifyListeners();
  }

  void toggleConfirmDelete(bool value) {
    _confirmDelete = value;
    _settingsBox.put('confirm_delete', value);
    notifyListeners();
  }

  void setDefaultPriority(String value) {
    _defaultPriority = value;
    _settingsBox.put('default_priority', value);
    notifyListeners();
  }

  void setDefaultSortBy(String value) {
    _defaultSortBy = value;
    _settingsBox.put('default_sort_by', value);
    notifyListeners();
  }
}