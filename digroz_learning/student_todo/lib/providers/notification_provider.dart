import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';
import '../config/constants.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService.instance;
  
  bool _notificationsEnabled = true;
  bool _reminderBeforeDue = true;
  int _reminderMinutes = 30;
  bool _dailySummary = false;
  String _summaryTime = '20:00';
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  
  bool get notificationsEnabled => _notificationsEnabled;
  bool get reminderBeforeDue => _reminderBeforeDue;
  int get reminderMinutes => _reminderMinutes;
  bool get dailySummary => _dailySummary;
  String get summaryTime => _summaryTime;
  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  
  NotificationProvider() {
    _loadPreferences();
  }
  
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _notificationsEnabled = prefs.getBool(AppConstants.notificationsKey) ?? true;
    _reminderBeforeDue = prefs.getBool('reminder_before_due') ?? true;
    _reminderMinutes = prefs.getInt('reminder_minutes') ?? 30;
    _dailySummary = prefs.getBool('daily_summary') ?? false;
    _summaryTime = prefs.getString('summary_time') ?? '20:00';
    _soundEnabled = prefs.getBool('sound_enabled') ?? true;
    _vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
    notifyListeners();
  }
  
  Future<void> toggleNotifications(bool value) async {
    _notificationsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.notificationsKey, value);
    
    if (!value) {
      await _notificationService.cancelAllNotifications();
    }
    
    notifyListeners();
  }
  
  Future<void> setReminderBeforeDue(bool value) async {
    _reminderBeforeDue = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reminder_before_due', value);
    notifyListeners();
  }
  
  Future<void> setReminderMinutes(int minutes) async {
    _reminderMinutes = minutes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reminder_minutes', minutes);
    notifyListeners();
  }
  
  Future<void> toggleDailySummary(bool value) async {
    _dailySummary = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('daily_summary', value);
    notifyListeners();
  }
  
  Future<void> setSummaryTime(String time) async {
    _summaryTime = time;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('summary_time', time);
    notifyListeners();
  }
  
  Future<void> toggleSound(bool value) async {
    _soundEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_enabled', value);
    notifyListeners();
  }
  
  Future<void> toggleVibration(bool value) async {
    _vibrationEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibration_enabled', value);
    notifyListeners();
  }
}