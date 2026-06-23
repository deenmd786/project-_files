import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../config/constants.dart';

class ThemeProvider extends ChangeNotifier {
  // BUG FIX: Using a getter instead of a 'late' variable. 
  // This makes it completely immune to Hot Reload crashes!
  Box get _settingsBox => Hive.box(AppConstants.settingsBox);

  // Default Values
  ThemeMode _themeMode = ThemeMode.system;
  String _accentColor = 'Purple'; 
  double _fontScale = 1.0;

  // Getters
  ThemeMode get themeMode => _themeMode;
  String get accentColor => _accentColor;
  double get fontScale => _fontScale;

  ThemeProvider() {
    _loadSettings();
  }

  void _loadSettings() {
    // Safety check just in case the box isn't ready
    if (!Hive.isBoxOpen(AppConstants.settingsBox)) return;

    final isDark = _settingsBox.get('is_dark_mode');
    if (isDark != null) {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    }
    
    _accentColor = _settingsBox.get('accent_color', defaultValue: 'Purple');
    _fontScale = _settingsBox.get('font_scale', defaultValue: 1.0);
  }

  // Setters
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _settingsBox.put('is_dark_mode', mode == ThemeMode.dark);
    notifyListeners();
  }

  void setAccentColor(String colorName) {
    _accentColor = colorName;
    _settingsBox.put('accent_color', colorName);
    notifyListeners(); 
  }

  void setFontScale(double scale) {
    _fontScale = scale;
    _settingsBox.put('font_scale', scale);
    notifyListeners(); 
  }

  // Translates the saved String key into the actual Flutter Color object
  Color getAccentColorValue() {
    switch (_accentColor) {
      case 'Blue': return const Color(0xFF2196F3);
      case 'Green': return const Color(0xFF4CAF50);
      case 'Orange': return const Color(0xFFFF9800);
      case 'Red': return const Color(0xFFF44336);
      case 'Teal': return const Color(0xFF009688);
      case 'Pink': return const Color(0xFFE91E63);
      case 'Indigo': return const Color(0xFF3F51B5);
      case 'Purple':
      default:
        return AppConstants.primaryColor; // Fallback to default
    }
  }
}