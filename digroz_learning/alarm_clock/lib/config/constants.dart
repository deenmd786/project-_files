import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'Brain Alarm Pro';
  static const String appVersion = '1.0.0';
  
  // Storage Keys
  static const String settingsBox = 'settings';
  static const String alarmsBox = 'alarms';
  static const String themeKey = 'app_theme';
  static const String volumeKey = 'alarm_volume';
  static const String challengeKey = 'challenge_type';
  static const String snoozeKey = 'snooze_enabled';
  static const String firstLaunchKey = 'first_launch';
  
  // Colors
  static const Color primaryColor = Color(0xFF6C63FF);
  static const Color secondaryColor = Color(0xFF00BCD4);
  static const Color accentColor = Color(0xFFFF6B6B);
  static const Color alarmColor = Color(0xFFFF416C);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFFA726);
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color darkBackground = Color(0xFF0F0F1A);
  static const Color darkSurface = Color(0xFF1A1A2E);
  static const Color textDark = Color(0xFF2D3436);
  
  // UI Constants
  static const double defaultPadding = 20.0;
  static const double cardRadius = 24.0;
  static const double buttonRadius = 16.0;
  static const double smallRadius = 12.0;
  
  // Animation Durations
  static const Duration quickAnim = Duration(milliseconds: 200);
  static const Duration normalAnim = Duration(milliseconds: 400);
  static const Duration slowAnim = Duration(milliseconds: 600);
  
  // Alarm Defaults
  static const double defaultVolume = 0.8;
  static const int defaultSnoozeMinutes = 5;
  static const int maxSnoozeCount = 3;
  static const double volumeStep = 0.1;
  static const double minVolume = 0.0;
  static const double maxVolume = 1.0;

  static const String notificationChannelId = 'alarm_channel';
  static const String notificationChannelName = 'Alarm Notifications';
  static const String notificationChannelDesc = 'Channel for alarm notifications';
  
  // Challenge Types
  static const List<String> challengeTypes = [
    'Math Problems',
    'Memory Game',
    'Puzzle',
    'Typing',
    'Pattern Match',
    'Phone Shake', // 🔴 Added Phone Shake and removed unused challenges
  ];
  
  // Challenge Difficulty
  static const List<String> difficultyLevels = ['Easy', 'Medium', 'Hard', 'Expert'];
  
  // Math Operations
  static const List<String> mathOperations = ['+', '-', '×', '÷', 'Mixed'];
  
  static const List<Map<String, String>> preloadedSounds = [
    // --- The Default ---
    {'name': 'Standard Default', 'file': 'default_alarm.mp3', 'category': 'Classic'},

    // --- Classic & Digital Alarms ---
    {'name': 'Alarm Clock', 'file': 'alarm_clock.mp3', 'category': 'Classic'},
    {'name': 'Digital Alarm', 'file': 'digital_alarm_clock.mp3', 'category': 'Classic'},
    {'name': 'Digital Alarm 1', 'file': 'digital_alarm_clock_1.mp3', 'category': 'Classic'},
    {'name': 'Digital Alarm 2', 'file': 'digital_alarm_clock_2.mp3', 'category': 'Classic'},
    {'name': 'Digital Alarm 3', 'file': 'digital_alarm_clock_3.mp3', 'category': 'Classic'},
    {'name': 'Digital Alarm 4', 'file': 'digital_alarm_clock_4.mp3', 'category': 'Classic'},
    {'name': 'Digital Alarm 5', 'file': 'digital_alarm_clock_5.mp3', 'category': 'Classic'},

    // --- Nature Sounds ---
    {'name': 'Bird', 'file': 'bird.mp3', 'category': 'Nature'},
    {'name': 'Bird 1', 'file': 'bird_1.mp3', 'category': 'Nature'},
    {'name': 'Bird 2', 'file': 'bird_2.mp3', 'category': 'Nature'},
    {'name': 'Bird 3', 'file': 'bird_3.mp3', 'category': 'Nature'},
    {'name': 'Bird 4', 'file': 'bird_4.mp3', 'category': 'Nature'},
    {'name': 'Bird 5', 'file': 'bird_5.mp3', 'category': 'Nature'},

    // --- Music ---
    {'name': 'Guitar', 'file': 'guitar.mp3', 'category': 'Music'},
    {'name': 'Guitar 1', 'file': 'guitar_1.mp3', 'category': 'Music'},
    {'name': 'Guitar 2', 'file': 'guitar_2.mp3', 'category': 'Music'},
    {'name': 'Guitar 3', 'file': 'guitar_3.mp3', 'category': 'Music'},
    {'name': 'Guitar 4', 'file': 'guitar_4.mp3', 'category': 'Music'},
    {'name': 'Guitar 5', 'file': 'guitar_5.mp3', 'category': 'Music'},
    {'name': 'Guitar 6', 'file': 'guitar_6.mp3', 'category': 'Music'},
    {'name': 'Guitar 7', 'file': 'guitar_7.mp3', 'category': 'Music'},
    {'name': 'Guitar 8', 'file': 'guitar_8.mp3', 'category': 'Music'},
    {'name': 'Guitar 9', 'file': 'guitar_9.mp3', 'category': 'Music'},

    // --- Fun & Energy ---
    {'name': 'Baby Sound', 'file': 'baby_sound.mp3', 'category': 'Fun'},
    {'name': 'Wake Up', 'file': 'wake_up.mp3', 'category': 'Energy'},
    {'name': 'Telli Lilli', 'file': 'tilli_lilli.mp3', 'category': 'Fun'},
  ];
  
  static const List<String> soundCategories = [
    'All',
    'Classic',
    'Nature',
    'Music',
    'Fun',
    'Energy',
  ];
  
  // Repeat Days
  static const Map<int, String> weekDays = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };
}