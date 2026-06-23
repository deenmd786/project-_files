import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/alarm_provider.dart';
import 'providers/sound_provider.dart';
import 'providers/challenge_provider.dart';
import 'providers/theme_provider.dart';
import 'config/theme.dart';
import 'config/routes.dart';
import 'config/constants.dart';

class BrainAlarmClockApp extends StatelessWidget {
  final bool showOnboarding; 

  const BrainAlarmClockApp({super.key, required this.showOnboarding}); 

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AlarmProvider()),
        ChangeNotifierProvider(create: (_) => SoundProvider()),
        ChangeNotifierProvider(create: (_) => ChallengeProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            
            // 🔴 CRITICAL FIX: Attach the global navigator key here!
            // This allows the Alarm Provider to change screens even if the app is minimized.
            navigatorKey: AppRoutes.navigatorKey, 
            
            initialRoute: showOnboarding ? AppRoutes.onboarding : AppRoutes.home,
            onGenerateRoute: AppRoutes.generateRoute,
          );
        },
      ),
    );
  }
}