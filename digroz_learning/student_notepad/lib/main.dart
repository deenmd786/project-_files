import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart'; 
import 'package:shared_preferences/shared_preferences.dart';

// Providers
import 'providers/notes_provider.dart';
import 'providers/notebooks_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/search_provider.dart';

// Config & Services
import 'config/theme.dart';
import 'config/routes.dart';
import 'services/database_service.dart';
import 'utils/ad_manager.dart';

void main() async {
  // Ensure bindings are initialized before accessing native code
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Ads
  await AdManager.initialize();  
  
  // Initialize Hive (Local Storage)
  await Hive.initFlutter();
  await Hive.openBox('settings');
  await Hive.openBox('notes_cache');
  
  // Initialize SQLite Database
  await DatabaseService.instance.database;
  
  // Check Onboarding Status
  final prefs = await SharedPreferences.getInstance();
  final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;
  
  // Set transparent status bar for edge-to-edge premium UI
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  
  // Enable edge-to-edge layout
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
  );
  
  // Boot the app and pass the onboarding flag
  runApp(StudentNotepadApp(hasSeenOnboarding: hasSeenOnboarding));
}

class StudentNotepadApp extends StatelessWidget {
  // CHANGED: Made nullable to safeguard against framework memory clearing during hot reload
  final bool? hasSeenOnboarding;

  const StudentNotepadApp({super.key, this.hasSeenOnboarding});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NotesProvider()),
        ChangeNotifierProvider(create: (_) => NotebooksProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          
          // Get the dynamic accent color (e.g., Cyan)
          final dynamicAccentColor = themeProvider.getAccentColorValue();

          return MaterialApp(
            title: 'StudentNotepad Pro',
            debugShowCheckedModeBanner: false,
            
            // Dynamic Light Theme
            theme: AppTheme.lightTheme.copyWith(
              primaryColor: dynamicAccentColor,
              colorScheme: AppTheme.lightTheme.colorScheme.copyWith(
                primary: dynamicAccentColor,
              ),
            ),
            
            // Dynamic Dark Theme
            darkTheme: AppTheme.darkTheme.copyWith(
              primaryColor: dynamicAccentColor,
              colorScheme: AppTheme.darkTheme.colorScheme.copyWith(
                primary: dynamicAccentColor,
              ),
            ),
            
            themeMode: themeProvider.themeMode,
            
            // Text Scaling based on user preferences
            builder: (context, widget) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(themeProvider.fontScale),
                ),
                child: widget!,
              );
            },
            
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              FlutterQuillLocalizations.delegate, 
            ],
            supportedLocales: const [
              Locale('en', 'US'),
            ],
            
            // FIX: Added a null-safety fallback (?? false) so hot reloads never crash the app
            initialRoute: (hasSeenOnboarding ?? false) ? AppRoutes.home : AppRoutes.onboarding,
            onGenerateRoute: AppRoutes.generateRoute,
          );
        },
      ),
    );
  }
}