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
  static const List<String> _tables = [
    'completed_lessons',
    'recent_lessons',
    'quiz_attempts',
    'question_performance',
    'flashcard_progress',
    'bookmarks',
    'lesson_notes',
    'study_activity',
    'unlocked_achievements',
    'recent_searches',
  ];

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
            final rows = tables[table];
            if (rows is List) {
              for (final row in rows) {
                if (row is Map<String, dynamic>) {
                  await txn.insert(
                    table,
                    row,
                    conflictAlgorithm: ConflictAlgorithm.replace,
                  );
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
