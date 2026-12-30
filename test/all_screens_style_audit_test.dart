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
  Future<String> getLessonNote(String lessonId) async => '';

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  testWidgets(
      'Exhaustive 360x800 compact phone Light & Dark render audit across all 26 screens',
      (tester) async {
    // Tight 360x800 Android phone viewport to surface any RenderFlex overflows
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final bundle = _DiskBundle();
    final contentRepo = ContentRepository(bundle: bundle);
    final aiEngine = OfflineBaristaAiEngine(contentRepo, bundle: bundle);

    final screens = <(String, Widget)>[
      ('Onboarding', const OnboardingScreen()),
      ('Home', const HomeScreen()),
      ('Learn', const LearnScreen()),
      ('ModuleDetail', const ModuleDetailScreen(moduleId: 'mod_05')),
      ('LessonDetail_M1', const LessonDetailScreen(lessonId: 'les_01_01')),
      ('LessonDetail_M3_Roast', const LessonDetailScreen(lessonId: 'les_03_01')),
      ('LessonDetail_M5_Espresso', const LessonDetailScreen(lessonId: 'les_05_01')),
      ('LessonDetail_M7_Milk', const LessonDetailScreen(lessonId: 'les_07_01')),
      ('LessonDetail_M11_Wheel', const LessonDetailScreen(lessonId: 'les_11_01')),
      ('LessonDetail_M13_Water', const LessonDetailScreen(lessonId: 'les_13_01')),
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
              completedAt: DateTime(2026, 12, 30),
              categoryBreakdown: const {'espresso': 80.0, 'grinding': 65.0},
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

    final failures = <String>[];

    for (final isDark in [false, true]) {
      final modeLabel = isDark ? 'DARK' : 'LIGHT';
      for (final entry in screens) {
        final (name, widget) = entry;
        final errors = <String>[];
        final prevOnError = FlutterError.onError;
        FlutterError.onError = (details) {
          errors.add(details.exceptionAsString());
        };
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
                home: widget,
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        } catch (e) {
          errors.add(e.toString());
        } finally {
          FlutterError.onError = prevOnError;
        }
        if (errors.isNotEmpty) {
          failures.add('[$modeLabel] $name -> ${errors.join(' | ')}');
        }
      }
    }

    expect(
      failures,
      isEmpty,
      reason: 'Layout/runtime errors found:\n${failures.join('\n')}',
    );
  });
}
