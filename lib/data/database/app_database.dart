import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Offline SQLite database with schema versioning & migration support.
class AppDatabase {
  AppDatabase._({Database? customDb}) : _db = customDb;

  static const int schemaVersion = 1;
  static const String databaseName = 'barista_academy.db';

  static AppDatabase? _instance;
  Database? _db;

  static AppDatabase get instance {
    _instance ??= AppDatabase._();
    return _instance!;
  }

  /// Allows automated tests to inject an isolated in-memory SQLite database.
  static Future<AppDatabase> openInMemoryForTest(DatabaseFactory factory) async {
    final db = await factory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
    return AppDatabase._(customDb: db);
  }

  /// Exposes schema creation and wrapping for real disk restart QA tests.
  static Future<void> createSchemaForTest(Database db, int version) =>
      _onCreate(db, version);

  static AppDatabase wrapForTest(Database db) => AppDatabase._(customDb: db);

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    final dbDir = await getDatabasesPath();
    final path = p.join(dbDir, databaseName);
    _db = await openDatabase(
      path,
      version: schemaVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return _db!;
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE completed_lessons (
        lesson_id TEXT PRIMARY KEY,
        module_id TEXT NOT NULL,
        completed_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE recent_lessons (
        lesson_id TEXT PRIMARY KEY,
        module_id TEXT NOT NULL,
        visited_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE quiz_attempts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id TEXT NOT NULL,
        category_name TEXT NOT NULL,
        mode TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        total_questions INTEGER NOT NULL,
        correct_count INTEGER NOT NULL,
        incorrect_count INTEGER NOT NULL,
        skipped_count INTEGER NOT NULL,
        score_percent REAL NOT NULL,
        duration_seconds INTEGER NOT NULL,
        passed INTEGER NOT NULL,
        completed_at TEXT NOT NULL,
        category_breakdown_json TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE question_performance (
        question_id TEXT PRIMARY KEY,
        attempts INTEGER NOT NULL,
        correct_count INTEGER NOT NULL,
        wrong_count INTEGER NOT NULL,
        last_was_correct INTEGER NOT NULL,
        last_attempted_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE flashcard_progress (
        card_id TEXT PRIMARY KEY,
        deck_id TEXT NOT NULL,
        status TEXT NOT NULL,
        repetitions INTEGER NOT NULL,
        ease_factor REAL NOT NULL,
        interval_days INTEGER NOT NULL,
        next_review_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bookmarks (
        item_id TEXT NOT NULL,
        item_type TEXT NOT NULL,
        title TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        created_at TEXT NOT NULL,
        PRIMARY KEY (item_id, item_type)
      )
    ''');

    await db.execute('''
      CREATE TABLE lesson_notes (
        lesson_id TEXT PRIMARY KEY,
        note_text TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE study_activity (
        activity_date TEXT PRIMARY KEY,
        events_count INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE unlocked_achievements (
        achievement_id TEXT PRIMARY KEY,
        unlocked_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE recent_searches (
        query TEXT PRIMARY KEY,
        searched_at TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Future schema migrations hook cleanly here by version increment.
  }

  Future<void> clearAllData() async {
    final db = await database;
    const tables = [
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
    await db.transaction((txn) async {
      for (final table in tables) {
        await txn.delete(table);
      }
    });
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }
}
