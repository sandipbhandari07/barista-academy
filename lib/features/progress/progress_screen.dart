import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/constants/achievements_catalog.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../data/models/flashcard_models.dart';
import '../../data/models/quiz_models.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/apple_glass.dart';
import '../../shared/widgets/metric_card.dart';
import '../../shared/widgets/section_header.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final progress = ref.watch(progressProvider);
    final modulesAsync = ref.watch(modulesProvider);

    final modules = modulesAsync.valueOrNull ?? [];
    final totalLessons = modules.fold<int>(0, (s, m) => s + m.lessons.length);
    final completedLessons = progress.completedLessonIds.length;
    final attempts = progress.quizAttempts.cast<QuizAttemptRecord>().toList();
    final bestScore = attempts.isEmpty
        ? 0.0
        : attempts.map((a) => a.scorePercent).reduce((a, b) => a > b ? a : b);
    final knownCards = progress.flashcardProgress.values
        .whereType<FlashcardProgress>()
        .where((p) => p.status == 'known')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Progress'),
        actions: [
          AppleIconPill(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            onTap: () => context.push('/progress/settings'),
          ),
          const SizedBox(width: 14),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          // Clean Stats Summary Banner
          Card(
            color: theme.colorScheme.primary,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor:
                        theme.colorScheme.onPrimary.withValues(alpha: 0.14),
                    child: Icon(
                      Icons.local_cafe_rounded,
                      color: theme.colorScheme.onPrimary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Barista Academy Progress',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${progress.unlockedAchievements.length}/${AchievementsCatalog.all.length} Badges • Stored Locally Offline',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimary
                                .withValues(alpha: 0.78),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.4,
            children: [
              MetricCard(
                label: 'Lessons Completed',
                value: '$completedLessons / $totalLessons',
                icon: Icons.menu_book_rounded,
                accentColor: AppColors.matchaSage,
              ),
              MetricCard(
                label: 'Best Exam Score',
                value: attempts.isEmpty ? '—' : '${bestScore.round()}%',
                icon: Icons.emoji_events_rounded,
                accentColor: AppColors.caramel,
              ),
              MetricCard(
                label: 'Study Streak',
                value: '${progress.streakDays} Days',
                icon: Icons.local_fire_department_rounded,
                accentColor: AppColors.cherryRoast,
              ),
              MetricCard(
                label: 'Flashcards Known',
                value: '$knownCards Cards',
                icon: Icons.style_rounded,
                accentColor: AppColors.slateWater,
              ),
            ],
          ),

          const SizedBox(height: 22),

          SectionHeader(
            title: 'Achievements',
            subtitle:
                '${progress.unlockedAchievements.length} of ${AchievementsCatalog.all.length} unlocked',
            actionLabel: 'View All',
            onAction: () => context.push('/progress/achievements'),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: AchievementsCatalog.all.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final ach = AchievementsCatalog.all[i];
                final unlocked = progress.unlockedAchievements.contains(ach.id);
                return InkWell(
                  onTap: () => context.push('/progress/achievements'),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 118,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: unlocked
                          ? ach.color.withValues(alpha: 0.14)
                          : theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            unlocked ? ach.color : theme.colorScheme.outline,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          unlocked ? ach.icon : Icons.lock_outline_rounded,
                          color: unlocked
                              ? ach.color
                              : theme.colorScheme.onSurfaceVariant,
                          size: 24,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          ach.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: unlocked
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.bookmark_rounded,
                      color: theme.colorScheme.secondary),
                  title: const Text('My Bookmarks'),
                  subtitle: Text('${progress.bookmarks.length} saved offline'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    HapticService.selection();
                    context.push('/progress/bookmarks');
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.backup_rounded,
                      color: AppColors.matchaSage),
                  title: const Text('Local Backup & Restore'),
                  subtitle: const Text(
                      'Export or transfer progress offline between devices'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    HapticService.selection();
                    context.push('/progress/backup');
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('App Settings & Preferences'),
                  subtitle: const Text('Light/Dark mode, font size, haptics & reset'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    HapticService.selection();
                    context.push('/progress/settings');
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const SectionHeader(
            title: 'Recent Examination History',
            subtitle: 'Stored locally offline',
          ),
          const SizedBox(height: 10),
          if (attempts.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Icon(Icons.quiz_outlined,
                        color: theme.colorScheme.secondary, size: 34),
                    const SizedBox(height: 8),
                    Text('No examinations taken yet',
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(
                      'Take your first practice quiz or timed exam to track progress.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            )
          else
            ...attempts.take(10).map((a) {
              final dt = DateFormat('MMM d • HH:mm').format(a.completedAt);
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: (a.passed
                            ? AppColors.matchaSage
                            : AppColors.cherryRoast)
                        .withValues(alpha: 0.16),
                    child: Text(
                      '${a.scorePercent.round()}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: a.passed
                            ? AppColors.matchaSage
                            : AppColors.cherryRoast,
                      ),
                    ),
                  ),
                  title: Text(a.categoryName, style: theme.textTheme.titleSmall),
                  subtitle: Text(
                    '${a.mode} • ${a.correctCount}/${a.totalQuestions} right • $dt',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
