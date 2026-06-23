import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'utils/ad_manager.dart'; // ADDED
import 'config/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Ads
  await AdManager.initialize(); // ADDED
  
  await Hive.initFlutter();
  await Hive.openBox(AppConstants.settingsBox);
  await Hive.openBox(AppConstants.cacheBox);
  
  final dbService = DatabaseService.instance;
  await dbService.database;
  
  await NotificationService.instance.initialize();
  
  final prefs = await SharedPreferences.getInstance();
  final bool isFirstLaunch = prefs.getBool(AppConstants.firstLaunchKey) ?? true;
  
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  
  runApp(StudentTodoApp(isFirstLaunch: isFirstLaunch));
}