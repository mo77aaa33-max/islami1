import 'package:flutter/material.dart';

class AppColors {
  static const Color black = Color(0xFF121212);
  static const Color background = Color(0xFF1C1C1C);
  static const Color card = Color(0xFF2A2A2A);
  static const Color gold = Color(0xFFE2BE7F);
  static const Color goldDark = Color(0xFFB8955A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color grey = Color(0xFFB5B5B5);
  static const Color blackTransparent = Color(0x99202020); // 60%
  static const Color goldTransparent = Color(0x33E2BE7F); // 20%
}

class AppAssets {
  static const String pattern = 'assets/images/pattern.png';
  static const String mosque = 'assets/images/mosque.png';
  static const String sebha = 'assets/images/sebha.png';
  static const String hadithJson = 'assets/hadith/nawawi.json';
  static String suraFile(int number) => 'assets/quran/$number.txt';
}

class AppFonts {
  static const String ui = 'ElMessiri';
  static const String quran = 'AmiriQuran';
}

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      fontFamily: AppFonts.ui,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        secondary: AppColors.gold,
        surface: AppColors.card,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.white,
        displayColor: AppColors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.gold,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.ui,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.gold,
        ),
      ),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.gold),
    );
  }
}

/// 123 -> ١٢٣
String toArabicDigits(Object value) {
  const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  var text = value.toString();
  for (var i = 0; i < 10; i++) {
    text = text.replaceAll(western[i], eastern[i]);
  }
  return text;
}
