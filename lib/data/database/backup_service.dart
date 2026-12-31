import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/progress_models.dart';
import 'app_database.dart';

class BackupRestoreResult {
  const BackupRestoreResult({
    required this.success,
    required this.message,
    this.restoredSettings,
    this.filePath,
  });

  final bool success;
  final String message;
  final AppSettings? restoredSettings;
  final String? filePath;
}

/// Offline backup & restore service allowing users to transfer all learning
/// progress, notes, bookmarks, flashcards, and quiz history across devices.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const int backupFormatVersion = 1;
  static const int maxBackupBytes = 5 * 1024 * 1024; // 5 MB safety cap
  static const Map<String, Set<String>> _tableColumns = {
    'completed_lessons': {'lesson_id', 'module_id', 'completed_at'},
    'recent_lessons': {'lesson_id', 'module_id', 'visited_at'},
    'quiz_attempts': {
      'id',
      'category_id',
      'category_name',
      'mode',
      'difficulty',
      'total_questions',
      'correct_count',
      'incorrect_count',
      'skipped_count',
      'score_percent',
      'duration_seconds',
      'passed',
      'completed_at',
      'category_breakdown_json',
    },
    'question_performance': {
      'question_id',
      'attempts',
      'correct_count',
      'wrong_count',
      'last_was_correct',
      'last_attempted_at',
    },
    'flashcard_progress': {
      'card_id',
      'deck_id',
      'status',
      'repetitions',
      'ease_factor',
      'interval_days',
      'next_review_at',
      'updated_at',
    },
    'bookmarks': {'item_id', 'item_type', 'title', 'subtitle', 'created_at'},
    'lesson_notes': {'lesson_id', 'note_text', 'updated_at'},
    'study_activity': {'activity_date', 'events_count'},
    'unlocked_achievements': {'achievement_id', 'unlocked_at'},
    'recent_searches': {'query', 'searched_at'},
  };
  static List<String> get _tables => _tableColumns.keys.toList();

  /// Exports complete local database & settings into a formatted JSON string.
  Future<String> exportToJson(AppSettings settings) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final webRaw = prefs.getString('barista_academy_web_db_v1');
      final payload = {
        'app': 'barista_academy',
        'formatVersion': backupFormatVersion,
        'schemaVersion': AppDatabase.schemaVersion,
        'exportedAt': DateTime.now().toIso8601String(),
        'settings': settings.toJson(),
        'webData': webRaw != null ? jsonDecode(webRaw) : {},
        'tables': <String, dynamic>{},
      };
      return const JsonEncoder.withIndent('  ').convert(payload);
    }
    final db = await _db.database;
    final tablesDump = <String, List<Map<String, dynamic>>>{};

    for (final table in _tables) {
      final rows = await db.query(table);
      tablesDump[table] = rows;
    }

    final payload = {
      'app': 'barista_academy',
      'formatVersion': backupFormatVersion,
      'schemaVersion': AppDatabase.schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'tables': tablesDump,
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Writes the backup JSON locally into the device's app documents directory.
  Future<BackupRestoreResult> exportToLocalFile(AppSettings settings) async {
    if (kIsWeb) {
      return const BackupRestoreResult(
        success: false,
        message: 'On web preview, use "Copy JSON" to save your portable backup.',
      );
    }
    try {
      final jsonStr = await exportToJson(settings);
      final dir = await getApplicationDocumentsDirectory();
      final ts = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .split('.')
          .first;
      final file = File(p.join(dir.path, 'barista_academy_backup_$ts.json'));
      await file.writeAsString(jsonStr, flush: true);
      return BackupRestoreResult(
        success: true,
        message: 'Backup saved offline to ${file.path}',
        filePath: file.path,
      );
    } catch (e) {
      return BackupRestoreResult(
        success: false,
        message: 'Could not save backup file: $e',
      );
    }
  }

  /// Lists previously saved offline backup files in the app documents folder.
  Future<List<File>> listLocalBackups() async {
    if (kIsWeb) return [];
    try {
      final dir = await getApplicationDocumentsDirectory();
      if (!await dir.exists()) return [];
      final files = dir
          .listSync()
          .whereType<File>()
          .where((f) => p.basename(f.path).startsWith('barista_academy_backup_'))
          .toList()
        ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
      return files;
    } catch (_) {
      return [];
    }
  }

  /// Validates and restores a backup JSON payload atomically into SQLite.
  Future<BackupRestoreResult> restoreFromJson(String jsonString) async {
    try {
      if (jsonString.length > maxBackupBytes) {
        return const BackupRestoreResult(
          success: false,
          message: 'Backup payload exceeds the 5 MB safety limit.',
        );
      }
      final decoded = jsonDecode(jsonString);
      if (decoded is! Map<String, dynamic>) {
        return const BackupRestoreResult(
          success: false,
          message: 'Invalid backup format: expected JSON object.',
        );
      }
      if (decoded['app'] != 'barista_academy') {
        return const BackupRestoreResult(
          success: false,
          message: 'This file is not a valid Barista Academy backup.',
        );
      }
      final formatVer = decoded['formatVersion'];
      if (formatVer is! int ||
          formatVer < 1 ||
          formatVer > backupFormatVersion) {
        return const BackupRestoreResult(
          success: false,
          message: 'Unsupported backup format version.',
        );
      }
      final tables = decoded['tables'];
      if (tables is! Map<String, dynamic>) {
        return const BackupRestoreResult(
          success: false,
          message: 'Backup payload is missing table data.',
        );
      }

      if (kIsWeb) {
        if (decoded['webData'] is Map<String, dynamic>) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(
            'barista_academy_web_db_v1',
            jsonEncode(decoded['webData']),
          );
        }
      } else {
        final db = await _db.database;
        await db.transaction((txn) async {
          for (final table in _tables) {
            await txn.delete(table);
            final allowedCols = _tableColumns[table]!;
            final rows = tables[table];
            if (rows is List) {
              for (final row in rows) {
                if (row is Map<String, dynamic>) {
                  final sanitized = <String, Object?>{};
                  for (final entry in row.entries) {
                    if (allowedCols.contains(entry.key) &&
                        (entry.value == null ||
                            entry.value is String ||
                            entry.value is num)) {
                      sanitized[entry.key] = entry.value;
                    }
                  }
                  if (sanitized.isNotEmpty) {
                    await txn.insert(
                      table,
                      sanitized,
                      conflictAlgorithm: ConflictAlgorithm.replace,
                    );
                  }
                }
              }
            }
          }
        });
      }

      AppSettings? restoredSettings;
      if (decoded['settings'] is Map<String, dynamic>) {
        restoredSettings =
            AppSettings.fromJson(decoded['settings'] as Map<String, dynamic>);
      }

      return BackupRestoreResult(
        success: true,
        message: 'Learning progress, bookmarks, notes, and quiz history restored successfully.',
        restoredSettings: restoredSettings,
      );
    } catch (e) {
      return BackupRestoreResult(
        success: false,
        message: 'Restore failed: $e',
      );
    }
  }
}
