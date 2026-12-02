import 'package:flutter/material.dart';

/// Colours and ThemeData for the app, based on Subway's green and yellow.
class AppTheme {
  static const Color subwayGreen = Color(0xFF008C15);
  static const Color subwayDarkGreen = Color(0xFF005A0E);
  static const Color subwayYellow = Color(0xFFFFC20D);
  static const Color background = Color(0xFFF6F8F2);

  /// Builds the Material 3 theme used by every screen.
  static ThemeData buildTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: subwayGreen,
      primary: subwayGreen,
      secondary: subwayYellow,
      onSecondary: Colors.black,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: subwayGreen,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: subwayYellow,
        foregroundColor: Colors.black,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: subwayGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}
