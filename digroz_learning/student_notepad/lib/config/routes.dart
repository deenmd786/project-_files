import 'package:flutter/material.dart';

// Screens
import '../screens/home_screen.dart';
import '../screens/note_editor_screen.dart';
import '../screens/notebooks_screen.dart';
import '../screens/search_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/archive_screen.dart';
import '../screens/onboarding_screen.dart'; // <-- Added import

class AppRoutes {
  static const String home = '/';
  static const String noteEditor = '/note-editor';
  static const String notebooks = '/notebooks';
  static const String search = '/search';
  static const String settings = '/settings';
  static const String onboarding = '/onboarding';
  static const String archive = '/archive';
  
  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case home:
        return _buildRoute(const HomeScreen(), routeSettings);
      case noteEditor:
        final noteId = routeSettings.arguments as String?;
        return _buildRoute(NoteEditorScreen(noteId: noteId), routeSettings);
      case notebooks:
        return _buildRoute(const NotebooksScreen(), routeSettings);
      case search:
        return _buildRoute(const SearchScreen(), routeSettings);
      case settings: 
        return _buildRoute(const SettingsScreen(), routeSettings);
      case archive:
        return _buildRoute(const ArchiveScreen(), routeSettings);
      case onboarding: // <-- Added Onboarding Route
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
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.1, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic, // Slightly smoother curve
            )),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}