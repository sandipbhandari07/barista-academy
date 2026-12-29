import 'dart:convert';
import 'dart:io';

import 'package:barista_academy/data/database/app_database.dart';
import 'package:barista_academy/data/database/backup_service.dart';
import 'package:barista_academy/data/models/flashcard_models.dart';
import 'package:barista_academy/data/models/learning_models.dart';
import 'package:barista_academy/data/models/progress_models.dart';
import 'package:barista_academy/data/models/quiz_models.dart';
import 'package:barista_academy/data/models/recipe_models.dart';
import 'package:barista_academy/data/repositories/progress_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('Offline Content & Asset Integrity Tests', () {
    test('All 13 modules, 64 recipes, 12 equipment, 8 latte art, 10 brewers, 15 quiz categories, 105+ questions & 64 flashcards load cleanly offline with zero broken assets', () {
      List<dynamic> loadList(String file) =>
          jsonDecode(File('assets/data/$file').readAsStringSync())
              as List<dynamic>;

      final modules = loadList('modules.json')
          .map((e) => AcademyModule.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(modules.length, 13);
      final lessonIds = <String>{};
      for (final m in modules) {
        expect(m.lessons, isNotEmpty, reason: '${m.title} must not be empty');
        expect(File(m.heroImage).existsSync(), isTrue,
            reason: 'Missing ${m.heroImage}');
        for (final l in m.lessons) {
          expect(lessonIds.add(l.id), isTrue, reason: 'Duplicate ${l.id}');
          expect(File(l.image).existsSync(), isTrue,
              reason: 'Missing ${l.image}');
          expect(l.introduction, isNotEmpty);
          expect(l.technicalExplanation, isNotEmpty);
          expect(l.checkpoint.options.length, greaterThanOrEqualTo(2));
        }
      }

      final recipes = loadList('recipes.json')
          .map((e) => CoffeeRecipe.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(recipes.length, 64);
      final recIds = <String>{};
      for (final r in recipes) {
        expect(recIds.add(r.id), isTrue);
        expect(r.ingredients, isNotEmpty);
        expect(r.steps, isNotEmpty);
        expect(File(r.image).existsSync(), isTrue);
      }

      final equipment = loadList('equipment.json')
          .map((e) => EquipmentItem.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(equipment.length, 12);
      for (final e in equipment) {
        expect(File(e.svg).existsSync(), isTrue, reason: 'Missing ${e.svg}');
      }

      final latteArt = loadList('latte_art.json')
          .map((e) => LatteArtPattern.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(latteArt.length, 8);
      for (final p in latteArt) {
        expect(File(p.svg).existsSync(), isTrue, reason: 'Missing ${p.svg}');
      }

      final brewers = loadList('brewing_methods.json')
          .map((e) => BrewingMethodItem.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(brewers.length, 10);
      for (final b in brewers) {
        expect(File(b.svg).existsSync(), isTrue, reason: 'Missing ${b.svg}');
      }

      final quizCats = loadList('quiz_categories.json')
          .map((e) => QuizCategoryMeta.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(quizCats.length, 15);

      final questions = loadList('quizzes.json')
          .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(questions.length, greaterThanOrEqualTo(100));
      final qIds = <String>{};
      for (final q in questions) {
        expect(qIds.add(q.id), isTrue, reason: 'Duplicate question ${q.id}');
        if (q.image != null) {
          expect(File(q.image!).existsSync(), isTrue,
              reason: 'Missing quiz asset ${q.image}');
        }
      }

      final flashcards = loadList('flashcards.json')
          .map((e) => FlashcardItem.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(flashcards.length, 64);
    });
  });

  group('SQLite Database Persistence & Local Backup/Restore Tests', () {
    test('Persists lessons, notes, bookmarks, quizzes, weak topics, flashcards, achievements and restores cleanly from backup JSON', () async {
      final db = await AppDatabase.openInMemoryForTest(databaseFactoryFfi);
      final repo = ProgressRepository(db);
      final backup = BackupService(db);

      final rawMods =
          jsonDecode(File('assets/data/modules.json').readAsStringSync())
              as List<dynamic>;
      final modules = rawMods
          .map((e) => AcademyModule.fromJson(e as Map<String, dynamic>))
          .toList();

      // 1. Complete a lesson & save a personal note & bookmark
      await repo.toggleLessonCompleted(
        lessonId: 'les_01_01',
        moduleId: 'mod_01',
        completed: true,
      );
      await repo.saveLessonNote('les_01_01', 'Dial Ethiopian washed at 93 C');
      await repo.toggleBookmark(
        BookmarkItem(
          itemId: 'rec_flat_white',
          itemType: 'recipe',
          title: 'Flat White',
          subtitle: 'Hot Espresso & Milk',
          createdAt: DateTime(2026, 12, 26),
        ),
      );

      // 2. Save a quiz attempt with one missed question (weak topic)
      final attempt = QuizAttemptRecord(
        categoryId: 'espresso',
        categoryName: 'Espresso Quiz',
        mode: 'Practice Mode',
        difficulty: 'Beginner',
        totalQuestions: 2,
        correctCount: 1,
        incorrectCount: 1,
        skippedCount: 0,
        scorePercent: 50.0,
        durationSeconds: 45,
        passed: false,
        completedAt: DateTime(2026, 12, 26),
        categoryBreakdown: const {'espresso': 50.0},
      );
      await repo.saveQuizAttempt(attempt, {'q021': true, 'q022': false});

      // 3. Review flashcard & evaluate achievements
      await repo.saveFlashcardReview(
        SpacedRepetitionEngine.schedule(
          cardId: 'fc01',
          deckId: 'deck_terminology',
          isKnown: true,
        ),
      );
      final unlocked = await repo.evaluateAndUnlockAchievements(modules);
      expect(unlocked, contains('ach_coffee_beginner'));

      // 4. Export complete offline backup JSON
      const originalSettings = AppSettings(
        themeMode: ThemeMode.dark,
        fontScale: 1.1,
        onboardingCompleted: true,
      );
      final exportedJson = await backup.exportToJson(originalSettings);

      // 5. Wipe database completely to simulate fresh device
      await repo.resetAllProgress();
      final wiped = await repo.loadSnapshot();
      expect(wiped.completedLessonIds, isEmpty);
      expect(wiped.bookmarks, isEmpty);
      expect(wiped.quizAttempts, isEmpty);

      // 6. Restore from JSON backup & verify 100% fidelity!
      final restoreRes = await backup.restoreFromJson(exportedJson);
      expect(restoreRes.success, isTrue);
      expect(restoreRes.restoredSettings?.isDarkMode, isTrue);
      expect(restoreRes.restoredSettings?.themeMode, ThemeMode.dark);
      expect(restoreRes.restoredSettings?.fontScale, closeTo(1.1, 0.001));

      final restored = await repo.loadSnapshot();
      expect(restored.completedLessonIds, contains('les_01_01'));
      expect(restored.weakQuestionIds, contains('q022'));
      expect(restored.bookmarks.length, 1);
      expect(restored.quizAttempts.length, 1);
      expect(restored.flashcardProgress.containsKey('fc01'), isTrue);
      expect(restored.unlockedAchievements, contains('ach_coffee_beginner'));
      expect(
        await repo.getLessonNote('les_01_01'),
        'Dial Ethiopian washed at 93 C',
      );

      await db.close();
    });

    test('Rejects invalid or corrupted backup JSON cleanly', () async {
      final db = await AppDatabase.openInMemoryForTest(databaseFactoryFfi);
      final backup = BackupService(db);
      final res = await backup.restoreFromJson('{"app": "other_app"}');
      expect(res.success, isFalse);
      await db.close();
    });
  });
}
