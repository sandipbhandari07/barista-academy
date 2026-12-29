import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptic_service.dart';
import '../../data/models/learning_models.dart';
import '../../data/models/quiz_models.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/animated_appear.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/apple_glass.dart';
import '../../shared/widgets/coffee_media.dart';
import '../../shared/widgets/section_header.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final progress = ref.watch(progressProvider);
    final modulesAsync = ref.watch(modulesProvider);
    final dailyAsync = ref.watch(dailyContentProvider);

    final dayIndex =
        DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.mistBackground(isDark)),
        child: SafeArea(
          bottom: false,
          child: modulesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) =>
                Center(child: Text('Error loading academy: $err')),
            data: (modules) {
              final allLessons = [for (final m in modules) ...m.lessons];
              final totalLessons = allLessons.length;
              final completedCount = progress.completedLessonIds.length;
              final completionPct =
                  totalLessons == 0 ? 0.0 : (completedCount / totalLessons);

              final attempts =
                  progress.quizAttempts.cast<QuizAttemptRecord>().toList();
              final avgQuizScore = attempts.isEmpty
                  ? 0.0
                  : attempts
                          .map((a) => a.scorePercent)
                          .reduce((a, b) => a + b) /
                      attempts.length;

              AcademyLesson? nextLesson;
              for (final id in progress.recentLessonIds) {
                if (!progress.completedLessonIds.contains(id)) {
                  nextLesson =
                      allLessons.where((l) => l.id == id).firstOrNull;
                  if (nextLesson != null) break;
                }
              }
              nextLesson ??= allLessons
                      .where((l) => !progress.completedLessonIds.contains(l.id))
                      .firstOrNull ??
                  allLessons.firstOrNull;

              final recommendedModules = modules.where((m) {
                final done = m.lessons
                    .where((l) => progress.completedLessonIds.contains(l.id))
                    .length;
                return done < m.lessons.length;
              }).take(4).toList();

              return RefreshIndicator(
                onRefresh: () => ref.read(progressProvider.notifier).refresh(),
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // 1. Top Clean Header (Brand + Search + Settings Gear Icon)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                      child: Row(
                        children: [
                          const AppLogo(size: 36, borderRadius: 11),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              AppStrings.appName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          AppleIconPill(
                            icon: Icons.search_rounded,
                            tooltip: 'Search Academy',
                            onTap: () => context.push('/search'),
                          ),
                          const SizedBox(width: 8),
                          AppleIconPill(
                            icon: Icons.settings_outlined,
                            tooltip: 'Settings & Light/Dark Mode',
                            onTap: () => context.push('/progress/settings'),
                          ),
                        ],
                      ),
                    ),

                    // 2. Clean Welcome Title (Fixed, Zero Personalization)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Barista Overview',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Welcome to Barista Academy',
                            style: theme.textTheme.displaySmall,
                          ),
                        ],
                      ),
                    ),

                    // 3. Airy Frosted Overview Card (Zenvest-inspired Hero)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: AnimatedAppear(
                        delayMs: 0,
                        child: AppleGlassSurface(
                          borderRadius: 26,
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.secondary
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.offline_pin_rounded,
                                          size: 13,
                                          color: theme.colorScheme.secondary,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          '100% OFFLINE',
                                          style: TextStyle(
                                            color: theme.colorScheme.secondary,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '13 Modules',
                                    style: theme.textTheme.labelMedium,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Mastery Progress',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${(completionPct * 100).round()}%',
                                          style: theme.textTheme.displayLarge
                                              ?.copyWith(fontSize: 36),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (nextLesson != null)
                                    FilledButton.icon(
                                      onPressed: () {
                                        HapticService.light();
                                        context.push(
                                          '/learn/lesson/${nextLesson!.id}',
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.play_arrow_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        completedCount == 0
                                            ? 'Start Lesson'
                                            : 'Resume',
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: completionPct,
                                  minHeight: 7,
                                  backgroundColor:
                                      theme.colorScheme.surfaceContainerHighest,
                                  valueColor: AlwaysStoppedAnimation(
                                    theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _MiniStat(
                                    label: 'Lessons',
                                    value: '$completedCount/$totalLessons',
                                  ),
                                  _MiniStat(
                                    label: 'Quiz Avg',
                                    value: attempts.isEmpty
                                        ? '—'
                                        : '${avgQuizScore.round()}%',
                                  ),
                                  _MiniStat(
                                    label: 'Streak',
                                    value: '${progress.streakDays}d',
                                  ),
                                  _MiniStat(
                                    label: 'Badges',
                                    value:
                                        '${progress.unlockedAchievements.length}/8',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // 4. Clean Circular Quick-Action Pills (Zenvest style)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _QuickCircleAction(
                            icon: Icons.menu_book_rounded,
                            label: '64 Recipes',
                            onTap: () => context.push('/learn/recipes'),
                          ),
                          _QuickCircleAction(
                            icon: Icons.auto_awesome_rounded,
                            label: 'AI Coach',
                            onTap: () => context.go('/ai-chat'),
                          ),
                          _QuickCircleAction(
                            icon: Icons.timer_outlined,
                            label: 'Timers',
                            onTap: () => context.push('/tools/timer'),
                          ),
                          _QuickCircleAction(
                            icon: Icons.favorite_border_rounded,
                            label: 'Latte Art',
                            onTap: () => context.push('/learn/latte-art'),
                          ),
                          _QuickCircleAction(
                            icon: Icons.insights_rounded,
                            label: 'Progress',
                            onTap: () => context.push('/progress'),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // 5. Crisp Elevated Sheet Container (Matches Reference Bottom Sheet Layout)
                    Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLow,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(30),
                        ),
                        border: Border(
                          top: BorderSide(
                            color: theme.colorScheme.outline,
                            width: 1,
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Continue Learning
                          if (nextLesson != null) ...[
                            SectionHeader(
                              title: 'Continue Learning',
                              actionLabel: 'All 13 Modules',
                              onAction: () => context.go('/learn'),
                            ),
                            const SizedBox(height: 12),
                            Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () {
                                  HapticService.light();
                                  context
                                      .push('/learn/lesson/${nextLesson!.id}');
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(13),
                                  child: Row(
                                    children: [
                                      CoffeeMedia(
                                        assetPath: nextLesson.image,
                                        width: 66,
                                        height: 66,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'NEXT UP • ${nextLesson.readMinutes} MIN READ',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color:
                                                    theme.colorScheme.secondary,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              nextLesson.title,
                                              style: theme.textTheme.titleSmall,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              nextLesson.subtitle,
                                              style: theme.textTheme.bodySmall,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],

                          // Daily Learning Challenge
                          Card(
                            clipBehavior: Clip.antiAlias,
                            color: theme.colorScheme.primary,
                            child: InkWell(
                              onTap: () {
                                HapticService.medium();
                                context.push(
                                  '/practice/session',
                                  extra: const QuizSessionConfig(
                                    categoryId: 'random_mixed',
                                    categoryName: 'Daily Barista Challenge',
                                    mode: QuizMode.dailyChallenge,
                                    questionCount: 8,
                                    timerMinutes: 5,
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.onPrimary
                                            .withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        Icons.emoji_events_rounded,
                                        color: theme.colorScheme.onPrimary,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 13),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Daily Learning Challenge',
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              color:
                                                  theme.colorScheme.onPrimary,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '8 fresh offline questions seeded for today.',
                                            style: TextStyle(
                                              color: theme.colorScheme.onPrimary
                                                  .withValues(alpha: 0.8),
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 15,
                                      color: theme.colorScheme.onPrimary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Daily Coffee Tip & Fact
                          dailyAsync.when(
                            loading: () => const SizedBox.shrink(),
                            error: (_, __) => const SizedBox.shrink(),
                            data: (daily) {
                              final tip =
                                  daily.tips[dayIndex % daily.tips.length];
                              final fact =
                                  daily.facts[dayIndex % daily.facts.length];
                              return Column(
                                children: [
                                  Card(
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () => context.push(
                                        '/learn/module/${tip.moduleId}',
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(15),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(9),
                                              decoration: BoxDecoration(
                                                color: theme
                                                    .colorScheme.secondary
                                                    .withValues(alpha: 0.14),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Icon(
                                                Icons.tips_and_updates_rounded,
                                                color:
                                                    theme.colorScheme.secondary,
                                                size: 20,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'DAILY TIP • ${tip.title}',
                                                    style: theme
                                                        .textTheme.labelSmall
                                                        ?.copyWith(
                                                      color: theme
                                                          .colorScheme.secondary,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    tip.body,
                                                    style: theme
                                                        .textTheme.bodySmall
                                                        ?.copyWith(
                                                      color: theme
                                                          .colorScheme.onSurface,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Card(
                                    color: theme
                                        .colorScheme.surfaceContainerHighest
                                        .withValues(alpha: 0.55),
                                    child: Padding(
                                      padding: const EdgeInsets.all(15),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.auto_awesome_rounded,
                                            color: theme.colorScheme.secondary,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'DAILY COFFEE FACT',
                                                  style: theme
                                                      .textTheme.labelSmall
                                                      ?.copyWith(
                                                    color: theme
                                                        .colorScheme.secondary,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  fact,
                                                  style: theme
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                    color: theme
                                                        .colorScheme.onSurface,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 22),

                          // Recommended Modules List (Clean Reference Transaction-Row Aesthetic)
                          SectionHeader(
                            title: 'Recommended Modules',
                            actionLabel: 'See All',
                            onAction: () => context.go('/learn'),
                          ),
                          const SizedBox(height: 10),
                          ...recommendedModules.map((m) {
                            final doneInMod = m.lessons
                                .where(
                                  (l) => progress.completedLessonIds
                                      .contains(l.id),
                                )
                                .length;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () {
                                    HapticService.light();
                                    context.push('/learn/module/${m.id}');
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        CoffeeMedia(
                                          assetPath: m.heroImage,
                                          width: 54,
                                          height: 54,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                m.title,
                                                style:
                                                    theme.textTheme.titleSmall,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Module ${m.number} • ${m.level} • ${m.estimatedMinutes} min',
                                                style:
                                                    theme.textTheme.bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.matchaSage
                                                .withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            '$doneInMod/${m.lessons.length}',
                                            style: const TextStyle(
                                              color: AppColors.matchaSage,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }
}

class _QuickCircleAction extends StatelessWidget {
  const _QuickCircleAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        HapticService.selection();
        onTap();
      },
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                shape: BoxShape.circle,
                border: Border.all(color: theme.colorScheme.outline, width: 1),
              ),
              child: Icon(icon, size: 21, color: theme.colorScheme.onSurface),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
