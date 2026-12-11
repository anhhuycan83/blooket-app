import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary = Color(0xFF00652C);
  static const Color primaryLight = Color(0xFFC4EDC6);
  static const Color primaryDark = Color(0xFF003916);

  static const Color secondary = Color(0xFF436648);
  static const Color accent = Color(0xFFB00032);
  static const Color accentDark = Color(0xFFD97706);

  static const Color success = Color(0xFF10B981);       // Emerald
  static const Color error = Color(0xFFEF4444);         // Rose/Red
  static const Color purple = Color(0xFF8B5CF6);

  // Blooket card background colors
  static const Color blooketRed = Color(0xFFE11D48);
  static const Color blooketBlue = Color(0xFF2563EB);
  static const Color blooketGreen = Color(0xFF059669);
  static const Color blooketYellow = Color(0xFFD97706);

  static const Color background = Color(0xFFF6FBF2);
  static const Color surface = Colors.white;
  static const Color textMain = Color(0xFF181D17);
  static const Color textMuted = Color(0xFF3F493F);
  static const Color border = Color(0xFFBECABC);

  /// Parse a hex color string like "#4F46E5" or "#FFFBEB" into a Flutter Color
  static Color? parseHex(String? hexString) {
    if (hexString == null || hexString.isEmpty) return null;
    try {
      final buffer = StringBuffer();
      final clean = hexString.replaceFirst('#', '');
      if (clean.length == 6) buffer.write('ff');
      buffer.write(clean);
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (_) {
      return null;
    }
  }
}

class AppTheme {
  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.beVietnamProTextTheme();
    final headingTheme = GoogleFonts.nunitoTextTheme(baseTextTheme);

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        surface: AppColors.surface,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: headingTheme.displayLarge,
        displayMedium: headingTheme.displayMedium,
        displaySmall: headingTheme.displaySmall,
        headlineLarge: headingTheme.headlineLarge,
        headlineMedium: headingTheme.headlineMedium,
        headlineSmall: headingTheme.headlineSmall,
      ).apply(
        bodyColor: AppColors.textMain,
        displayColor: AppColors.textMain,
      ),
      appBarTheme: const AppBarTheme(
        // Keep only icon brightness; null bar colors avoid deprecated Window color APIs.
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.textMain),
        titleTextStyle: TextStyle(
          color: AppColors.textMain,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
