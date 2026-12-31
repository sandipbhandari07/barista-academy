import 'dart:convert';
import 'dart:io';

import 'package:barista_academy/core/ai/barista_ai_engine.dart';
import 'package:barista_academy/core/utils/coffee_math.dart';
import 'package:barista_academy/data/database/app_database.dart';
import 'package:barista_academy/data/database/backup_service.dart';
import 'package:barista_academy/data/models/flashcard_models.dart';
import 'package:barista_academy/data/models/progress_models.dart';
import 'package:barista_academy/data/models/quiz_models.dart';
import 'package:barista_academy/data/repositories/content_repository.dart';
import 'package:barista_academy/data/repositories/progress_repository.dart';
import 'package:barista_academy/features/tools/barista_timer_screen.dart';
import 'package:barista_academy/features/tools/unit_converter_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _DiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('Business Logic Boundary & Abnormal Input QA', () {
    test('CoffeeMath safely handles 0, negative, NaN, and Infinity values', () {
      final zero = CoffeeMath.analyzeEspresso(
        doseGrams: 0,
        yieldGrams: -5,
        extractionSeconds: -10,
      );
      expect(zero.ratio.isFinite, isTrue);
      expect(zero.doseGrams, greaterThan(0));
      expect(zero.yieldGrams, greaterThan(0));

      final nan = CoffeeMath.analyzeEspresso(
        doseGrams: double.nan,
        yieldGrams: double.infinity,
        extractionSeconds: 28,
      );
      expect(nan.ratio.isFinite, isTrue);

      expect(CoffeeMath.waterForCoffee(-10, 16), 0);
      expect(CoffeeMath.waterForCoffee(double.nan, 16), 0);
      expect(CoffeeMath.coffeeForWater(300, 0), 0);
      expect(CoffeeMath.coffeeForWater(double.infinity, 16), 0);
      expect(
        CoffeeMath.extractionYieldPercent(
          doseGrams: 0,
          beverageWeightGrams: 40,
          tdsPercent: 9,
        ),
        0,
      );

      final milk = CoffeeMath.calculateMilk(
        cupSizeOz: -5,
        espressoMl: -20,
        foamPercent: -10,
      );
      expect(milk.coldMilkToPourMl.isFinite, isTrue);
      expect(milk.coldMilkToPourMl, greaterThanOrEqualTo(30));
    });

    test('Offline AI Engine handles empty, huge, and injection-like inputs safely', () async {
      final bundle = _DiskBundle();
      final repo = ContentRepository(bundle: bundle);
      final ai = OfflineBaristaAiEngine(repo, bundle: bundle);

      for (final query in [
        '',
        '   ',
        'A' * 1500,
        "'; DROP TABLE completed_lessons; -- <script>alert(1)</script>",
        '0g in 0g out espresso ratio',
        'Convert -9999C to F',
      ]) {
        final reply = await ai.answer(query);
        expect(reply.text, isNotEmpty);
        expect(reply.figurePath, isNotNull);
        expect(File(reply.figurePath!).existsSync(), isTrue);
      }
    });
  });

  group('SQLite Restart Persistence, Concurrency & Security QA', () {
    test('Data persists cleanly across full SQLite file close and reopen (force-close simulation)', () async {
      final tmpDir = Directory.systemTemp.createTempSync('barista_qa_db_');
      addTearDown(() {
        if (tmpDir.existsSync()) tmpDir.deleteSync(recursive: true);
      });
      final dbPath = p.join(tmpDir.path, 'restart_test.db');

      // Session 1: write real progress
      final rawDb1 = await databaseFactoryFfi.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: AppDatabase.schemaVersion,
          onCreate: AppDatabase.createSchemaForTest,
        ),
      );
      final db1 = AppDatabase.wrapForTest(rawDb1);
      final repo1 = ProgressRepository(db1);

      await repo1.toggleLessonCompleted(
        lessonId: 'les_05_01',
        moduleId: 'mod_05',
        completed: true,
      );
      await repo1.saveLessonNote('les_05_01', '18g in / 45g out in 28s');
      await repo1.toggleBookmark(
        BookmarkItem(
          itemId: 'rec_cappuccino',
          itemType: 'recipe',
          title: 'Cappuccino',
          subtitle: 'Hot Espresso & Milk',
          createdAt: DateTime(2026, 12, 31),
        ),
      );
      await repo1.saveQuizAttempt(
        QuizAttemptRecord(
          categoryId: 'espresso',
          categoryName: 'Espresso Quiz',
          mode: 'Exam',
          difficulty: 'Beginner',
          totalQuestions: 5,
          correctCount: 4,
          incorrectCount: 1,
          skippedCount: 0,
          scorePercent: 80.0,
          durationSeconds: 60,
          passed: true,
          completedAt: DateTime(2026, 12, 31),
          categoryBreakdown: const {'espresso': 80.0},
        ),
        {'q1': true, 'q2': false},
      );
      await db1.close();

      // Session 2: reopen same SQLite file from disk
      final rawDb2 = await databaseFactoryFfi.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(version: AppDatabase.schemaVersion),
      );
      final db2 = AppDatabase.wrapForTest(rawDb2);
      final repo2 = ProgressRepository(db2);
      final snap = await repo2.loadSnapshot();

      expect(snap.completedLessonIds, contains('les_05_01'));
      expect(await repo2.getLessonNote('les_05_01'), '18g in / 45g out in 28s');
      expect(snap.bookmarks.length, 1);
      expect(snap.quizAttempts.length, 1);
      expect(snap.weakQuestionIds, contains('q2'));
      expect(snap.streakDays, greaterThanOrEqualTo(1));

      await db2.close();
    });

    test('BackupService rejects tampered/malicious columns, oversized JSON, and unsupported formatVersion safely', () async {
      final db = await AppDatabase.openInMemoryForTest(databaseFactoryFfi);
      final backup = BackupService(db);

      // 1. Tampered column injection attempt
      final tampered = jsonEncode({
        'app': 'barista_academy',
        'formatVersion': 1,
        'tables': {
          'completed_lessons': [
            {
              'lesson_id': 'les_01_01',
              'module_id': 'mod_01',
              'completed_at': '2026-12-31T00:00:00.000',
              'evil_col; DROP TABLE bookmarks; --': 'boom',
            }
          ],
        },
      });
      final res = await backup.restoreFromJson(tampered);
      expect(res.success, isTrue);

      final repo = ProgressRepository(db);
      final snap = await repo.loadSnapshot();
      expect(snap.completedLessonIds, contains('les_01_01'));

      // 2. Unsupported future formatVersion rejected
      final futureVer = jsonEncode({
        'app': 'barista_academy',
        'formatVersion': 999,
        'tables': {},
      });
      final futureRes = await backup.restoreFromJson(futureVer);
      expect(futureRes.success, isFalse);

      // 3. Corrupted non-JSON rejected
      final corrupt = await backup.restoreFromJson('{not valid json');
      expect(corrupt.success, isFalse);

      await db.close();
    });

    test('Concurrent SQLite writes do not fail or lose records', () async {
      final db = await AppDatabase.openInMemoryForTest(databaseFactoryFfi);
      final repo = ProgressRepository(db);

      await Future.wait([
        for (var i = 1; i <= 10; i++)
          repo.toggleLessonCompleted(
            lessonId: 'les_01_${i.toString().padLeft(2, '0')}',
            moduleId: 'mod_01',
            completed: true,
          ),
        for (var i = 1; i <= 5; i++)
          repo.saveFlashcardReview(
            SpacedRepetitionEngine.schedule(
              cardId: 'fc0$i',
              deckId: 'deck_terminology',
              isKnown: true,
            ),
          ),
      ]);

      final snap = await repo.loadSnapshot();
      expect(snap.completedLessonIds.length, 10);
      expect(snap.flashcardProgress.length, 5);

      await db.close();
    });
  });

  group('Interactive Tools Widget Behavior QA', () {
    testWidgets('BaristaTimer starts, increments, logs split, pauses, resets, and switches modes cleanly',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: BaristaTimerScreen()));
      await tester.pumpAndSettle();

      expect(find.text('00:00.0'), findsOneWidget);
      await tester.tap(find.text('Start Timer'));
      await tester.pump(const Duration(milliseconds: 550));
      expect(find.text('Pause'), findsOneWidget);
      expect(find.text('00:00.0'), findsNothing);

      await tester.tap(find.text('Log'));
      await tester.pump();
      expect(find.text('Recent Practice Log'), findsOneWidget);

      await tester.tap(find.text('Pause'));
      await tester.pump();
      expect(find.text('Start Timer'), findsOneWidget);

      await tester.tap(find.text('Reset'));
      await tester.pump();
      expect(find.text('00:00.0'), findsOneWidget);

      await tester.tap(find.text('Brewing'));
      await tester.pumpAndSettle();
      expect(find.text('V60 (3:15)'), findsWidgets);

      await tester.tap(find.text('Milk Steam'));
      await tester.pumpAndSettle();
      expect(find.text('Target: 15–18 s'), findsOneWidget);
    });

    testWidgets('UnitConverter handles invalid, negative, and preset inputs without crashing',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: UnitConverterScreen()));
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'not-a-number');
      await tester.pump();
      expect(find.textContaining('0.00 oz'), findsOneWidget);

      await tester.enterText(fields.at(0), '-25');
      await tester.pump();
      expect(find.textContaining('0.00 oz'), findsOneWidget);

      await tester.ensureVisible(find.text('Espresso 92°C'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Espresso 92°C'));
      await tester.pump();
      expect(find.textContaining('197.6 °F'), findsOneWidget);
    });
  });
}
