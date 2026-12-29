import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../data/models/flashcard_models.dart';
import '../../data/models/quiz_models.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/section_header.dart';

class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key});

  IconData _iconFor(String name) {
    switch (name) {
      case 'coffee':
        return Icons.coffee_rounded;
      case 'tune':
        return Icons.tune_rounded;
      case 'science':
        return Icons.science_rounded;
      case 'workspace_premium':
        return Icons.workspace_premium_rounded;
      case 'public':
        return Icons.public_rounded;
      case 'local_cafe':
        return Icons.local_cafe_rounded;
      case 'precision_manufacturing':
        return Icons.precision_manufacturing_rounded;
      case 'spa':
        return Icons.spa_rounded;
      case 'water_drop':
        return Icons.water_drop_rounded;
      case 'favorite':
        return Icons.favorite_rounded;
      case 'menu_book':
        return Icons.menu_book_rounded;
      case 'filter_alt':
        return Icons.filter_alt_rounded;
      case 'build':
        return Icons.build_circle_rounded;
      case 'storefront':
        return Icons.storefront_rounded;
      case 'shuffle':
        return Icons.shuffle_rounded;
      default:
        return Icons.quiz_rounded;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final catsAsync = ref.watch(quizCategoriesProvider);
    final questionsAsync = ref.watch(quizQuestionsProvider);
    final flashcardsAsync = ref.watch(flashcardsProvider);
    final progress = ref.watch(progressProvider);

    final weakCount = progress.weakQuestionIds.length;
    final knownCards = progress.flashcardProgress.values
        .whereType<FlashcardProgress>()
        .where((p) => p.status == 'known')
        .length;
    final totalCards = flashcardsAsync.valueOrNull?.length ?? 64;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice & Examinations'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push('/progress/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: catsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (categories) {
          final allQuestions = questionsAsync.valueOrNull ?? [];

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              // Flashcards & Revision Centre Banner
              Card(
                clipBehavior: Clip.antiAlias,
                color: theme.brightness == Brightness.dark
                    ? const Color(0xFF1E2530)
                    : const Color(0xFF16181D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: InkWell(
                  onTap: () {
                    HapticService.light();
                    context.push('/practice/flashcards');
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.style_rounded,
                            color: Color(0xFFD89C66),
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'FLASHCARDS & REVISION CENTRE',
                                style: TextStyle(
                                  color: Color(0xFFD89C66),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Spaced-Repetition Study Decks',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '$knownCards / $totalCards cards mastered across 8 barista decks',
                                style: const TextStyle(
                                  color: Color(0xFFCBD4DF),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // 5 Examination Modes Quick Launch
              const SectionHeader(
                title: 'Examination Modes',
                subtitle: 'Choose how you want to train and test your skills',
              ),
              const SizedBox(height: 10),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 126,
                ),
                children: [
                  _ModeCard(
                    title: 'Daily Challenge',
                    subtitle: '8 date-seeded questions',
                    icon: Icons.today_rounded,
                    color: AppColors.caramel,
                    onTap: () => context.push(
                      '/practice/session',
                      extra: const QuizSessionConfig(
                        categoryId: 'random_mixed',
                        categoryName: 'Daily Barista Challenge',
                        mode: QuizMode.dailyChallenge,
                        questionCount: 8,
                        timerMinutes: 5,
                      ),
                    ),
                  ),
                  _ModeCard(
                    title: 'Weak Topics Mode',
                    subtitle: weakCount == 0
                        ? 'Review missed items'
                        : '$weakCount missed to master',
                    icon: Icons.psychology_alt_rounded,
                    color: AppColors.cherryRoast,
                    onTap: () {
                      if (weakCount == 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'No missed questions yet! Complete a quiz first to build your Weak Topics deck.',
                            ),
                          ),
                        );
                        return;
                      }
                      context.push(
                        '/practice/session',
                        extra: QuizSessionConfig(
                          categoryId: 'weak_topics',
                          categoryName: 'Weak Topics Recovery',
                          mode: QuizMode.weakTopics,
                          questionCount: weakCount.clamp(1, 20),
                        ),
                      );
                    },
                  ),
                  _ModeCard(
                    title: 'Time Challenge',
                    subtitle: '12 rapid-fire in 4 min',
                    icon: Icons.bolt_rounded,
                    color: AppColors.cremaGold,
                    onTap: () => context.push(
                      '/practice/session',
                      extra: const QuizSessionConfig(
                        categoryId: 'random_mixed',
                        categoryName: 'Rapid Time Challenge',
                        mode: QuizMode.timeChallenge,
                        questionCount: 12,
                        timerMinutes: 4,
                      ),
                    ),
                  ),
                  _ModeCard(
                    title: 'Pro Certification',
                    subtitle: '20-question timed exam',
                    icon: Icons.workspace_premium_rounded,
                    color: theme.colorScheme.primary,
                    onTap: () => context.push(
                      '/practice/session',
                      extra: const QuizSessionConfig(
                        categoryId: 'professional_exam',
                        categoryName: 'Professional Barista Exam',
                        mode: QuizMode.exam,
                        questionCount: 20,
                        timerMinutes: 15,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // All 15 Quiz Categories
              SectionHeader(
                title: '15 Quiz Categories',
                subtitle: '${allQuestions.length} verified questions • 9 interactive types',
              ),
              const SizedBox(height: 10),
              ...categories.map((cat) {
                final count = cat.id == 'random_mixed'
                    ? allQuestions.length
                    : allQuestions
                        .where((q) => q.categories.contains(cat.id))
                        .length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        HapticService.light();
                        context.push('/practice/config/${cat.id}');
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondary
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                _iconFor(cat.icon),
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(cat.name,
                                      style: theme.textTheme.titleSmall),
                                  const SizedBox(height: 2),
                                  Text(
                                    cat.subtitle,
                                    style: theme.textTheme.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${cat.level} • $count questions available',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticService.medium();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.65),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
