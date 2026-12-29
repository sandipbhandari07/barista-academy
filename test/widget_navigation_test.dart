import 'dart:io';

import 'package:barista_academy/app.dart';
import 'package:barista_academy/core/ai/barista_ai_engine.dart';
import 'package:barista_academy/data/models/progress_models.dart';
import 'package:barista_academy/data/repositories/content_repository.dart';
import 'package:barista_academy/data/repositories/progress_repository.dart';
import 'package:barista_academy/providers/app_providers.dart';
import 'package:barista_academy/shared/widgets/coffee_media.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DiskAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = File(key).readAsBytesSync();
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return File(key).readAsStringSync();
  }
}

class _FakeProgressNotifier extends ProgressNotifier {
  _FakeProgressNotifier(ContentRepository content)
      : super(_NoOpProgressRepo(), content);

  @override
  Future<void> refresh() async {
    state = ProgressSnapshot.empty;
  }

  @override
  Future<void> markLessonVisited(String lessonId, String moduleId) async {}
}

class _NoOpProgressRepo implements ProgressRepository {
  @override
  Future<ProgressSnapshot> loadSnapshot() async => ProgressSnapshot.empty;

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  testWidgets(
      'App launches offline with clean Light/Dark UI, AI Coach in navbar, no My Progress tab, and Settings gear icon',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final bundle = _DiskAssetBundle();
    final contentRepo = ContentRepository(bundle: bundle);
    final aiEngine = OfflineBaristaAiEngine(contentRepo, bundle: bundle);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(contentRepo),
          baristaAiEngineProvider.overrideWithValue(aiEngine),
          progressProvider
              .overrideWith((_) => _FakeProgressNotifier(contentRepo)),
        ],
        child: const BaristaAcademyApp(initialShowOnboarding: false),
      ),
    );
    await tester.pumpAndSettle();

    // Verify zero login / sign-in / registration barriers
    expect(find.textContaining('Sign In'), findsNothing);
    expect(find.textContaining('Login'), findsNothing);
    expect(find.textContaining('Register'), findsNothing);

    // Verify 5 bottom navigation destinations (AI Coach present, My Progress removed)
    final navBar = find.byType(NavigationBar);
    expect(navBar, findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Home')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Learn')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('AI Coach')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Practice')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Tools')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('My Progress')), findsNothing);

    // Tap AI Coach tab in bottom navbar & verify visual figure + zero redirect buttons
    await tester.tap(find.descendant(of: navBar, matching: find.text('AI Coach')));
    await tester.pumpAndSettle();
    expect(find.text('100% Offline Barista Assistant'), findsOneWidget);
    expect(find.byType(CoffeeMedia), findsAtLeastNWidgets(1));

    // Ask an offline question via composer and verify figure + clean answer with no redirect buttons
    await tester.enterText(
      find.byType(TextField),
      'Why is my espresso sour?',
    );
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    // Scroll down to ensure full new AI reply bubble is in viewport
    await tester.drag(find.byType(ListView).last, const Offset(0, -450));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        RegExp('finer', caseSensitive: false),
        findRichText: true,
      ),
      findsAtLeastNWidgets(1),
    );
    expect(find.byType(CoffeeMedia), findsAtLeastNWidgets(1));
    expect(find.textContaining('Open '), findsNothing);
    expect(find.textContaining('View in '), findsNothing);

    // Navigate to Learn tab
    await tester.tap(find.descendant(of: navBar, matching: find.text('Learn')));
    await tester.pumpAndSettle();
    expect(find.text('13 Academy Modules'), findsOneWidget);

    // Navigate to Practice tab
    await tester.tap(find.descendant(of: navBar, matching: find.text('Practice')));
    await tester.pumpAndSettle();
    expect(find.text('Practice & Examinations'), findsOneWidget);

    // Navigate to Tools tab & test live Espresso Calculator interaction
    await tester.tap(find.descendant(of: navBar, matching: find.text('Tools')));
    await tester.pumpAndSettle();
    expect(find.text('Barista Practice Tools'), findsOneWidget);

    await tester.tap(find.text('Espresso Calculator'));
    await tester.pumpAndSettle();
    expect(find.text('Target Ratio Presets'), findsOneWidget);

    await tester.tap(find.text('Ristretto 1:1.5'));
    await tester.pumpAndSettle();
    expect(find.text('1 : 1.50'), findsOneWidget);

    // Go back & tap Settings icon in top bar
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings').first);
    await tester.pumpAndSettle();

    // Verify Light Mode & Dark Mode ONLY and zero Personalization / Display Name fields
    expect(find.text('Light Mode'), findsOneWidget);
    expect(find.text('Dark Mode'), findsOneWidget);
    expect(find.text('System'), findsNothing);
    expect(find.text('Personalization'), findsNothing);
    expect(find.textContaining('Display Name'), findsNothing);
    expect(find.textContaining('Theme Studio'), findsNothing);

    // Toggle Dark Mode live
    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets(
      'Onboarding introduces app without login or name input and transitions to Home',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final contentRepo = ContentRepository(bundle: _DiskAssetBundle());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(contentRepo),
          progressProvider
              .overrideWith((_) => _FakeProgressNotifier(contentRepo)),
        ],
        child: const BaristaAcademyApp(initialShowOnboarding: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Learn Coffee.'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    // No editable name personalization input on onboarding
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
