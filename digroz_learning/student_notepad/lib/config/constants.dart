class AppConstants {
  // App Info
  static const String appName = 'StudentNotepad Pro';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Premium note-taking app for students';
  
  // Storage Keys
  static const String themeKey = 'app_theme';
  static const String sortOrderKey = 'sort_order';
  static const String viewModeKey = 'view_mode';
  static const String firstLaunchKey = 'first_launch';
  static const String autoSaveKey = 'auto_save';
  
  // Database
  static const String databaseName = 'notepad.db';
  static const int databaseVersion = 1;
  
  // Limits
  static const int maxNoteTitleLength = 100;
  static const int maxNotebooks = 20;
  static const int maxTagsPerNote = 10;
  static const int autoSaveInterval = 30; // seconds
  
  // UI
  static const double defaultPadding = 16.0;
  static const double cardRadius = 20.0;
  static const double buttonRadius = 16.0;
  
  // Animation
  static const Duration quickAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 400);
  static const Duration slowAnimation = Duration(milliseconds: 600);
  
  // File Export
  static const List<String> exportFormats = ['PDF', 'HTML', 'TXT', 'Markdown'];
}