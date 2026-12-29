import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/achievements_catalog.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_providers.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final unlockedSet = ref.watch(progressProvider).unlockedAchievements;

    return Scaffold(
      appBar: AppBar(title: const Text('Barista Achievements')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1F2631), Color(0xFF12161D)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.workspace_premium_rounded,
                    color: Color(0xFFD89C66), size: 42),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${unlockedSet.length} of ${AchievementsCatalog.all.length} Badges Earned',
                        style: theme.textTheme.titleLarge
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Complete lessons, ace quizzes, and master flashcards to earn every specialty barista rank.',
                        style: TextStyle(
                          color: Color(0xFFCBD4DF),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...AchievementsCatalog.all.map((ach) {
            final earned = unlockedSet.contains(ach.id);
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: earned
                      ? ach.color.withValues(alpha: 0.7)
                      : theme.colorScheme.outlineVariant,
                  width: earned ? 1.6 : 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: earned
                            ? ach.color.withValues(alpha: 0.18)
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        earned ? ach.icon : Icons.lock_outline_rounded,
                        color: earned
                            ? ach.color
                            : theme.colorScheme.onSurfaceVariant,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(ach.title,
                                    style: theme.textTheme.titleMedium),
                              ),
                              if (earned)
                                const Icon(Icons.verified_rounded,
                                    color: AppColors.matchaSage, size: 20),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(ach.description,
                              style: theme.textTheme.bodySmall),
                          const SizedBox(height: 6),
                          Text(
                            earned
                                ? 'UNLOCKED'
                                : 'Requirement: ${ach.requirementText}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: earned
                                  ? AppColors.matchaSage
                                  : AppColors.caramel,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
