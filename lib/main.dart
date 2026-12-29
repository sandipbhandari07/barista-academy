import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Check locally persisted onboarding flag before first frame (zero login!)
  var showOnboarding = true;
  try {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('barista_academy_settings_v1');
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      showOnboarding = !(decoded['onboardingCompleted'] as bool? ?? false);
    }
  } catch (_) {}

  runApp(
    ProviderScope(
      child: BaristaAcademyApp(initialShowOnboarding: showOnboarding),
    ),
  );
}
