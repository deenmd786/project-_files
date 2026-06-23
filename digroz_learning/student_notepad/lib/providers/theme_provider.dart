import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _useMaterial3 = true;
  double _fontScale = 1.0;
  bool _useCompactView = false;
  // 1. CHANGED DEFAULT TO 'cyan'
  String _accentColor = 'cyan'; 
  
  ThemeMode get themeMode => _themeMode;
  bool get useMaterial3 => _useMaterial3;
  double get fontScale => _fontScale;
  bool get useCompactView => _useCompactView;
  String get accentColor => _accentColor;
  
  ThemeProvider() {
    _loadPreferences();
  }
  
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt('theme_mode') ?? 1; // Default to system
    _themeMode = ThemeMode.values[themeIndex];
    _useMaterial3 = prefs.getBool('use_material3') ?? true;
    _fontScale = prefs.getDouble('font_scale') ?? 1.0;
    _useCompactView = prefs.getBool('use_compact_view') ?? false;
    // 2. CHANGED FALLBACK TO 'cyan'
    _accentColor = prefs.getString('accent_color') ?? 'cyan'; 
    notifyListeners();
  }
  
  // ... [Keep your other setter methods exactly the same] ...
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', mode.index);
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
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('use_material3', value);
    notifyListeners();
  }
  
  Future<void> setFontScale(double scale) async {
    _fontScale = scale.clamp(0.8, 1.5);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('font_scale', _fontScale);
    notifyListeners();
  }
  
  Future<void> setCompactView(bool value) async {
    _useCompactView = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('use_compact_view', value);
    notifyListeners();
  }
  
  Future<void> setAccentColor(String color) async {
    _accentColor = color;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('accent_color', color);
    notifyListeners();
  }

  Color getAccentColorValue() {
    switch (_accentColor) {
      case 'cyan': // <-- Added new default color from your image
        return const Color(0xFF61C6C6);
      case 'purple':
        return const Color(0xFF6C63FF);
      case 'blue':
        return const Color(0xFF2196F3);
      case 'teal': 
        return const Color(0xFF009688);
      case 'green':
        return const Color(0xFF4CAF50);
      case 'orange':
        return const Color(0xFFFF9800);
      case 'red':
        return const Color(0xFFF44336);
      default:
        return const Color(0xFF61C6C6); // <-- Changed fallback to cyan
    }
  }
}