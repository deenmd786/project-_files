import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/task_editor_screen.dart';
import '../screens/categories_screen.dart';
import '../screens/projects_screen.dart';
import '../screens/calendar_screen.dart';
import '../screens/search_screen.dart';
import '../screens/settings_screen.dart';
import 'constants.dart';

class AppRoutes {
  static const String home = '/';
  static const String taskEditor = '/task-editor';
  static const String categories = '/categories';
  static const String projects = '/projects';
  static const String calendar = '/calendar';
  static const String search = '/search';
  static const String settings = '/settings';
  static const String onboarding = '/onboarding';
  
  // FIXED: Renamed 'settings' to 'routeSettings'
  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case home:
        return _buildPageRoute(const HomeScreen(), routeSettings);
      case taskEditor:
        final taskId = routeSettings.arguments as String?;
        return _buildPageRoute(TaskEditorScreen(taskId: taskId), routeSettings);
      case categories:
        return _buildPageRoute(const CategoriesScreen(), routeSettings);
      case projects:
        return _buildPageRoute(const ProjectsScreen(), routeSettings);
      case calendar:
        return _buildPageRoute(const CalendarScreen(), routeSettings);
      case search:
        return _buildPageRoute(const SearchScreen(), routeSettings);
      case settings: // Now correctly refers to the static const String 'settings'
        return _buildPageRoute(const SettingsScreen(), routeSettings);
      default:
        return _buildPageRoute(const HomeScreen(), routeSettings);
    }
  }
  
  // FIXED: Renamed for consistency
  static PageRouteBuilder _buildPageRoute(Widget page, RouteSettings routeSettings) {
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
              curve: Curves.easeInOutCubic,
            )),
            child: child,
          ),
        );
      },
      transitionDuration: AppConstants.normalAnim,
    );
  }
}