import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ---------------------------------------------------------
  // LIGHT THEME (Clean, Luxury Corporate Look)
  // ---------------------------------------------------------
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF8F9FA),
    
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF2563EB),     // Tech Blue
      secondary: Color(0xFF00E5FF),   // Electric Cyan
      tertiary: Color(0xFF10B981),    // Growth Green
      surface: Color(0xFFFFFFFF),
      onPrimary: Colors.white,
      onSecondary: Color(0xFF0F172A),
      onSurface: Color(0xFF0F172A),   // Deep slate for readable text
    ),
    
    textTheme: _buildTextTheme(ThemeData.light().textTheme, isDark: false),
    
    cardTheme: CardThemeData(
      elevation: 0, // Flat design with shadows handles premium look better
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      color: Colors.white,
    ),
    
    elevatedButtonTheme: _buildButtonTheme(const Color(0xFF2563EB)),
  );

  // ---------------------------------------------------------
  // DARK THEME (Futuristic, Tech-Driven Digital Look)
  // ---------------------------------------------------------
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0B0F19), // Deep cinematic space
    
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF3B82F6),     // Bright Tech Blue
      secondary: Color(0xFF00F0FF),   // Neon Cyan
      tertiary: Color(0xFF00E676),    // Neon Growth Green
      surface: Color(0xFF151C2C),     // Elevated dark surface
      onPrimary: Colors.white,
      onSecondary: Color(0xFF0B0F19),
      onSurface: Color(0xFFF8FAFC),   // Off-white for less eye strain
    ),
    
    textTheme: _buildTextTheme(ThemeData.dark().textTheme, isDark: true),
    
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: Colors.white.withOpacity(0.05), width: 1),
      ),
      color: const Color(0xFF151C2C),
    ),
    
    elevatedButtonTheme: _buildButtonTheme(const Color(0xFF3B82F6)),
  );

  // ---------------------------------------------------------
  // TYPOGRAPHY CONFIGURATION
  // ---------------------------------------------------------
  static TextTheme _buildTextTheme(TextTheme base, {required bool isDark}) {
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final secondaryTextColor = isDark ? Colors.white70 : const Color(0xFF475569);

    return GoogleFonts.interTextTheme(base).copyWith(
      headlineLarge: GoogleFonts.poppins(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.5,
        color: textColor,
      ),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleLarge: GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: textColor,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: secondaryTextColor,
      ),
    );
  }

  // ---------------------------------------------------------
  // BUTTON CONFIGURATION
  // ---------------------------------------------------------
  static ElevatedButtonThemeData _buildButtonTheme(Color primaryColor) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 8,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        shadowColor: primaryColor.withOpacity(0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      ),
    );
  }

  // ---------------------------------------------------------
  // PREMIUM GRADIENTS & DECORATIONS
  // ---------------------------------------------------------
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF00F0FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient growthGradient = LinearGradient(
    colors: [Color(0xFF00F0FF), Color(0xFF00E676)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Upgraded Glass effect for the floating overlay
  static BoxDecoration glassDecoration(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      color: isDark 
          ? const Color(0xFF0B0F19).withOpacity(0.65) 
          : Colors.white.withOpacity(0.70),
      border: Border.all(
        color: isDark 
            ? Colors.white.withOpacity(0.08) 
            : Colors.black.withOpacity(0.05),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
          blurRadius: 24,
          spreadRadius: 0,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}