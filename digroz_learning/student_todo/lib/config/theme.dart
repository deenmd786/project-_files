import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants.dart';

class AppTheme {
  // Priority Colors
  static const Color highPriorityColor = Color(0xFFFF6B6B);
  static const Color mediumPriorityColor = Color(0xFFFFA726);
  static const Color lowPriorityColor = Color(0xFF66BB6A);
  
  // DYNAMIC LIGHT THEME
  static ThemeData getLightTheme(Color accentColor) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: accentColor,
      scaffoldBackgroundColor: AppConstants.lightBackground,
      
      colorScheme: ColorScheme.light(
        primary: accentColor,
        secondary: AppConstants.secondaryColor,
        tertiary: accentColor,
        surface: Colors.white,
        background: AppConstants.lightBackground,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppConstants.textDark,
        onBackground: AppConstants.textDark,
        error: Colors.red,
      ),
      
      textTheme: GoogleFonts.interTextTheme().copyWith(
        headlineLarge: GoogleFonts.poppins(
          fontSize: AppConstants.fontSizeXXL,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: AppConstants.fontSizeXL,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: AppConstants.fontSizeL,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: GoogleFonts.poppins(
          fontSize: AppConstants.fontSizeM,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: AppConstants.fontSizeM,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: AppConstants.fontSizeS,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: AppConstants.fontSizeS,
          fontWeight: FontWeight.w500,
        ),
      ),
      
      cardTheme: CardThemeData(
        elevation: AppConstants.cardElevation,
        shadowColor: accentColor.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        ),
        color: Colors.white,
      ),
      
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: AppConstants.fontSizeXL,
          fontWeight: FontWeight.w600,
          color: AppConstants.textDark,
        ),
      ),
      
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accentColor, // Uses Dynamic Color
        foregroundColor: Colors.white,
        elevation: AppConstants.buttonElevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        ),
      ),
      
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accentColor; // Uses Dynamic Color
          }
          return null;
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      
      chipTheme: ChipThemeData(
        backgroundColor: accentColor.withOpacity(0.1), // Uses Dynamic Color
        labelStyle: GoogleFonts.inter(
          fontSize: AppConstants.fontSizeXS,
          color: accentColor, // Uses Dynamic Color
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.smallRadius),
        ),
      ),
    );
  }
  
  // DYNAMIC DARK THEME
  static ThemeData getDarkTheme(Color accentColor) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: accentColor,
      scaffoldBackgroundColor: AppConstants.darkBackground,
      
      colorScheme: ColorScheme.dark(
        primary: accentColor,
        secondary: AppConstants.secondaryColor,
        tertiary: accentColor,
        surface: AppConstants.darkSurface,
        background: AppConstants.darkBackground,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.white,
        onBackground: Colors.white,
        error: Colors.red,
      ),
      
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        headlineLarge: GoogleFonts.poppins(
          fontSize: AppConstants.fontSizeXXL,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: Colors.white,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: AppConstants.fontSizeXL,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: AppConstants.fontSizeL,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        titleMedium: GoogleFonts.poppins(
          fontSize: AppConstants.fontSizeM,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: AppConstants.fontSizeM,
          fontWeight: FontWeight.w400,
          height: 1.5,
          color: Colors.white,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: AppConstants.fontSizeS,
          fontWeight: FontWeight.w400,
          height: 1.4,
          color: Colors.white70,
        ),
      ),
      
      cardTheme: CardThemeData(
        elevation: AppConstants.cardElevation,
        shadowColor: accentColor.withOpacity(0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        ),
        color: AppConstants.darkSurface,
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accentColor, 
        foregroundColor: Colors.white,
        elevation: AppConstants.buttonElevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        ),
      ),
      
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accentColor; 
          }
          return null;
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      
      chipTheme: ChipThemeData(
        backgroundColor: accentColor.withOpacity(0.2), 
        labelStyle: GoogleFonts.inter(
          fontSize: AppConstants.fontSizeXS,
          color: accentColor, 
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.smallRadius),
        ),
      ),
    );
  }
  
  // Premium Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AppConstants.primaryColor, AppConstants.secondaryColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    colors: [AppConstants.accentColor, AppConstants.warningColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Glass effect decoration
  static BoxDecoration glassDecoration(BuildContext context) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(AppConstants.glassRadius),
      gradient: LinearGradient(
        colors: [
          Theme.of(context).colorScheme.surface.withOpacity(0.7),
          Theme.of(context).colorScheme.surface.withOpacity(0.3),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      border: Border.all(
        color: Colors.white.withOpacity(0.2),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          blurRadius: AppConstants.glassBlur,
          spreadRadius: 5,
        ),
      ],
    );
  }
  
  // Priority colors getter
  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return highPriorityColor;
      case 'medium':
        return mediumPriorityColor;
      case 'low':
        return lowPriorityColor;
      default:
        return lowPriorityColor;
    }
  }
}