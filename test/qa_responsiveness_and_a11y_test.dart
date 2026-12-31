import 'dart:io';

import 'package:barista_academy/core/ai/barista_ai_engine.dart';
import 'package:barista_academy/core/theme/app_theme.dart';
import 'package:barista_academy/data/models/progress_models.dart';
import 'package:barista_academy/data/models/quiz_models.dart';
import 'package:barista_academy/data/repositories/content_repository.dart';
import 'package:barista_academy/data/repositories/progress_repository.dart';
import 'package:barista_academy/features/ai_chat/barista_ai_chat_screen.dart';
import 'package:barista_academy/features/home/home_screen.dart';
import 'package:barista_academy/features/learn/brewing_methods_screen.dart';
import 'package:barista_academy/features/learn/equipment_hub_screen.dart';
import 'package:barista_academy/features/learn/latte_art_studio_screen.dart';
import 'package:barista_academy/features/learn/learn_screen.dart';
import 'package:barista_academy/features/learn/lesson_detail_screen.dart';
import 'package:barista_academy/features/learn/module_detail_screen.dart';
import 'package:barista_academy/features/learn/recipe_detail_screen.dart';
import 'package:barista_academy/features/learn/recipes_screen.dart';
import 'package:barista_academy/features/onboarding/onboarding_screen.dart';
import 'package:barista_academy/features/practice/flashcard_study_screen.dart';
import 'package:barista_academy/features/practice/flashcards_screen.dart';
import 'package:barista_academy/features/practice/practice_screen.dart';
import 'package:barista_academy/features/practice/quiz_config_screen.dart';
import 'package:barista_academy/features/practice/quiz_results_screen.dart';
import 'package:barista_academy/features/practice/quiz_session_screen.dart';
import 'package:barista_academy/features/progress/achievements_screen.dart';
import 'package:barista_academy/features/progress/backup_restore_screen.dart';
import 'package:barista_academy/features/progress/bookmarks_screen.dart';
import 'package:barista_academy/features/progress/progress_screen.dart';
import 'package:barista_academy/features/progress/settings_screen.dart';
import 'package:barista_academy/features/search/search_screen.dart';
import 'package:barista_academy/features/tools/barista_timer_screen.dart';
import 'package:barista_academy/features/tools/coffee_water_calculator_screen.dart';
import 'package:barista_academy/features/tools/espresso_calculator_screen.dart';
import 'package:barista_academy/features/tools/grind_size_guide_screen.dart';
import 'package:barista_academy/features/tools/milk_calculator_screen.dart';
import 'package:barista_academy/features/tools/tools_screen.dart';
import 'package:barista_academy/features/tools/troubleshooting_screen.dart';
import 'package:barista_academy/features/tools/unit_converter_screen.dart';
import 'package:barista_academy/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
}

class _FakeProgressNotifier extends ProgressNotifier {
  _FakeProgressNotifier(ContentRepository content)
      : super(_NoOpProgressRepo(), content);

  @override
  Future<void> refresh() async => state = ProgressSnapshot.empty;

  @override
  Future<void> markLessonVisited(String lessonId, String moduleId) async {}
}

class _NoOpProgressRepo implements ProgressRepository {
  @override
  Future<ProgressSnapshot> loadSnapshot() async => ProgressSnapshot.empty;

  @override
  Future<String> getLessonNote(String lessonId) async => '';

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  late _DiskBundle bundle;
  late ContentRepository contentRepo;
  late OfflineBaristaAiEngine aiEngine;

  setUpAll(() {
    bundle = _DiskBundle();
    contentRepo = ContentRepository(bundle: bundle);
    aiEngine = OfflineBaristaAiEngine(contentRepo, bundle: bundle);
  });

  List<(String, Widget)> allScreens() => [
        ('Onboarding', const OnboardingScreen()),
        ('Home', const HomeScreen()),
        ('Learn', const LearnScreen()),
        ('ModuleDetail', const ModuleDetailScreen(moduleId: 'mod_05')),
        ('LessonDetail', const LessonDetailScreen(lessonId: 'les_05_01')),
        ('Recipes', const RecipesScreen()),
        ('RecipeDetail', const RecipeDetailScreen(recipeId: 'rec_flat_white')),
        ('EquipmentHub', const EquipmentHubScreen()),
        ('LatteArtStudio', const LatteArtStudioScreen()),
        ('BrewingMethods', const BrewingMethodsScreen()),
        ('AiCoach', const BaristaAiChatScreen()),
        ('Practice', const PracticeScreen()),
        ('Flashcards', const FlashcardsScreen()),
        ('FlashcardStudy', const FlashcardStudyScreen(deckId: 'deck_terminology')),
        ('QuizConfig', const QuizConfigScreen(categoryId: 'espresso')),
        (
          'QuizSession',
          const QuizSessionScreen(
            config: QuizSessionConfig(
              categoryId: 'espresso',
              categoryName: 'Espresso Quiz',
              mode: QuizMode.practice,
              questionCount: 5,
            ),
          ),
        ),
        (
          'QuizResults',
          QuizResultsScreen(
            payload: QuizResultsPayload(
              config: const QuizSessionConfig(
                categoryId: 'espresso',
                categoryName: 'Espresso Quiz',
                mode: QuizMode.practice,
                questionCount: 5,
              ),
              attempt: QuizAttemptRecord(
                categoryId: 'espresso',
                categoryName: 'Espresso Quiz',
                mode: 'Practice Mode',
                difficulty: 'All',
                totalQuestions: 5,
                correctCount: 4,
                incorrectCount: 1,
                skippedCount: 0,
                scorePercent: 80.0,
                durationSeconds: 75,
                passed: true,
                completedAt: DateTime(2026, 12, 31),
                categoryBreakdown: const {'espresso': 80.0},
              ),
              questions: const [],
              answers: const {},
            ),
          ),
        ),
        ('Tools', const ToolsScreen()),
        ('EspressoCalc', const EspressoCalculatorScreen()),
        ('CoffeeWaterCalc', const CoffeeWaterCalculatorScreen()),
        ('MilkCalc', const MilkCalculatorScreen()),
        ('GrindGuide', const GrindSizeGuideScreen()),
        ('Troubleshooting', const TroubleshootingScreen()),
        ('UnitConverter', const UnitConverterScreen()),
        ('BaristaTimer', const BaristaTimerScreen()),
        ('Search', const SearchScreen()),
        ('Progress', const ProgressScreen()),
        ('Achievements', const AchievementsScreen()),
        ('Bookmarks', const BookmarksScreen()),
        ('Settings', const SettingsScreen()),
        ('BackupRestore', const BackupRestoreScreen()),
      ];

