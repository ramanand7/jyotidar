import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ── Brand Colors (shared) ──
  static const Color saffron      = Color(0xFFFF6B00);
  static const Color saffronLight = Color(0xFFFF8C42);
  static const Color saffronDark  = Color(0xFFE05A00);
  static const Color gold         = Color(0xFFFFD700);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color errorRed     = Color(0xFFE53935);

  // ── Dark palette ──
  static const Color nightSky     = Color(0xFF070D14);
  static const Color starWhite    = Color(0xFFF0E6FF);
  static const Color mutedText    = Color(0xFF9B8AAF);
  static const Color cardBg       = Color(0xFF12192A);
  static const Color cardBgLight  = Color(0xFF1C2A40);
  static const Color dividerColor = Color(0xFF2A3A55);

  // ── Light palette ──
  static const Color _lightBg         = Color(0xFFFFF8F0);
  static const Color _lightCard       = Color(0xFFFFFFFF);
  static const Color _lightText       = Color(0xFF1A1A2E);
  static const Color _lightMuted      = Color(0xFF6B6B80);
  static const Color _lightDivider    = Color(0xFFE8DDD0);

  static const Map<String, Color> rashiColors = {
    'mesh':      Color(0xFFFF6B6B),
    'vrishabh':  Color(0xFF4CAF50),
    'mithun':    Color(0xFFFFD700),
    'kark':      Color(0xFF64B5F6),
    'singh':     Color(0xFFFF8C42),
    'kanya':     Color(0xFF81C784),
    'tula':      Color(0xFFBA68C8),
    'vrishchik': Color(0xFFEF5350),
    'dhanu':     Color(0xFF4DB6AC),
    'makar':     Color(0xFF90A4AE),
    'kumbh':     Color(0xFF7986CB),
    'meen':      Color(0xFF80DEEA),
  };

  // ── Dark Theme ──
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: nightSky,
      primaryColor: saffron,
      colorScheme: const ColorScheme.dark(
        primary: saffron,
        secondary: gold,
        surface: cardBg,
        error: errorRed,
        onPrimary: Colors.white,
        onSecondary: nightSky,
        onSurface: starWhite,
      ),
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: starWhite),
        titleTextStyle: TextStyle(
          color: starWhite,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: dividerColor, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: saffron, width: 2),
        ),
        labelStyle: const TextStyle(color: mutedText),
        hintStyle: const TextStyle(color: mutedText),
      ),
      dividerColor: dividerColor,
      iconTheme: const IconThemeData(color: starWhite),
      splashFactory: InkSparkle.splashFactory,
      textTheme: const TextTheme(
        displayLarge:  TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: starWhite),
        headlineLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: starWhite),
        headlineMedium:TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: starWhite),
        titleLarge:    TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: starWhite),
        bodyLarge:     TextStyle(fontSize: 16, color: starWhite, height: 1.6),
        bodyMedium:    TextStyle(fontSize: 14, color: mutedText, height: 1.5),
        bodySmall:     TextStyle(fontSize: 12, color: mutedText),
        labelLarge:    TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: saffron),
      ),
    );
  }

  // ── Light Theme ──
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: _lightBg,
      primaryColor: saffron,
      colorScheme: const ColorScheme.light(
        primary: saffron,
        secondary: gold,
        surface: _lightCard,
        error: errorRed,
        onPrimary: Colors.white,
        onSecondary: _lightText,
        onSurface: _lightText,
      ),
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: _lightText),
        titleTextStyle: TextStyle(
          color: _lightText,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: _lightCard,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _lightDivider, width: 0.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _lightCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _lightDivider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _lightDivider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: saffron, width: 2),
        ),
        labelStyle: const TextStyle(color: _lightMuted),
        hintStyle: const TextStyle(color: _lightMuted),
      ),
      dividerColor: _lightDivider,
      iconTheme: const IconThemeData(color: _lightText),
      splashFactory: InkSparkle.splashFactory,
      textTheme: const TextTheme(
        displayLarge:  TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: _lightText),
        headlineLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: _lightText),
        headlineMedium:TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: _lightText),
        titleLarge:    TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _lightText),
        bodyLarge:     TextStyle(fontSize: 16, color: _lightText, height: 1.6),
        bodyMedium:    TextStyle(fontSize: 14, color: _lightMuted, height: 1.5),
        bodySmall:     TextStyle(fontSize: 12, color: _lightMuted),
        labelLarge:    TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: saffron),
      ),
    );
  }
}
