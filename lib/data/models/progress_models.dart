import 'package:flutter/material.dart';

class BookmarkItem {
  const BookmarkItem({
    required this.itemId,
    required this.itemType, // lesson, recipe, equipment, question
    required this.title,
    required this.subtitle,
    required this.createdAt,
  });

  final String itemId;
  final String itemType;
  final String title;
  final String subtitle;
  final DateTime createdAt;

  Map<String, dynamic> toDbMap() => {
        'item_id': itemId,
        'item_type': itemType,
        'title': title,
        'subtitle': subtitle,
        'created_at': createdAt.toIso8601String(),
      };

  factory BookmarkItem.fromDbMap(Map<String, dynamic> map) => BookmarkItem(
        itemId: map['item_id'] as String,
        itemType: map['item_type'] as String? ?? 'lesson',
        title: map['title'] as String? ?? '',
        subtitle: map['subtitle'] as String? ?? '',
        createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
            DateTime.now(),
      );
}

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.light,
    this.languageCode = 'en',
    this.hapticsEnabled = true,
    this.animationsEnabled = true,
    this.soundEffectsEnabled = true,
    this.notificationsEnabled = false,
    this.fontScale = 1.0,
    this.onboardingCompleted = false,
  });

  final ThemeMode themeMode;
  final String languageCode;
  final bool hapticsEnabled;
  final bool animationsEnabled;
  final bool soundEffectsEnabled;
  final bool notificationsEnabled;
  final double fontScale;
  final bool onboardingCompleted;

  bool get isDarkMode => themeMode == ThemeMode.dark;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? languageCode,
    bool? hapticsEnabled,
    bool? animationsEnabled,
    bool? soundEffectsEnabled,
    bool? notificationsEnabled,
    double? fontScale,
    bool? onboardingCompleted,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        languageCode: languageCode ?? this.languageCode,
        hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
        animationsEnabled: animationsEnabled ?? this.animationsEnabled,
        soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        fontScale: fontScale ?? this.fontScale,
        onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      );

  Map<String, dynamic> toJson() => {
        'themeMode': isDarkMode ? 'dark' : 'light',
        'languageCode': languageCode,
        'hapticsEnabled': hapticsEnabled,
        'animationsEnabled': animationsEnabled,
        'soundEffectsEnabled': soundEffectsEnabled,
        'notificationsEnabled': notificationsEnabled,
        'fontScale': fontScale,
        'onboardingCompleted': onboardingCompleted,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final modeStr = json['themeMode'] as String? ?? 'light';
    final mode = modeStr == 'dark' ? ThemeMode.dark : ThemeMode.light;
    return AppSettings(
      themeMode: mode,
      languageCode: json['languageCode'] as String? ?? 'en',
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      animationsEnabled: json['animationsEnabled'] as bool? ?? true,
      soundEffectsEnabled: json['soundEffectsEnabled'] as bool? ?? true,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? false,
      fontScale: (json['fontScale'] as num? ?? 1.0).toDouble().clamp(0.85, 1.3),
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
    );
  }
}

class ProgressSnapshot {
  const ProgressSnapshot({
    required this.completedLessonIds,
    required this.recentLessonIds,
    required this.quizAttempts,
    required this.weakQuestionIds,
    required this.flashcardProgress,
    required this.bookmarks,
    required this.unlockedAchievements,
    required this.streakDays,
    required this.recentSearches,
  });

  final Set<String> completedLessonIds;
  final List<String> recentLessonIds;
  final List<dynamic> quizAttempts;
  final Set<String> weakQuestionIds;
  final Map<String, dynamic> flashcardProgress;
  final List<BookmarkItem> bookmarks;
  final Set<String> unlockedAchievements;
  final int streakDays;
  final List<String> recentSearches;

  static const empty = ProgressSnapshot(
    completedLessonIds: {},
    recentLessonIds: [],
    quizAttempts: [],
    weakQuestionIds: {},
    flashcardProgress: {},
    bookmarks: [],
    unlockedAchievements: {},
    streakDays: 0,
    recentSearches: [],
  );
}
