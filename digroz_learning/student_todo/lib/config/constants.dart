import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'StudentTodo Pro';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Premium To-Do List for Students';
  
  // Storage Keys
  static const String settingsBox = 'settings';
  static const String cacheBox = 'cache';
  static const String themeKey = 'app_theme';
  static const String fontSizeKey = 'font_size';
  static const String firstLaunchKey = 'first_launch';
  static const String autoSaveKey = 'auto_save';
  static const String notificationsKey = 'notifications_enabled';
  
  // Database
  static const String databaseName = 'todo.db';
  static const int databaseVersion = 1;
  
  // Colors
  static const Color primaryColor = Color(0xFF6C63FF);
  static const Color secondaryColor = Color(0xFF00BCD4);
  static const Color accentColor = Color(0xFFFF6B6B);
  static const Color warningColor = Color(0xFFFFA726);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color darkBackground = Color(0xFF1A1A2E);
  static const Color darkSurface = Color(0xFF16213E);
  static const Color textDark = Color(0xFF2D3436);
  
  // Priority Colors
  static const Color highPriority = Color(0xFFFF6B6B);
  static const Color mediumPriority = Color(0xFFFFA726);
  static const Color lowPriority = Color(0xFF66BB6A);
  
  // Category Default Colors
  static const List<Color> categoryColors = [
    Color(0xFF6C63FF),
    Color(0xFF00BCD4),
    Color(0xFFFF6B6B),
    Color(0xFF4CAF50),
    Color(0xFFFFA726),
    Color(0xFFE91E63),
    Color(0xFF9C27B0),
    Color(0xFF3F51B5),
  ];
  
  // Category Default Icons
  static const List<IconData> categoryIcons = [
    Icons.school_rounded,
    Icons.work_rounded,
    Icons.person_rounded,
    Icons.fitness_center_rounded,
    Icons.shopping_cart_rounded,
    Icons.home_rounded,
    Icons.star_rounded,
    Icons.favorite_rounded,
  ];
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double cardRadius = 20.0;
  static const double buttonRadius = 16.0;
  static const double smallRadius = 8.0;
  static const double glassRadius = 24.0;
  static const double glassBlur = 20.0;
  static const double cardElevation = 4.0;
  static const double buttonElevation = 8.0;
  
  // Font Sizes
  static const double fontSizeXXL = 32.0;
  static const double fontSizeXL = 24.0;
  static const double fontSizeL = 20.0;
  static const double fontSizeM = 16.0;
  static const double fontSizeS = 14.0;
  static const double fontSizeXS = 12.0;
  
  // Animation Durations
  static const Duration quickAnim = Duration(milliseconds: 200);
  static const Duration normalAnim = Duration(milliseconds: 400);
  static const Duration slowAnim = Duration(milliseconds: 600);
  
  // Task Limits
  static const int maxTasksPerProject = 100;
  static const int maxSubtasksPerTask = 20;
  static const int maxCategories = 15;
  static const int maxTitleLength = 100;
  static const int maxDescriptionLength = 1000;
  
  // Notification
  static const String notificationChannelId = 'todo_notifications';
  static const String notificationChannelName = 'Task Reminders';
  static const String notificationChannelDesc = 'Reminders for your tasks';
  
  // Date Formats
  static const String dateFormat = 'MMM d, yyyy';
  static const String timeFormat = 'h:mm a';
  static const String dateTimeFormat = 'MMM d, yyyy h:mm a';
  
  // Task Priorities
  static const List<String> priorities = ['Low', 'Medium', 'High'];
  
  // Task Repeat Options
  static const List<String> repeatOptions = [
    'Never',
    'Daily',
    'Weekly',
    'Monthly',
    'Yearly',
    'Custom',
  ];
  
  // Sort Options
  static const List<String> sortOptions = [
    'Due Date',
    'Priority',
    'Created Date',
    'Alphabetical',
    'Manual',
  ];
  
  // View Modes
  static const List<String> viewModes = ['List', 'Grid', 'Calendar'];
  
  // Export Formats
  static const List<String> exportFormats = ['PDF', 'CSV', 'JSON'];
}