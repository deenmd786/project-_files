import 'package:flutter/material.dart';

// --- Screen Imports ---
import '../screens/home_screen.dart';
import '../screens/alarm_editor_screen.dart';
import '../screens/alarm_dismiss_screen.dart';
import '../screens/sound_picker_screen.dart';
import '../screens/challenge_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/onboarding_screen.dart'; 

import 'constants.dart';

class AppRoutes {
  // 🔴 FIX: Added Global Navigator Key to manage notification-clicks anywhere in the app
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static const String home = '/';
  static const String alarmEditor = '/alarm-editor';
  static const String alarmDismiss = '/alarm-dismiss';
  static const String soundPicker = '/sound-picker';
  static const String challenge = '/challenge';
  static const String settings = '/settings';
  static const String onboarding = '/onboarding';
  
  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case home:
        return _buildRoute(const HomeScreen(), routeSettings);
        
      case alarmEditor:
        final alarmId = routeSettings.arguments as int?; 
        return _buildRoute(AlarmEditorScreen(alarmId: alarmId), routeSettings);
        
      case alarmDismiss:
        final alarmId = routeSettings.arguments as int; 
        return _buildRoute(AlarmDismissScreen(alarmId: alarmId), routeSettings);
        
      case soundPicker:
        return _buildRoute(const SoundPickerScreen(), routeSettings);
        
      case challenge:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return _buildRoute(ChallengeScreen(args: args), routeSettings);
        
      case settings: 
        return _buildRoute(const SettingsScreen(), routeSettings);

      case onboarding: 
        return _buildRoute(const OnboardingScreen(), routeSettings);
        
      default:
        return _buildRoute(const HomeScreen(), routeSettings);
    }
  }
  
  static PageRouteBuilder _buildRoute(Widget page, RouteSettings routeSettings) {
    return PageRouteBuilder(
      settings: routeSettings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      transitionDuration: AppConstants.normalAnim,
    );
  }
}