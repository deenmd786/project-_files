import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alarm/alarm.dart'; 
import 'package:google_mobile_ads/google_mobile_ads.dart'; // 🔴 Added Ad Import

import 'app.dart';
import 'services/alarm_service.dart';
import 'services/notification_service.dart';
import 'config/constants.dart';

// NOTE: If you are strictly using SharedPreferences now, 
// you do not need Hive. I have removed the Hive init code to keep this clean.

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  
  // Initialize the native Alarm package BEFORE the app runs
  await Alarm.init(); 
  
  // 🔴 FIX: Initialize Google Mobile Ads SDK here so your banners load immediately!
  await MobileAds.instance.initialize();
  
  // Ensure services finish initializing before mounting the UI
  await _initializeBackgroundServices();
  
  final prefs = await SharedPreferences.getInstance();
  final showOnboarding = prefs.getBool(AppConstants.firstLaunchKey) ?? true;
  
  runApp(BrainAlarmClockApp(showOnboarding: showOnboarding));
}

Future<void> _initializeBackgroundServices() async {
  try {
    await NotificationService.instance.initialize();
    await AlarmService.instance.initialize();
  } catch (e) {
    debugPrint('Error initializing services: $e');
  }
}