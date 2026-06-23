import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/constants.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _useMaterial3 = true;
  double _fontScale = 1.0;
  String _accentColor = 'red'; // Default alarm color
  bool _showSeconds = true;
  bool _use24HourFormat = false;
  
  ThemeMode get themeMode => _themeMode;
  bool get useMaterial3 => _useMaterial3;
  double get fontScale => _fontScale;
  String get accentColor => _accentColor;
  bool get showSeconds => _showSeconds;
  bool get use24HourFormat => _use24HourFormat;
  
  ThemeProvider() {
    _loadPreferences();
  }
  
  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeIndex = prefs.getInt(AppConstants.themeKey) ?? 1;
      _themeMode = ThemeMode.values[themeIndex.clamp(0, 2)];
      _useMaterial3 = prefs.getBool('use_material3') ?? true;
      _fontScale = (prefs.getDouble('font_scale') ?? 1.0).clamp(0.8, 1.5);
      _accentColor = prefs.getString('accent_color') ?? 'red';
      _showSeconds = prefs.getBool('show_seconds') ?? true;
      _use24HourFormat = prefs.getBool('use_24_hour') ?? false;
    } catch (e) {
      // Use defaults if loading fails
    }
    notifyListeners();
  }
  
  Future<void> _savePreference(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is int) {
      await prefs.setInt(key, value);
    } else if (value is double) {
      await prefs.setDouble(key, value);
    } else if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }
  
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _savePreference(AppConstants.themeKey, mode.index);
    notifyListeners();
  }
  
  Future<void> toggleTheme() async {
    if (_themeMode == ThemeMode.light) {
      await setThemeMode(ThemeMode.dark);
    } else if (_themeMode == ThemeMode.dark) {
      await setThemeMode(ThemeMode.system);
    } else {
      await setThemeMode(ThemeMode.light);
    }
  }
  
  Future<void> setUseMaterial3(bool value) async {
    _useMaterial3 = value;
    await _savePreference('use_material3', value);
    notifyListeners();
  }
  
  Future<void> setFontScale(double scale) async {
    _fontScale = scale.clamp(0.8, 1.5);
    await _savePreference('font_scale', _fontScale);
    notifyListeners();
  }
  
  Future<void> setAccentColor(String color) async {
    _accentColor = color;
    await _savePreference('accent_color', color);
    notifyListeners();
  }
  
  Future<void> setShowSeconds(bool value) async {
    _showSeconds = value;
    await _savePreference('show_seconds', value);
    notifyListeners();
  }
  
  Future<void> setUse24HourFormat(bool value) async {
    _use24HourFormat = value;
    await _savePreference('use_24_hour', value);
    notifyListeners();
  }
  
  Color getAccentColorValue() {
    switch (_accentColor) {
      case 'red':
        return AppConstants.alarmColor;
      case 'orange':
        return AppConstants.warningColor;
      case 'blue':
        return const Color(0xFF2196F3);
      case 'purple':
        return AppConstants.primaryColor;
      case 'green':
        return AppConstants.successColor;
      case 'pink':
        return const Color(0xFFE91E63);
      default:
        return AppConstants.alarmColor;
    }
  }
  
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  
  static const List<Map<String, dynamic>> accentColorOptions = [
    {'name': 'red', 'color': Color(0xFFFF416C), 'label': 'Alarm Red'},
    {'name': 'orange', 'color': Color(0xFFFFA726), 'label': 'Sunrise Orange'},
    {'name': 'blue', 'color': Color(0xFF2196F3), 'label': 'Ocean Blue'},
    {'name': 'purple', 'color': Color(0xFF6C63FF), 'label': 'Royal Purple'},
    {'name': 'green', 'color': Color(0xFF4CAF50), 'label': 'Nature Green'},
    {'name': 'pink', 'color': Color(0xFFE91E63), 'label': 'Hot Pink'},
  ];
}