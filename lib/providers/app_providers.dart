import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/ai/barista_ai_engine.dart';
import '../core/utils/haptic_service.dart';
import '../data/database/app_database.dart';
import '../data/database/backup_service.dart';
import '../data/models/flashcard_models.dart';
import '../data/models/learning_models.dart';
import '../data/models/progress_models.dart';
import '../data/models/quiz_models.dart';
import '../data/models/recipe_models.dart';
import '../data/repositories/content_repository.dart';
import '../data/repositories/progress_repository.dart';

// Core Services
final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase.instance);

final contentRepositoryProvider =
    Provider<ContentRepository>((ref) => ContentRepository());

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => ProgressRepository(ref.watch(appDatabaseProvider)),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(appDatabaseProvider)),
);

final baristaAiEngineProvider = Provider<OfflineBaristaAiEngine>(
  (ref) => OfflineBaristaAiEngine(ref.watch(contentRepositoryProvider)),
);

// Content FutureProviders (100% offline JSON)
final modulesProvider = FutureProvider<List<AcademyModule>>(
  (ref) => ref.watch(contentRepositoryProvider).getModules(),
);

final recipesProvider = FutureProvider<List<CoffeeRecipe>>(
  (ref) => ref.watch(contentRepositoryProvider).getRecipes(),
);

final equipmentProvider = FutureProvider<List<EquipmentItem>>(
  (ref) => ref.watch(contentRepositoryProvider).getEquipment(),
);

final latteArtProvider = FutureProvider<List<LatteArtPattern>>(
  (ref) => ref.watch(contentRepositoryProvider).getLatteArt(),
);

final brewingMethodsProvider = FutureProvider<List<BrewingMethodItem>>(
  (ref) => ref.watch(contentRepositoryProvider).getBrewingMethods(),
);

final quizCategoriesProvider = FutureProvider<List<QuizCategoryMeta>>(
  (ref) => ref.watch(contentRepositoryProvider).getQuizCategories(),
);

final quizQuestionsProvider = FutureProvider<List<QuizQuestion>>(
  (ref) => ref.watch(contentRepositoryProvider).getQuestions(),
);

final flashcardDecksProvider = FutureProvider<List<FlashcardDeck>>(
  (ref) => ref.watch(contentRepositoryProvider).getFlashcardDecks(),
);

final flashcardsProvider = FutureProvider<List<FlashcardItem>>(
  (ref) => ref.watch(contentRepositoryProvider).getFlashcards(),
);

final troubleshootingProvider = FutureProvider<List<TroubleshootingGuide>>(
  (ref) => ref.watch(contentRepositoryProvider).getTroubleshootingGuides(),
);

final dailyContentProvider = FutureProvider<DailyContentBundle>(
  (ref) => ref.watch(contentRepositoryProvider).getDailyContent(),
);

// Settings StateNotifier backed by SharedPreferences
class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings()) {
    _load();
  }

  static const _prefsKey = 'barista_academy_settings_v1';
  bool _loaded = false;
  bool get isLoaded => _loaded;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null && raw.isNotEmpty && mounted) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        state = AppSettings.fromJson(decoded);
      }
      HapticService.enabled = state.hapticsEnabled;
    } catch (_) {
      // Fallback cleanly to defaults if SharedPreferences unavailable
    } finally {
      _loaded = true;
    }
  }

  Future<void> _persist(AppSettings updated) async {
    if (!mounted) return;
    state = updated;
    HapticService.enabled = updated.hapticsEnabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(updated.toJson()));
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) => _persist(
        state.copyWith(
          themeMode: mode == ThemeMode.dark ? ThemeMode.dark : ThemeMode.light,
        ),
      );

  Future<void> setDarkMode(bool isDark) =>
      setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);

  Future<void> setLanguage(String code) =>
      _persist(state.copyWith(languageCode: code));

  Future<void> setHaptics(bool enabled) =>
      _persist(state.copyWith(hapticsEnabled: enabled));

  Future<void> setAnimations(bool enabled) =>
      _persist(state.copyWith(animationsEnabled: enabled));

  Future<void> setSoundEffects(bool enabled) =>
      _persist(state.copyWith(soundEffectsEnabled: enabled));

  Future<void> setNotifications(bool enabled) =>
      _persist(state.copyWith(notificationsEnabled: enabled));

  Future<void> setFontScale(double scale) =>
      _persist(state.copyWith(fontScale: scale));

  Future<void> setOnboardingCompleted(bool done) =>
      _persist(state.copyWith(onboardingCompleted: done));

  Future<void> replaceAll(AppSettings restored) => _persist(restored);
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});

