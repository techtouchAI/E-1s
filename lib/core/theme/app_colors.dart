import 'package:flutter/material.dart';

/// Classroom palette for *1st Int*: the navy and gold of the app icon on a
/// soft paper background, with a low-glare dark variant.
abstract final class AppColors {
  // Light palette.
  static const Color paper = Color(0xFFF6F8FB);
  static const Color paperElevated = Color(0xFFFFFFFF);
  static const Color paperSubtle = Color(0xFFE9EEF4);
  static const Color ink = Color(0xFF16202B);
  static const Color inkMuted = Color(0xFF526070);
  static const Color border = Color(0xFFD6DEE8);

  static const Color navy = Color(0xFF154C79);
  static const Color gold = Color(0xFFF2B233);
  static const Color goldDeep = Color(0xFFA86F00);
  static const Color teal = Color(0xFF16767A);
  static const Color green = Color(0xFF2E7D4F);
  static const Color navyMist = Color(0xFFDCE8F4);
  static const Color goldMist = Color(0xFFFDF0D2);
  static const Color tealMist = Color(0xFFD7EEEE);

  // Dark palette.
  static const Color night = Color(0xFF0F151C);
  static const Color nightSurface = Color(0xFF17202A);
  static const Color nightElevated = Color(0xFF202B37);
  static const Color nightInk = Color(0xFFEAF0F6);
  static const Color nightMuted = Color(0xFFA9B6C4);
  static const Color nightBorder = Color(0xFF2E3B4A);

  static const Color navyLight = Color(0xFF8CC3EE);
  static const Color goldLight = Color(0xFFF7C963);
  static const Color tealLight = Color(0xFF6CCBCB);
  static const Color greenLight = Color(0xFF7BC99A);

  /// Colour of a unit card (cycles through the accents).
  static Color unitAccent(int unit, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    switch (unit % 4) {
      case 1:
        return dark ? navyLight : navy;
      case 2:
        return dark ? tealLight : teal;
      case 3:
        return dark ? goldLight : goldDeep;
      default:
        return dark ? greenLight : green;
    }
  }

  /// Resolves a semantic accent token from JSON (`primary`, `secondary`,
  /// `gold`, `green`), mirroring the reference app's palette mapping.
  static Color resolveAccent(String key, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    switch (key) {
      case 'secondary':
        return isDark ? tealLight : teal;
      case 'gold':
        return isDark ? goldLight : goldDeep;
      case 'green':
        return isDark ? greenLight : green;
      case 'primary':
      default:
        return isDark ? navyLight : navy;
    }
  }
}
