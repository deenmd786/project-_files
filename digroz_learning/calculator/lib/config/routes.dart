import 'package:flutter/material.dart';
import '../screens/calculator_screen.dart';
import '../screens/history_screen.dart';
import '../screens/settings_screen.dart';

class AppRoutes {
  // We removed the home route entirely
  static const String calculator = '/calculator';
  static const String history = '/history';
  static const String settings = '/settings';
  static const String onboarding = '/onboarding';
  
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.calculator: 
        return _buildPageRoute(const CalculatorScreen(), settings);
        
      case AppRoutes.history: 
        return _buildPageRoute(const HistoryScreen(), settings);
        
      case AppRoutes.settings: 
        return _buildPageRoute(const SettingsScreen(), settings);
        
      default:
        // Since HomeScreen is gone, the safest default fallback is the Calculator
        return _buildPageRoute(const CalculatorScreen(), settings);
    }
  }
  
  static PageRouteBuilder _buildPageRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);
        
        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }
}