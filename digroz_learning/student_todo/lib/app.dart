import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/task_provider.dart';
import 'providers/category_provider.dart';
import 'providers/project_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/notification_provider.dart';

import 'screens/home_screen.dart';
// 👇 ADD THIS IMPORT
import 'screens/onboarding_screen.dart'; 
import 'config/theme.dart';
import 'config/routes.dart';
import 'config/constants.dart';

class StudentTodoApp extends StatelessWidget {
  final bool isFirstLaunch;

  const StudentTodoApp({
    super.key, 
    required this.isFirstLaunch,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => ProjectProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          
          final customAccentColor = themeProvider.getAccentColorValue();

          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            
            theme: AppTheme.getLightTheme(customAccentColor),
            darkTheme: AppTheme.getDarkTheme(customAccentColor),
            themeMode: themeProvider.themeMode,
            
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(themeProvider.fontScale), 
                ),
                child: child!,
              );
            },
            
            // 👇 FIXED: Now routes dynamically based on the first launch flag
            home: isFirstLaunch ? const OnboardingScreen() : const HomeScreen(),
            onGenerateRoute: AppRoutes.generateRoute,
          );
        },
      ),
    );
  }
}