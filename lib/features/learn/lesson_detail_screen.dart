import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/achievements_catalog.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../data/models/learning_models.dart';
import '../../data/models/quiz_models.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/coffee_media.dart';
import 'interactive_diagrams.dart';

class LessonDetailScreen extends ConsumerStatefulWidget {
  const LessonDetailScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  ConsumerState<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends ConsumerState<LessonDetailScreen> {
  int? _checkpointSelected;
  final _noteController = TextEditingController();
  bool _noteLoaded = false;
  bool _markedVisited = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _initLessonState(AcademyLesson lesson) async {
    if (!_markedVisited) {
      _markedVisited = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(progressProvider.notifier)
            .markLessonVisited(lesson.id, lesson.moduleId);
      });
    }
    if (!_noteLoaded) {
      _noteLoaded = true;
      final existing =
          await ref.read(progressProvider.notifier).getNote(lesson.id);
      if (mounted) {
        _noteController.text = existing;
      }
    }
  }

  Widget? _buildInteractiveWidget(String? key) {
    switch (key) {
      case 'cherry_anatomy':
        return const CoffeeCherryAnatomyWidget();
      case 'roast_curve':
        return const RoastCurveInteractiveWidget();
      case 'grind_comparison':
        return const GrindSizeComparisonWidget();
      case 'espresso_diagram':
        return const EspressoMachineDiagramWidget();
      case 'milk_steaming_diagram':
        return const MilkSteamingDiagramWidget();
      case 'flavour_wheel':
        return const CoffeeFlavourWheelWidget();
      case 'water_science_chart':
        return const BrewingControlChartWidget();
      case 'equipment_hub':
        return _EmbeddedHubLink(
          title: 'Launch Interactive Equipment Guide (12 Tools)',
          icon: Icons.precision_manufacturing_rounded,
          onTap: () => context.push('/learn/equipment'),
        );
      case 'latte_art_hub':
        return _EmbeddedHubLink(
          title: 'Launch Interactive Latte Art Pattern Studio (8 Patterns)',
          icon: Icons.favorite_rounded,
          onTap: () => context.push('/learn/latte-art'),
        );
      case 'recipes_hub':
        return _EmbeddedHubLink(
          title: 'Open Complete 64-Drink Standardized Recipe Library',
          icon: Icons.menu_book_rounded,
          onTap: () => context.push('/learn/recipes'),
        );
      case 'brewing_hub':
        return _EmbeddedHubLink(
          title: 'Open 10 Brewing Methods Guide & Guided Timers',
          icon: Icons.filter_alt_rounded,
          onTap: () => context.push('/learn/brewing'),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final modulesAsync = ref.watch(modulesProvider);
    final progress = ref.watch(progressProvider);

    return modulesAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (modules) {
        final allLessons = [for (final m in modules) ...m.lessons];
        final idx = allLessons.indexWhere((l) => l.id == widget.lessonId);
        if (idx == -1) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Lesson not found')),
          );
        }

        final lesson = allLessons[idx];
        final module = modules.firstWhere((m) => m.id == lesson.moduleId);
        final prevLesson = idx > 0 ? allLessons[idx - 1] : null;
        final nextLesson =
            idx < allLessons.length - 1 ? allLessons[idx + 1] : null;

        _initLessonState(lesson);

        final isCompleted = progress.completedLessonIds.contains(lesson.id);
        final isBookmarked =
            ref.read(progressProvider.notifier).isBookmarked(lesson.id, 'lesson');
        final interactive = _buildInteractiveWidget(lesson.interactiveWidget);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Module ${module.number}',
              style: theme.textTheme.titleMedium,
            ),
            actions: [
              IconButton(
                tooltip: isBookmarked ? 'Remove Bookmark' : 'Bookmark Lesson',
                onPressed: () async {
                  HapticService.selection();
                  final added = await ref
                      .read(progressProvider.notifier)
                      .toggleBookmark(
                        itemId: lesson.id,
                        itemType: 'lesson',
                        title: lesson.title,
                        subtitle: module.title,
                      );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          added ? 'Lesson bookmarked offline' : 'Bookmark removed',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                },
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: isBookmarked ? AppColors.caramel : null,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              // Hero Media
              CoffeeMedia(
                assetPath: lesson.image,
                height: 190,
                width: double.infinity,
                borderRadius: BorderRadius.circular(20),
              ),
              const SizedBox(height: 16),

              // Title & Metadata
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.caramel.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${module.level.toUpperCase()} • ${lesson.readMinutes} MIN READ',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.caramel,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  if (isCompleted) ...[
                    const SizedBox(width: 8),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_rounded,
                            color: AppColors.matchaSage, size: 18),
                        SizedBox(width: 4),
                        Text(
                          'Completed',
                          style: TextStyle(
                            color: AppColors.matchaSage,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Text(lesson.title, style: theme.textTheme.displaySmall),
              const SizedBox(height: 6),
              Text(lesson.subtitle, style: theme.textTheme.bodyMedium),

              const SizedBox(height: 18),

              // Introduction
              _SectionBox(
                icon: Icons.auto_stories_rounded,
                title: 'Introduction',
                accent: theme.colorScheme.primary,
                child: Text(lesson.introduction, style: theme.textTheme.bodyLarge),
              ),
              const SizedBox(height: 12),

              // Beginner Explanation
              _SectionBox(
                icon: Icons.lightbulb_outline_rounded,
                title: 'Beginner-Friendly Overview',
                accent: AppColors.caramel,
                child: Text(lesson.beginnerExplanation,
                    style: theme.textTheme.bodyLarge),
              ),
              const SizedBox(height: 12),

              // Technical Deep Dive (Expandable)
              Card(
                child: ExpansionTile(
                  initiallyExpanded: true,
                  leading: const Icon(Icons.science_rounded,
                      color: AppColors.slateWater),
                  title: Text('Technical & Professional Deep Dive',
                      style: theme.textTheme.titleSmall),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(lesson.technicalExplanation,
                        style: theme.textTheme.bodyLarge),
                  ],
                ),
              ),

              // Interactive Diagram / Hub
              if (interactive != null) ...[
                const SizedBox(height: 14),
                interactive,
              ],

              // Key Terminology
              if (lesson.keyTerms.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Important Coffee Terminology',
                    style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                ...lesson.keyTerms.map(
                  (kt) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ExpansionTile(
                        title: Text(kt.term, style: theme.textTheme.titleSmall),
                        subtitle: const Text('Tap to reveal definition',
                            style: TextStyle(fontSize: 11.5)),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(kt.definition,
                                style: theme.textTheme.bodyMedium),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],

              // Step-by-Step Practical Workflow
              if (lesson.steps.isNotEmpty) ...[
                const SizedBox(height: 16),
                _SectionBox(
                  icon: Icons.format_list_numbered_rounded,
                  title: 'Step-by-Step Application',
                  accent: AppColors.matchaSage,
                  child: Column(
                    children: List.generate(lesson.steps.length, (i) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: AppColors.matchaSage,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(lesson.steps[i],
                                  style: theme.textTheme.bodyLarge),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],

              // Practical Example
              const SizedBox(height: 12),
              _SectionBox(
                icon: Icons.coffee_maker_rounded,
                title: 'Practical Café Example',
                accent: theme.colorScheme.secondary,
                child: Text(lesson.practicalExample,
                    style: theme.textTheme.bodyLarge),
              ),

              // Pro Tips
              const SizedBox(height: 12),
              _BulletBox(
                icon: Icons.verified_rounded,
                title: 'Professional Barista Tips',
                accent: AppColors.matchaSage,
                items: lesson.proTips,
              ),

              // Common Mistakes
              const SizedBox(height: 12),
              _BulletBox(
                icon: Icons.warning_amber_rounded,
                title: 'Common Mistakes to Avoid',
                accent: AppColors.cherryRoast,
                items: lesson.commonMistakes,
              ),

              // Revision Summary
              const SizedBox(height: 12),
              _BulletBox(
                icon: Icons.bookmark_added_rounded,
                title: 'Quick Revision Points',
                accent: AppColors.caramel,
                items: lesson.revisionPoints,
              ),

              // Knowledge Checkpoint (Interactive!)
              const SizedBox(height: 18),
              Card(
                color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.35),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.fact_check_rounded,
                              color: AppColors.caramel),
                          const SizedBox(width: 8),
                          Text('Knowledge Checkpoint',
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(lesson.checkpoint.question,
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 12),
                      ...List.generate(lesson.checkpoint.options.length, (i) {
                        final chosen = _checkpointSelected == i;
                        final answered = _checkpointSelected != null;
                        final isCorrect = i == lesson.checkpoint.correctIndex;
                        Color? border;
                        Color? bg;
                        if (answered) {
                          if (isCorrect) {
                            border = AppColors.matchaSage;
                            bg = AppColors.matchaSage.withValues(alpha: 0.16);
                          } else if (chosen) {
                            border = AppColors.cherryRoast;
                            bg = AppColors.cherryRoast.withValues(alpha: 0.16);
                          }
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: () {
                              HapticService.medium();
                              setState(() => _checkpointSelected = i);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: bg ?? theme.cardTheme.color,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: border ?? theme.colorScheme.outlineVariant,
                                  width: border != null ? 1.6 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      lesson.checkpoint.options[i],
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  if (answered && isCorrect)
                                    const Icon(Icons.check_circle_rounded,
                                        color: AppColors.matchaSage, size: 20),
                                  if (answered && chosen && !isCorrect)
                                    const Icon(Icons.cancel_rounded,
                                        color: AppColors.cherryRoast, size: 20),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      if (_checkpointSelected != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            lesson.checkpoint.explanation,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Personal Offline Lesson Notes
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.edit_note_rounded,
                              color: theme.colorScheme.secondary),
                          const SizedBox(width: 8),
                          Text('My Barista Study Notes (Saved Offline)',
                              style: theme.textTheme.titleSmall),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _noteController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText:
                              'Write your grinder settings, tasting notes, or key reminders...',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            HapticService.light();
                            await ref
                                .read(progressProvider.notifier)
                                .saveNote(lesson.id, _noteController.text);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Study note saved locally'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.save_rounded, size: 18),
                          label: const Text('Save Note'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Mark as Completed Button
              FilledButton.icon(
                onPressed: () async {
                  HapticService.medium();
                  final newlyUnlocked = await ref
                      .read(progressProvider.notifier)
                      .toggleLessonCompleted(lesson.id, lesson.moduleId);
                  if (context.mounted) {
                    if (newlyUnlocked.isNotEmpty) {
                      final ach = AchievementsCatalog.all
                          .where((a) => a.id == newlyUnlocked.first)
                          .firstOrNull;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.espressoBrown,
                          content: Text(
                            'Achievement Unlocked: ${ach?.title ?? newlyUnlocked.first}!',
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            !isCompleted
                                ? 'Lesson marked as completed!'
                                : 'Marked as incomplete',
                          ),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    }
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: isCompleted
                      ? AppColors.matchaSage
                      : theme.colorScheme.primary,
                  foregroundColor: isCompleted
                      ? Colors.white
                      : theme.colorScheme.onPrimary,
                ),
                icon: Icon(isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.check_circle_outline_rounded),
                label: Text(
                  isCompleted ? 'Completed ✓ (Tap to Undo)' : 'Mark Lesson as Completed',
                ),
              ),

              const SizedBox(height: 12),

              // Related Quiz Shortcut
              OutlinedButton.icon(
                onPressed: () {
                  context.push(
                    '/practice/session',
                    extra: QuizSessionConfig(
                      categoryId: module.relatedQuizCategory,
                      categoryName: '${module.title} Quiz',
                      mode: QuizMode.practice,
                      questionCount: 8,
                    ),
                  );
                },
                icon: const Icon(Icons.quiz_outlined),
                label: const Text('Take Related Practice Quiz'),
              ),

              const SizedBox(height: 18),

              // Previous & Next Lesson Navigation
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 13),
                      ),
                      onPressed: prevLesson == null
                          ? null
                          : () => context
                              .pushReplacement('/learn/lesson/${prevLesson.id}'),
                      icon: const Icon(Icons.arrow_back_rounded, size: 17),
                      label: const Text(
                        'Previous',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 13),
                      ),
                      onPressed: nextLesson == null
                          ? null
                          : () => context
                              .pushReplacement('/learn/lesson/${nextLesson.id}'),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                      label: const Text(
                        'Next Lesson',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionBox extends StatelessWidget {
  const _SectionBox({
    required this.icon,
    required this.title,
    required this.accent,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accent, size: 20),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _BulletBox extends StatelessWidget {
  const _BulletBox({
    required this.icon,
    required this.title,
    required this.accent,
    required this.items,
  });

  final IconData icon;
  final String title;
  final Color accent;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accent, size: 20),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 10),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 7),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(item, style: theme.textTheme.bodyMedium)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmbeddedHubLink extends StatelessWidget {
  const _EmbeddedHubLink({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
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
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
