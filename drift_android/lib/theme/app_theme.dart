import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Drift color palette
  static const bgPrimary = Color(0xFF0F0F0F);
  static const bgSecondary = Color(0xFF1A1A1A);
  static const bgTertiary = Color(0xFF242424);
  static const textPrimary = Color(0xFFF5F0E8);
  static const textSecondary = Color(0xFFA8A39D);
  static const textTertiary = Color(0xFF6B6660);
  static const accent = Color(0xFFE5A64E);
  static const accentHover = Color(0xFFD4943D);
  static const accentMuted = Color(0x26E5A64E);
  static const priorityHigh = Color(0xFFE5645A);
  static const priorityHighBg = Color(0x1FE5645A);
  static const priorityMedium = Color(0xFFE5A64E);
  static const priorityMediumBg = Color(0x1FE5A64E);
  static const priorityLow = Color(0xFF7EB89B);
  static const priorityLowBg = Color(0x1F7EB89B);
  static const success = Color(0xFF7EB89B);
  static const danger = Color(0xFFE5645A);
  static const border = Color(0xFF2A2A2A);
  static const borderHover = Color(0xFF3A3A3A);

  // Light mode
  static const bgPrimaryLight = Color(0xFFFAFAF8);
  static const bgSecondaryLight = Color(0xFFFFFFFF);
  static const bgTertiaryLight = Color(0xFFF0EDE8);
  static const textPrimaryLight = Color(0xFF1A1A1A);
  static const textSecondaryLight = Color(0xFF6B6660);
  static const borderLight = Color(0xFFE5E0D8);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgPrimary,
      colorScheme: ColorScheme.dark(
        primary: accent,
        onPrimary: bgPrimary,
        secondary: accent,
        surface: bgSecondary,
        onSurface: textPrimary,
        error: danger,
      ),
      cardColor: bgSecondary,
      dividerColor: border,
      textTheme: _buildTextTheme(textPrimary, textSecondary),
      appBarTheme: AppBarTheme(
        backgroundColor: bgPrimary,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.syne(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: bgPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: bgSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgTertiary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
        hintStyle: TextStyle(color: textTertiary),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: bgTertiary,
        selectedColor: accentMuted,
        labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: bgSecondary,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: bgSecondary,
        contentTextStyle: TextStyle(color: textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: bgPrimaryLight,
      colorScheme: ColorScheme.light(
        primary: accent,
        onPrimary: Colors.white,
        secondary: accent,
        surface: bgSecondaryLight,
        onSurface: textPrimaryLight,
        error: danger,
      ),
      cardColor: bgSecondaryLight,
      dividerColor: borderLight,
      textTheme: _buildTextTheme(textPrimaryLight, textSecondaryLight),
      appBarTheme: AppBarTheme(
        backgroundColor: bgPrimaryLight,
        foregroundColor: textPrimaryLight,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.syne(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: textPrimaryLight,
          letterSpacing: -0.5,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: bgSecondaryLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgTertiaryLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
        hintStyle: TextStyle(color: textSecondaryLight),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: bgSecondaryLight,
      ),
    );
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      headlineLarge: GoogleFonts.syne(fontSize: 32, fontWeight: FontWeight.w700, color: primary, letterSpacing: -0.5),
      headlineMedium: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.w600, color: primary),
      headlineSmall: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w500, color: primary),
      titleLarge: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w600, color: primary),
      titleMedium: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600, color: primary),
      titleSmall: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: primary),
      bodyLarge: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w400, color: primary),
      bodyMedium: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w400, color: secondary),
      bodySmall: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, color: secondary),
      labelLarge: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: primary),
      labelSmall: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1.2, color: secondary),
    );
  }
}
