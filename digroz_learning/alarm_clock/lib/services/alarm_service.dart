import 'package:flutter/material.dart'; // Added for debugPrint
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/alarm_model.dart';
import '../config/constants.dart';

class AlarmService {
  static final AlarmService instance = AlarmService._internal();
  factory AlarmService() => instance;
  AlarmService._internal();
  
  // 🔴 FIX: Added the missing initialize method called by main.dart
  Future<void> initialize() async {
    try {
      // You can place any startup or verification logic here if needed.
      // For now, we fetch the alarms once to ensure the storage system is readable.
      await getAllAlarms();
      debugPrint('AlarmService initialized successfully.');
    } catch (e) {
      debugPrint('Error inside AlarmService initialization: $e');
    }
  }
  
  Future<List<AlarmModel>> getAllAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    final alarmsJson = prefs.getString(AppConstants.alarmsBox);
    
    if (alarmsJson == null) return [];
    
    // try-catch block for safe JSON parsing
    try {
      final List<dynamic> alarmsList = jsonDecode(alarmsJson);
      return alarmsList.map((json) => AlarmModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error parsing alarms JSON: $e');
      // If the database is corrupted, return an empty list instead of crashing
      return []; 
    }
  }
  
  Future<void> saveAlarm(AlarmModel alarm) async {
    final prefs = await SharedPreferences.getInstance();
    final alarms = await getAllAlarms();
    
    final index = alarms.indexWhere((a) => a.id == alarm.id);
    if (index != -1) {
      alarms[index] = alarm;
    } else {
      alarms.add(alarm);
    }
    
    final alarmsJson = jsonEncode(alarms.map((a) => a.toJson()).toList());
    await prefs.setString(AppConstants.alarmsBox, alarmsJson);
  }
  
  Future<void> deleteAlarm(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final alarms = await getAllAlarms();
    
    alarms.removeWhere((a) => a.id == id);
    
    final alarmsJson = jsonEncode(alarms.map((a) => a.toJson()).toList());
    await prefs.setString(AppConstants.alarmsBox, alarmsJson);
  }
}