  Future<List<String>> auditMatrix(
    WidgetTester tester, {
    required Size size,
    required double textScale,
    required bool isDark,
    double keyboardInset = 0,
    List<(String, Widget)>? subset,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    SharedPreferences.setMockInitialValues({});

    final failures = <String>[];
    for (final (name, widget) in (subset ?? allScreens())) {
      final errs = <String>[];
      final prev = FlutterError.onError;
      FlutterError.onError = (d) => errs.add(d.exceptionAsString());
      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              contentRepositoryProvider.overrideWithValue(contentRepo),
              baristaAiEngineProvider.overrideWithValue(aiEngine),
              progressProvider
                  .overrideWith((_) => _FakeProgressNotifier(contentRepo)),
            ],
            child: MaterialApp(
              theme: isDark ? AppTheme.darkTheme() : AppTheme.lightTheme(),
              builder: (context, child) {
                final mq = MediaQuery.of(context);
                return MediaQuery(
                  data: mq.copyWith(
                    textScaler: TextScaler.linear(textScale),
                    viewInsets: EdgeInsets.only(bottom: keyboardInset),
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },
              home: widget,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
      } catch (e) {
        errs.add(e.toString());
      } finally {
        FlutterError.onError = prev;
      }
      if (errs.isNotEmpty) {
        failures.add('$name (${size.width.toInt()}x${size.height.toInt()}, scale=$textScale, kb=$keyboardInset): ${errs.join(" | ")}');
      }
    }
    return failures;
  }

  testWidgets('Landscape mobile (800x360) has zero layout overflows across all screens',
      (tester) async {
    addTearDown(tester.view.reset);
    final failures = await auditMatrix(
      tester,
      size: const Size(800, 360),
      textScale: 1.0,
      isDark: false,
    );
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  testWidgets('Tablet portrait (800x1280) & landscape (1024x768) have zero overflows',
      (tester) async {
    addTearDown(tester.view.reset);
    final f1 = await auditMatrix(
      tester,
      size: const Size(800, 1280),
      textScale: 1.0,
      isDark: true,
    );
    final f2 = await auditMatrix(
      tester,
      size: const Size(1024, 768),
      textScale: 1.0,
      isDark: false,
    );
    expect([...f1, ...f2], isEmpty, reason: [...f1, ...f2].join('\n'));
  });

  testWidgets('Max accessibility font scaling (1.25x) on standard phone (412x915) has zero overflows',
      (tester) async {
    addTearDown(tester.view.reset);
    final failures = await auditMatrix(
      tester,
      size: const Size(412, 915),
      textScale: 1.25,
      isDark: false,
    );
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  testWidgets('Keyboard open (300px bottom inset) on all text-input screens causes zero overflows',
      (tester) async {
    addTearDown(tester.view.reset);
    final inputScreens = <(String, Widget)>[
      ('AiCoach', const BaristaAiChatScreen()),
      ('Search', const SearchScreen()),
      ('Recipes', const RecipesScreen()),
      ('LessonDetail', const LessonDetailScreen(lessonId: 'les_01_01')),
      ('UnitConverter', const UnitConverterScreen()),
      ('BackupRestore', const BackupRestoreScreen()),
    ];
    final failures = await auditMatrix(
      tester,
      size: const Size(390, 844),
      textScale: 1.0,
      isDark: false,
      keyboardInset: 300,
      subset: inputScreens,
    );
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  testWidgets('Accessibility semantics tree builds cleanly and meets tap target guidelines on primary screens',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});

    final handle = tester.ensureSemantics();
    try {
      for (final screen in [
        const HomeScreen(),
        const LearnScreen(),
        const BaristaAiChatScreen(),
        const PracticeScreen(),
        const ToolsScreen(),
        const SettingsScreen(),
      ]) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              contentRepositoryProvider.overrideWithValue(contentRepo),
              baristaAiEngineProvider.overrideWithValue(aiEngine),
              progressProvider
                  .overrideWith((_) => _FakeProgressNotifier(contentRepo)),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme(),
              home: screen,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
    } finally {
      handle.dispose();
    }
  });
}
