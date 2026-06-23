import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:nism_exam_prep/manager/ad_manager.dart';
import 'package:nism_exam_prep/widgets/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppTheme.surfaceWhite, 
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  await MobileAds.instance.initialize();
  
  // Pre-load your ads here
  AdManager.loadAppOpenAd();
  AdManager.loadInterstitialAd(); 
  
  runApp(const NismPrepApp());
}

class NismPrepApp extends StatefulWidget {
  const NismPrepApp({Key? key}) : super(key: key);

  @override
  State<NismPrepApp> createState() => _NismPrepAppState();
}

class _NismPrepAppState extends State<NismPrepApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Show App Open Ad when app is resumed
    if (state == AppLifecycleState.resumed) {
      AdManager.showAppOpenAdIfAvailable();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Digroz NISM Prep',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme, 
      home: const AuthWrapper(),
    );
  }
}


class AppTheme {
  // Brand Colors
  static const Color primaryBlue = Color(0xFF2563EB); // Royal Blue
  static const Color surfaceWhite = Color(0xFFF8FAFC); // Slate White
  static const Color borderColor = Color(0xFFE2E8F0); // Light Slate

  static ThemeData get lightTheme {
    final baseTextTheme = ThemeData.light().textTheme;
    final poppinsTextTheme = GoogleFonts.poppinsTextTheme(baseTextTheme);

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: surfaceWhite,
      
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue,
        surface: surfaceWhite,
      ),
      
      textTheme: poppinsTextTheme.copyWith(
        displayLarge: poppinsTextTheme.displayLarge?.copyWith(fontWeight: FontWeight.w800),
        titleLarge: poppinsTextTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),

      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        backgroundColor: surfaceWhite,
        foregroundColor: Colors.black87,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: Colors.black87,
        ),
        iconTheme: const IconThemeData(color: Colors.black87, size: 22),
      ),
      
      // ✅ FIXED: Using CardThemeData instead of CardTheme
      cardTheme: CardThemeData(
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 8),
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderColor, width: 1), 
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        labelStyle: const TextStyle(fontWeight: FontWeight.w500, color: Colors.blueGrey),
        
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
      ),
    );
  }
}