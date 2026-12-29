import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Clean Apple / iOS minimalist design system inspired by airy frosted cards,
/// crisp ink typography, and balanced Light & Dark modes ONLY.
class AppTheme {
  AppTheme._();

  static const String _displayFont = 'SF Pro Display';
  static const String _bodyFont = 'SF Pro Text';

  // Light Mode Palette (Clean pearlescent mist + pure white cards + jet ink)
  static const Color lightBg = Color(0xFFF3F6F9);
  static const Color lightMistTop = Color(0xFFDCE7EE);
  static const Color lightMistMid = Color(0xFFEEF3F7);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSubtle = Color(0xFFEDF1F5);
  static const Color lightInk = Color(0xFF111315);
  static const Color lightMuted = Color(0xFF64707D);
  static const Color lightBorder = Color(0xFFE4E9EF);
  static const Color lightAccent = Color(0xFF16181D);
  static const Color lightCoffeeAccent = Color(0xFF8C5A34);

  // Dark Mode Palette (Deep obsidian slate + crisp elevated surfaces + pure white ink)
  static const Color darkBg = Color(0xFF0C0E12);
  static const Color darkMistTop = Color(0xFF1A222C);
  static const Color darkMistMid = Color(0xFF11151B);
  static const Color darkCard = Color(0xFF161A20);
  static const Color darkSubtle = Color(0xFF222730);
  static const Color darkInk = Color(0xFFF6F8FA);
  static const Color darkMuted = Color(0xFF9BA5B4);
  static const Color darkBorder = Color(0xFF262C36);
  static const Color darkAccent = Color(0xFFF6F8FA);
  static const Color darkCoffeeAccent = Color(0xFFD89C66);

  static LinearGradient mistBackground(bool isDark) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0.0, 0.36, 0.72],
        colors: isDark
            ? const [darkMistTop, darkMistMid, darkBg]
            : const [lightMistTop, lightMistMid, lightBg],
      );

  static ThemeData lightTheme() => _build(isDark: false);
  static ThemeData darkTheme() => _build(isDark: true);

  static ThemeData _build({required bool isDark}) {
    final bg = isDark ? darkBg : lightBg;
    final card = isDark ? darkCard : lightCard;
    final subtle = isDark ? darkSubtle : lightSubtle;
    final ink = isDark ? darkInk : lightInk;
    final muted = isDark ? darkMuted : lightMuted;
    final border = isDark ? darkBorder : lightBorder;
    final primary = isDark ? darkAccent : lightAccent;
    final onPrimary = isDark ? darkBg : Colors.white;
    final secondary = isDark ? darkCoffeeAccent : lightCoffeeAccent;

    final scheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: subtle,
      onPrimaryContainer: ink,
      secondary: secondary,
      onSecondary: isDark ? darkBg : Colors.white,
      secondaryContainer: secondary.withValues(alpha: isDark ? 0.18 : 0.12),
      onSecondaryContainer: ink,
      tertiary: const Color(0xFF3E7B5B),
      onTertiary: Colors.white,
      tertiaryContainer: subtle,
      onTertiaryContainer: ink,
      error: isDark ? const Color(0xFFFF6B6B) : const Color(0xFFD63B30),
      onError: Colors.white,
      surface: bg,
      onSurface: ink,
      surfaceContainerLowest: isDark ? const Color(0xFF080A0D) : Colors.white,
      surfaceContainerLow: card,
      surfaceContainer: card,
      surfaceContainerHigh: subtle,
      surfaceContainerHighest: subtle,
      onSurfaceVariant: muted,
      outline: border,
      outlineVariant: border.withValues(alpha: 0.75),
      shadow: Colors.black.withValues(alpha: isDark ? 0.45 : 0.08),
      scrim: Colors.black54,
      inverseSurface: isDark ? Colors.white : lightAccent,
      onInverseSurface: isDark ? lightInk : Colors.white,
      inversePrimary: secondary,
    );

    final textTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: _displayFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 30,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: ink,
        height: 1.15,
      ),
      displaySmall: TextStyle(
        fontFamily: _displayFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: ink,
        height: 1.2,
      ),
      headlineMedium: TextStyle(
        fontFamily: _displayFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 21,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: ink,
        height: 1.22,
      ),
      headlineSmall: TextStyle(
        fontFamily: _displayFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: ink,
        height: 1.25,
      ),
      titleLarge: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
        color: ink,
      ),
      titleSmall: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      bodyLarge: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: ink,
        height: 1.52,
      ),
      bodyMedium: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: muted,
        height: 1.48,
      ),
      bodySmall: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        color: muted,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      labelMedium: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: muted,
      ),
      labelSmall: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: const ['-apple-system', 'Segoe UI', 'Roboto'],
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: muted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: textTheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 66,
        indicatorColor: isDark
            ? Colors.white.withValues(alpha: 0.12)
            : lightAccent.withValues(alpha: 0.08),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final sel = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
            color: sel ? ink : muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final sel = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: sel ? ink : muted,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: card,
          side: BorderSide(color: border),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: primary,
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: onPrimary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide(color: border, width: 1),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        hintStyle: TextStyle(color: muted, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 0.9,
        space: 1,
      ),
    );
  }
}
