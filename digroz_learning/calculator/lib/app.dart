import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/theme_provider.dart';
import 'config/theme.dart';
import 'config/routes.dart';

class StudentCalculatorApp extends StatelessWidget {
  final bool hasCompletedOnboarding;
  
  const StudentCalculatorApp({
    super.key, 
    required this.hasCompletedOnboarding,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Calculator Pro',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode, 
          
          // Route directly to the calculator if onboarding is done
          initialRoute: hasCompletedOnboarding ? '/calculator' : '/onboarding',
          onGenerateRoute: AppRoutes.generateRoute,
        );
      },
    );
  }
}