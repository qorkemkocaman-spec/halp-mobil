import 'package:flutter/material.dart';

/// Halp — 4–8 Yaş Çocuk Dostu, Sıcak ve Evrensel Renk Paleti
class HalpTheme {
  static const Color bgCream = Color(0xFFFFFBF2);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color borderWarm = Color(0xFFEBDCC4);
  static const Color textDark = Color(0xFF2B3044);
  static const Color textMuted = Color(0xFF647087);

  static const Color sunnyYellow = Color(0xFFFFC933);
  static const Color sunnyOrange = Color(0xFFFF9F1C);
  static const Color mintGreen = Color(0xFF2EC4B6);
  static const Color leafGreen = Color(0xFF22A559);
  static const Color skyBlue = Color(0xFF20A4F3);
  static const Color lavender = Color(0xFF7B61FF);
  static const Color coralPink = Color(0xFFFF5C93);
  static const Color dinoAmber = Color(0xFFD97706);

  static ThemeData buildTheme() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bgCream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: mintGreen,
        surface: bgCream,
        primary: mintGreen,
        secondary: sunnyOrange,
      ),
      fontFamily: 'sans-serif',
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w900,
          color: textDark,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w900,
          color: textDark,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w800,
          color: textDark,
        ),
        bodyMedium: TextStyle(
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(56, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
