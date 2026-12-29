import 'package:flutter/services.dart';

/// Respects user haptic feedback preference everywhere in the app.
class HapticService {
  HapticService._();

  static bool enabled = true;

  static void light() {
    if (enabled) HapticFeedback.lightImpact();
  }

  static void medium() {
    if (enabled) HapticFeedback.mediumImpact();
  }

  static void selection() {
    if (enabled) HapticFeedback.selectionClick();
  }

  static void heavy() {
    if (enabled) HapticFeedback.heavyImpact();
  }
}
