import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/flashcard_models.dart';
import '../models/learning_models.dart';
import '../models/progress_models.dart';
import '../models/quiz_models.dart';

/// Persists all user progress, bookmarks, notes, quizzes, flashcards, streaks,
/// and unlocked achievements locally in SQLite (Android/Desktop) or local
/// browser storage (Web preview) with zero cloud dependency.
class ProgressRepository {
  ProgressRepository(this._db);

  final AppDatabase _db;
  static const _webStoreKey = 'barista_academy_web_db_v1';

  Future<Map<String, dynamic>> _loadWebStore() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_webStoreKey);
    if (raw == null || raw.isEmpty) {
      return {
        'completed': <String>[],
        'recent': <String>[],
        'attempts': <Map<String, dynamic>>[],
        'weak': <String>[],
        'flashcards': <String, dynamic>{},
        'bookmarks': <Map<String, dynamic>>[],
        'notes': <String, dynamic>{},
        'activityDates': <String>[],
        'achievements': <String>[],
        'searches': <String>[],
      };
    }
    return Map<String, dynamic>.from(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> _saveWebStore(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webStoreKey, jsonEncode(data));
  }

  String _todayKey([DateTime? now]) {
    final dt = now ?? DateTime.now();
    return '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  Future<void> _recordActivityToday([DateTime? now]) async {
    final key = _todayKey(now);
    if (kIsWeb) {
      final store = await _loadWebStore();
      final dates = (store['activityDates'] as List<dynamic>? ?? [])
          .cast<String>()
          .toSet()
        ..add(key);
      store['activityDates'] = dates.toList();
      await _saveWebStore(store);
      return;
    }
    final db = await _db.database;
    await db.rawInsert(
      '''
      INSERT INTO study_activity (activity_date, events_count)
      VALUES (?, 1)
      ON CONFLICT(activity_date) DO UPDATE SET events_count = events_count + 1
      ''',
      [key],
    );
  }

  Future<Set<String>> getCompletedLessonIds() async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      return (store['completed'] as List<dynamic>? ?? [])
          .cast<String>()
          .toSet();
    }
    final db = await _db.database;
    final rows = await db.query('completed_lessons', columns: ['lesson_id']);
    return rows.map((r) => r['lesson_id'] as String).toSet();
  }

  Future<void> toggleLessonCompleted({
    required String lessonId,
    required String moduleId,
    required bool completed,
  }) async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      final set = (store['completed'] as List<dynamic>? ?? [])
          .cast<String>()
          .toSet();
      if (completed) {
        set.add(lessonId);
      } else {
        set.remove(lessonId);
      }
      store['completed'] = set.toList();
      await _saveWebStore(store);
      if (completed) await _recordActivityToday();
      return;
    }
    final db = await _db.database;
    if (completed) {
      await db.insert(
        'completed_lessons',
        {
          'lesson_id': lessonId,
          'module_id': moduleId,
          'completed_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _recordActivityToday();
    } else {
      await db.delete(
        'completed_lessons',
        where: 'lesson_id = ?',
        whereArgs: [lessonId],
      );
    }
  }

  Future<void> markLessonVisited({
    required String lessonId,
    required String moduleId,
  }) async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      final list = (store['recent'] as List<dynamic>? ?? []).cast<String>().toList();
      list.remove(lessonId);
      list.insert(0, lessonId);
      store['recent'] = list.take(10).toList();
      await _saveWebStore(store);
      await _recordActivityToday();
      return;
    }
    final db = await _db.database;
    await db.insert(
      'recent_lessons',
      {
        'lesson_id': lessonId,
        'module_id': moduleId,
        'visited_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _recordActivityToday();
  }

  Future<List<String>> getRecentLessonIds({int limit = 6}) async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      return (store['recent'] as List<dynamic>? ?? [])
          .cast<String>()
          .take(limit)
          .toList();
    }
    final db = await _db.database;
    final rows = await db.query(
      'recent_lessons',
      orderBy: 'visited_at DESC',
      limit: limit,
    );
    return rows.map((r) => r['lesson_id'] as String).toList();
  }

  Future<int> saveQuizAttempt(
    QuizAttemptRecord attempt,
    Map<String, bool> perQuestionCorrectness,
  ) async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      final list = (store['attempts'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>()
          .toList();
      list.insert(0, attempt.toDbMap());
      store['attempts'] = list.take(50).toList();

      final weak = (store['weak'] as List<dynamic>? ?? []).cast<String>().toSet();
      for (final e in perQuestionCorrectness.entries) {
        if (e.value) {
          weak.remove(e.key);
        } else {
          weak.add(e.key);
        }
      }
      store['weak'] = weak.toList();
      await _saveWebStore(store);
      await _recordActivityToday();
      return list.length;
    }
    final db = await _db.database;
    final nowIso = DateTime.now().toIso8601String();
    final todayKey = _todayKey();

    final id = await db.transaction<int>((txn) async {
      final attemptId = await txn.insert('quiz_attempts', attempt.toDbMap());

      for (final entry in perQuestionCorrectness.entries) {
        final qid = entry.key;
        final isCorrect = entry.value;
        final existing = await txn.query(
          'question_performance',
          where: 'question_id = ?',
          whereArgs: [qid],
        );
        if (existing.isEmpty) {
          await txn.insert('question_performance', {
            'question_id': qid,
            'attempts': 1,
            'correct_count': isCorrect ? 1 : 0,
            'wrong_count': isCorrect ? 0 : 1,
            'last_was_correct': isCorrect ? 1 : 0,
            'last_attempted_at': nowIso,
          });
        } else {
          final row = existing.first;
          await txn.update(
            'question_performance',
            {
              'attempts': (row['attempts'] as int? ?? 0) + 1,
              'correct_count':
                  (row['correct_count'] as int? ?? 0) + (isCorrect ? 1 : 0),
              'wrong_count':
                  (row['wrong_count'] as int? ?? 0) + (isCorrect ? 0 : 1),
              'last_was_correct': isCorrect ? 1 : 0,
              'last_attempted_at': nowIso,
            },
            where: 'question_id = ?',
            whereArgs: [qid],
          );
        }
      }

      await txn.rawInsert(
        '''
        INSERT INTO study_activity (activity_date, events_count)
        VALUES (?, 1)
        ON CONFLICT(activity_date) DO UPDATE SET events_count = events_count + 1
        ''',
        [todayKey],
      );
      return attemptId;
    });
    return id;
  }

  Future<List<QuizAttemptRecord>> getQuizAttempts({int limit = 50}) async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      return (store['attempts'] as List<dynamic>? ?? [])
          .take(limit)
          .map((e) => QuizAttemptRecord.fromDbMap(
              Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final db = await _db.database;
    final rows = await db.query(
      'quiz_attempts',
      orderBy: 'completed_at DESC',
      limit: limit,
    );
    return rows.map(QuizAttemptRecord.fromDbMap).toList();
  }

  Future<Set<String>> getWeakQuestionIds() async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      return (store['weak'] as List<dynamic>? ?? []).cast<String>().toSet();
    }
    final db = await _db.database;
    final rows = await db.query(
      'question_performance',
      where: 'last_was_correct = 0 OR wrong_count > correct_count',
    );
    return rows.map((r) => r['question_id'] as String).toSet();
  }

  Future<Map<String, FlashcardProgress>> getFlashcardProgressMap() async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      final map = Map<String, dynamic>.from(
          store['flashcards'] as Map<String, dynamic>? ?? {});
      return map.map(
        (k, v) => MapEntry(
          k,
          FlashcardProgress.fromDbMap(Map<String, dynamic>.from(v as Map)),
        ),
      );
    }
    final db = await _db.database;
    final rows = await db.query('flashcard_progress');
    return {
      for (final row in rows)
        row['card_id'] as String: FlashcardProgress.fromDbMap(row),
    };
  }

  Future<void> saveFlashcardReview(FlashcardProgress progress) async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      final map = Map<String, dynamic>.from(
          store['flashcards'] as Map<String, dynamic>? ?? {});
      map[progress.cardId] = progress.toDbMap();
      store['flashcards'] = map;
      await _saveWebStore(store);
      await _recordActivityToday();
      return;
    }
    final db = await _db.database;
    await db.insert(
      'flashcard_progress',
      progress.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _recordActivityToday();
  }

  Future<List<BookmarkItem>> getBookmarks() async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      return (store['bookmarks'] as List<dynamic>? ?? [])
          .map((e) =>
              BookmarkItem.fromDbMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final db = await _db.database;
    final rows = await db.query('bookmarks', orderBy: 'created_at DESC');
    return rows.map(BookmarkItem.fromDbMap).toList();
  }

  Future<bool> toggleBookmark(BookmarkItem item) async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      final list = (store['bookmarks'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final idx = list.indexWhere(
        (b) => b['item_id'] == item.itemId && b['item_type'] == item.itemType,
      );
      if (idx == -1) {
        list.insert(0, item.toDbMap());
        store['bookmarks'] = list;
        await _saveWebStore(store);
        return true;
      } else {
        list.removeAt(idx);
        store['bookmarks'] = list;
        await _saveWebStore(store);
        return false;
      }
    }
    final db = await _db.database;
    final existing = await db.query(
      'bookmarks',
      where: 'item_id = ? AND item_type = ?',
      whereArgs: [item.itemId, item.itemType],
    );
    if (existing.isEmpty) {
      await db.insert('bookmarks', item.toDbMap());
      return true;
    } else {
      await db.delete(
        'bookmarks',
        where: 'item_id = ? AND item_type = ?',
        whereArgs: [item.itemId, item.itemType],
      );
      return false;
    }
  }

  Future<String> getLessonNote(String lessonId) async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      final notes = Map<String, dynamic>.from(
          store['notes'] as Map<String, dynamic>? ?? {});
      return notes[lessonId] as String? ?? '';
    }
    final db = await _db.database;
    final rows = await db.query(
      'lesson_notes',
      where: 'lesson_id = ?',
      whereArgs: [lessonId],
    );
    if (rows.isEmpty) return '';
    return rows.first['note_text'] as String? ?? '';
  }

  Future<void> saveLessonNote(String lessonId, String text) async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      final notes = Map<String, dynamic>.from(
          store['notes'] as Map<String, dynamic>? ?? {});
      if (text.trim().isEmpty) {
        notes.remove(lessonId);
      } else {
        notes[lessonId] = text;
      }
      store['notes'] = notes;
      await _saveWebStore(store);
      return;
    }
    final db = await _db.database;
    if (text.trim().isEmpty) {
      await db.delete(
        'lesson_notes',
        where: 'lesson_id = ?',
        whereArgs: [lessonId],
      );
      return;
    }
    await db.insert(
      'lesson_notes',
      {
        'lesson_id': lessonId,
        'note_text': text,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> computeStreakDays([DateTime? now]) async {
    Set<String> dates;
    if (kIsWeb) {
      final store = await _loadWebStore();
      dates = (store['activityDates'] as List<dynamic>? ?? [])
          .cast<String>()
          .toSet();
    } else {
      final db = await _db.database;
      final rows = await db.query(
        'study_activity',
        orderBy: 'activity_date DESC',
      );
      dates = rows.map((r) => r['activity_date'] as String).toSet();
    }
    if (dates.isEmpty) return 0;

    var cursor = now ?? DateTime.now();
    if (!dates.contains(_todayKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!dates.contains(_todayKey(cursor))) return 0;
    }

    var streak = 0;
    while (dates.contains(_todayKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Future<void> addRecentSearch(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    if (kIsWeb) {
      final store = await _loadWebStore();
      final list =
          (store['searches'] as List<dynamic>? ?? []).cast<String>().toList();
      list.remove(q);
      list.insert(0, q);
      store['searches'] = list.take(10).toList();
      await _saveWebStore(store);
      return;
    }
    final db = await _db.database;
    await db.insert(
      'recent_searches',
      {'query': q, 'searched_at': DateTime.now().toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<String>> getRecentSearches({int limit = 10}) async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      return (store['searches'] as List<dynamic>? ?? [])
          .cast<String>()
          .take(limit)
          .toList();
    }
    final db = await _db.database;
    final rows = await db.query(
      'recent_searches',
      orderBy: 'searched_at DESC',
      limit: limit,
    );
    return rows.map((r) => r['query'] as String).toList();
  }

  Future<void> clearRecentSearches() async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      store['searches'] = <String>[];
      await _saveWebStore(store);
      return;
    }
    final db = await _db.database;
    await db.delete('recent_searches');
  }

  Future<Set<String>> getUnlockedAchievementIds() async {
    if (kIsWeb) {
      final store = await _loadWebStore();
      return (store['achievements'] as List<dynamic>? ?? [])
          .cast<String>()
          .toSet();
    }
    final db = await _db.database;
    final rows =
        await db.query('unlocked_achievements', columns: ['achievement_id']);
    return rows.map((r) => r['achievement_id'] as String).toSet();
  }

  Future<List<String>> evaluateAndUnlockAchievements(
    List<AcademyModule> modules,
  ) async {
    final completed = await getCompletedLessonIds();
    final attempts = await getQuizAttempts(limit: 100);
    final flashcards = await getFlashcardProgressMap();
    final existing = await getUnlockedAchievementIds();

    bool moduleDone(String modId) {
      final mod = modules.where((m) => m.id == modId).firstOrNull;
      if (mod == null || mod.lessons.isEmpty) return false;
      return mod.lessons.every((l) => completed.contains(l.id));
    }

    final shouldUnlock = <String>[];
    if (completed.isNotEmpty) shouldUnlock.add('ach_coffee_beginner');
    if (completed.length >= 5) shouldUnlock.add('ach_coffee_explorer');
    if (moduleDone('mod_05')) shouldUnlock.add('ach_espresso_apprentice');
    if (attempts.any((a) =>
        a.scorePercent >= 80 &&
        (a.categoryId == 'espresso' ||
            a.categoryId == 'beginner_barista' ||
            a.categoryId == 'intermediate_barista'))) {
      shouldUnlock.add('ach_espresso_expert');
    }
    if (moduleDone('mod_07')) shouldUnlock.add('ach_milk_master');
    if (moduleDone('mod_08')) shouldUnlock.add('ach_latte_artist');
    if (moduleDone('mod_10') || flashcards.length >= 15) {
      shouldUnlock.add('ach_brewing_specialist');
    }
    if (completed.length >= 15 &&
        attempts.where((a) => a.scorePercent >= 80).length >= 3) {
      shouldUnlock.add('ach_professional_barista');
    }

    final newlyUnlocked =
        shouldUnlock.where((id) => !existing.contains(id)).toList();
    if (newlyUnlocked.isEmpty) return [];

    if (kIsWeb) {
      final store = await _loadWebStore();
      final merged = {...existing, ...newlyUnlocked}.toList();
      store['achievements'] = merged;
      await _saveWebStore(store);
      return newlyUnlocked;
    }

    final db = await _db.database;
    final nowIso = DateTime.now().toIso8601String();
    for (final id in newlyUnlocked) {
      await db.insert(
        'unlocked_achievements',
        {'achievement_id': id, 'unlocked_at': nowIso},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    return newlyUnlocked;
  }

  Future<ProgressSnapshot> loadSnapshot() async {
    final completed = await getCompletedLessonIds();
    final recent = await getRecentLessonIds();
    final attempts = await getQuizAttempts();
    final weak = await getWeakQuestionIds();
    final flashcards = await getFlashcardProgressMap();
    final bookmarks = await getBookmarks();
    final unlocked = await getUnlockedAchievementIds();
    final streak = await computeStreakDays();
    final searches = await getRecentSearches();

    return ProgressSnapshot(
      completedLessonIds: completed,
      recentLessonIds: recent,
      quizAttempts: attempts,
      weakQuestionIds: weak,
      flashcardProgress: flashcards,
      bookmarks: bookmarks,
      unlockedAchievements: unlocked,
      streakDays: streak,
      recentSearches: searches,
    );
  }

  Future<void> resetAllProgress() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_webStoreKey);
      return;
    }
    await _db.clearAllData();
  }
}
