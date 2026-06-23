import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _useMaterial3 = true;
  double _fontScale = 1.0;
  
  ThemeMode get themeMode => _themeMode;
  bool get useMaterial3 => _useMaterial3;
  double get fontScale => _fontScale;
  
  ThemeProvider() {
    _loadPreferences();
  }
  
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt('theme_mode') ?? 0;
    _themeMode = ThemeMode.values[themeIndex];
    _useMaterial3 = prefs.getBool('use_material3') ?? true;
    _fontScale = prefs.getDouble('font_scale') ?? 1.0;
    notifyListeners();
  }
  
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', mode.index);
    notifyListeners();
  }
  
  Future<void> toggleTheme() async {
    if (_themeMode == ThemeMode.light) {
      await setThemeMode(ThemeMode.dark);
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
}