// Progress StateNotifier backed by SQLite
class ProgressNotifier extends StateNotifier<ProgressSnapshot> {
  ProgressNotifier(this._repo, this._content) : super(ProgressSnapshot.empty) {
    refresh();
  }

  final ProgressRepository _repo;
  final ContentRepository _content;

  Future<void> refresh() async {
    try {
      final snap = await _repo.loadSnapshot();
      if (mounted) state = snap;
    } catch (_) {}
  }

  Future<List<String>> toggleLessonCompleted(
    String lessonId,
    String moduleId,
  ) async {
    final nowDone = !state.completedLessonIds.contains(lessonId);
    await _repo.toggleLessonCompleted(
      lessonId: lessonId,
      moduleId: moduleId,
      completed: nowDone,
    );
    final modules = await _content.getModules();
    final newlyUnlocked = await _repo.evaluateAndUnlockAchievements(modules);
    await refresh();
    return newlyUnlocked;
  }

  Future<void> markLessonVisited(String lessonId, String moduleId) async {
    await _repo.markLessonVisited(lessonId: lessonId, moduleId: moduleId);
    await refresh();
  }

  Future<List<String>> recordQuizResult(
    QuizAttemptRecord attempt,
    Map<String, bool> perQuestionCorrectness,
  ) async {
    await _repo.saveQuizAttempt(attempt, perQuestionCorrectness);
    final modules = await _content.getModules();
    final newlyUnlocked = await _repo.evaluateAndUnlockAchievements(modules);
    await refresh();
    return newlyUnlocked;
  }

  Future<List<String>> reviewFlashcard({
    required String cardId,
    required String deckId,
    required bool isKnown,
  }) async {
    final prev = state.flashcardProgress[cardId] as FlashcardProgress?;
    final updated = SpacedRepetitionEngine.schedule(
      cardId: cardId,
      deckId: deckId,
      previous: prev,
      isKnown: isKnown,
    );
    await _repo.saveFlashcardReview(updated);
    final modules = await _content.getModules();
    final newlyUnlocked = await _repo.evaluateAndUnlockAchievements(modules);
    await refresh();
    return newlyUnlocked;
  }

  Future<bool> toggleBookmark({
    required String itemId,
    required String itemType,
    required String title,
    required String subtitle,
  }) async {
    final added = await _repo.toggleBookmark(
      BookmarkItem(
        itemId: itemId,
        itemType: itemType,
        title: title,
        subtitle: subtitle,
        createdAt: DateTime.now(),
      ),
    );
    await refresh();
    return added;
  }

  bool isBookmarked(String itemId, String itemType) {
    return state.bookmarks
        .any((b) => b.itemId == itemId && b.itemType == itemType);
  }

  Future<String> getNote(String lessonId) => _repo.getLessonNote(lessonId);

  Future<void> saveNote(String lessonId, String text) =>
      _repo.saveLessonNote(lessonId, text);

  Future<void> addSearch(String query) async {
    await _repo.addRecentSearch(query);
    await refresh();
  }

  Future<void> clearSearches() async {
    await _repo.clearRecentSearches();
    await refresh();
  }

  Future<void> resetAll() async {
    await _repo.resetAllProgress();
    await refresh();
  }
}

final progressProvider =
    StateNotifierProvider<ProgressNotifier, ProgressSnapshot>((ref) {
  return ProgressNotifier(
    ref.watch(progressRepositoryProvider),
    ref.watch(contentRepositoryProvider),
  );
});
