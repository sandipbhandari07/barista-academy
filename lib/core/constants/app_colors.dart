import 'package:flutter/material.dart';

/// Specialty coffee color system for Barista Academy.
class AppColors {
  AppColors._();

  // Brand Core Palette (exact specification)
  static const Color espressoBrown = Color(0xFF3B241B);
  static const Color coffeeBrown = Color(0xFF6F4E37);
  static const Color cream = Color(0xFFF5EFE6);
  static const Color latteBeige = Color(0xFFD8B99C);
  static const Color caramel = Color(0xFFC68B59);
  static const Color darkBackground = Color(0xFF171311);
  static const Color white = Color(0xFFFFFFFF);

  // Extended Warm Surfaces & Semantic Tones
  static const Color lightSurface = Color(0xFFFCF9F5);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSubtle = Color(0xFFEDE4D7);
  static const Color darkSurface = Color(0xFF211B18);
  static const Color darkCard = Color(0xFF2A221E);
  static const Color darkSubtle = Color(0xFF362C27);

  // Text Hierarchy
  static const Color textPrimaryLight = Color(0xFF241610);
  static const Color textSecondaryLight = Color(0xFF655145);
  static const Color textPrimaryDark = Color(0xFFF6EFE6);
  static const Color textSecondaryDark = Color(0xFFC8B6A6);

  // Semantic Feedback Accents
  static const Color cremaGold = Color(0xFFD99B52);
  static const Color matchaSage = Color(0xFF4F7A54);
  static const Color cherryRoast = Color(0xFFB5483A);
  static const Color slateWater = Color(0xFF4D8099);

  // Hero Gradients
  static const LinearGradient espressoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B241B), Color(0xFF5A3726), Color(0xFF6F4E37)],
  );

  static const LinearGradient caramelGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC68B59), Color(0xFF9C6638)],
  );

  static const LinearGradient darkSurfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2A211C), Color(0xFF1B1512)],
  );
}
