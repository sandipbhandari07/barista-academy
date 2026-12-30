import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../data/models/quiz_models.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/coffee_media.dart';

class ModuleDetailScreen extends ConsumerWidget {
  const ModuleDetailScreen({super.key, required this.moduleId});

  final String moduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final modulesAsync = ref.watch(modulesProvider);
    final progress = ref.watch(progressProvider);

    return Scaffold(
      body: modulesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (modules) {
          final mod = modules.where((m) => m.id == moduleId).firstOrNull;
          if (mod == null) {
            return const Center(child: Text('Module not found'));
          }

          final doneCount = mod.lessons
              .where((l) => progress.completedLessonIds.contains(l.id))
              .length;
          final pct =
              mod.lessons.isEmpty ? 0.0 : doneCount / mod.lessons.length;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: const Color(0xFF16181D),
                foregroundColor: Colors.white,
                iconTheme: const IconThemeData(color: Colors.white),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(52, 0, 18, 16),
                  title: Text(
                    mod.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CoffeeMedia(assetPath: mod.heroImage),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.25),
                              Colors.black.withValues(alpha: 0.8),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Chip(label: Text('Module ${mod.number}')),
                        Chip(label: Text(mod.level)),
                        Chip(label: Text('${mod.estimatedMinutes} min total')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(mod.subtitle, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Module Progress',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$doneCount / ${mod.lessons.length} Lessons',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: AppColors.caramel,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: pct,
                                minHeight: 8,
                                backgroundColor:
                                    theme.colorScheme.outlineVariant,
                                valueColor: const AlwaysStoppedAnimation(
                                  AppColors.matchaSage,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text('Lessons in This Module',
                        style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 10),
                    ...List.generate(mod.lessons.length, (index) {
                      final les = mod.lessons[index];
                      final isDone =
                          progress.completedLessonIds.contains(les.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              HapticService.light();
                              context.push('/learn/lesson/${les.id}');
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: isDone
                                          ? AppColors.matchaSage
                                          : AppColors.caramel
                                              .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.center,
                                    child: isDone
                                        ? const Icon(Icons.check_rounded,
                                            color: AppColors.white, size: 20)
                                        : Text(
                                            '${index + 1}',
                                            style: const TextStyle(
                                              color: AppColors.caramel,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 16,
                                            ),
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(les.title,
                                            style: theme.textTheme.titleSmall),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${les.readMinutes} min • ${les.subtitle}',
                                          style: theme.textTheme.bodySmall,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 14),
                    // Interactive Hub Shortcut if applicable
                    if (mod.interactiveType == 'equipment_hub')
                      _ModuleHubCta(
                        title: 'Open Interactive Equipment Guide',
                        subtitle:
                            'Explore all 12 barista tools with handling & cleaning guides',
                        icon: Icons.precision_manufacturing_rounded,
                        onTap: () => context.push('/learn/equipment'),
                      ),
                    if (mod.interactiveType == 'latte_art_hub')
                      _ModuleHubCta(
                        title: 'Open Latte Art Pattern Studio',
                        subtitle:
                            'Step-by-step choreography for Heart, Tulip, Rosetta & Swan',
                        icon: Icons.favorite_rounded,
                        onTap: () => context.push('/learn/latte-art'),
                      ),
                    if (mod.interactiveType == 'recipes_hub')
                      _ModuleHubCta(
                        title: 'Open 64-Drink Standardized Recipe Library',
                        subtitle:
                            'Searchable recipes with live measurement scaling calculator',
                        icon: Icons.menu_book_rounded,
                        onTap: () => context.push('/learn/recipes'),
                      ),
                    if (mod.interactiveType == 'brewing_hub')
                      _ModuleHubCta(
                        title: 'Open 10 Brewing Methods Hub',
                        subtitle:
                            'Grinds, temps, ratios & guided timers for every manual brewer',
                        icon: Icons.filter_alt_rounded,
                        onTap: () => context.push('/learn/brewing'),
                      ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () {
                        HapticService.medium();
                        context.push(
                          '/practice/session',
                          extra: QuizSessionConfig(
                            categoryId: mod.relatedQuizCategory,
                            categoryName: '${mod.title} Quiz',
                            mode: QuizMode.practice,
                            questionCount: 8,
                          ),
                        );
                      },
                      icon: const Icon(Icons.quiz_rounded),
                      label: const Text('Test Yourself: Module Practice Quiz'),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ModuleHubCta extends StatelessWidget {
  const _ModuleHubCta({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1F2631), Color(0xFF12161D)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFD89C66), size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFFCBD4DF),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
