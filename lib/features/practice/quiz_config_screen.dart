import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../data/models/quiz_models.dart';
import '../../providers/app_providers.dart';

class QuizConfigScreen extends ConsumerStatefulWidget {
  const QuizConfigScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  ConsumerState<QuizConfigScreen> createState() => _QuizConfigScreenState();
}

class _QuizConfigScreenState extends ConsumerState<QuizConfigScreen> {
  QuizMode _mode = QuizMode.practice;
  String _difficulty = 'All';
  int _questionCount = 10;
  int _timerMinutes = 8;

  static const _difficulties = [
    'All',
    'Beginner',
    'Intermediate',
    'Advanced',
    'Professional',
  ];

  static const _counts = [5, 10, 15, 20, 999];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catsAsync = ref.watch(quizCategoriesProvider);
    final questionsAsync = ref.watch(quizQuestionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Configure Assessment')),
      body: catsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (cats) {
          final cat = cats.where((c) => c.id == widget.categoryId).firstOrNull;
          final allQ = questionsAsync.valueOrNull ?? [];
          final matching = allQ.where((q) {
            final inCat = widget.categoryId == 'random_mixed' ||
                q.categories.contains(widget.categoryId);
            final inDiff = _difficulty == 'All' || q.difficulty == _difficulty;
            return inCat && inDiff;
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
            children: [
              Card(
                color: theme.brightness == Brightness.dark
                    ? const Color(0xFF1E2530)
                    : const Color(0xFF16181D),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat?.name ?? 'Barista Quiz',
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cat?.subtitle ?? 'Test your specialty coffee expertise.',
                        style: const TextStyle(
                          color: Color(0xFFCBD4DF),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${matching.length} matching questions ready offline',
                        style: const TextStyle(
                          color: Color(0xFFD89C66),
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              Text('Examination Mode', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              RadioGroup<QuizMode>(
                groupValue: _mode,
                onChanged: (v) {
                  if (v != null) {
                    HapticService.selection();
                    setState(() => _mode = v);
                  }
                },
                child: Column(
                  children: [
                    QuizMode.practice,
                    QuizMode.exam,
                    QuizMode.timeChallenge,
                  ]
                      .map(
                        (m) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: RadioListTile<QuizMode>(
                              value: m,
                              activeColor: AppColors.caramel,
                              title:
                                  Text(m.label, style: theme.textTheme.titleSmall),
                              subtitle: Text(m.description,
                                  style: theme.textTheme.bodySmall),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),

              const SizedBox(height: 14),
              Text('Difficulty Level', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _difficulties.map((d) {
                  return ChoiceChip(
                    label: Text(d),
                    selected: _difficulty == d,
                    onSelected: (_) {
                      HapticService.selection();
                      setState(() => _difficulty = d);
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 18),
              Text('Number of Questions', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _counts.map((c) {
                  return ChoiceChip(
                    label: Text(c == 999 ? 'All Available' : '$c Questions'),
                    selected: _questionCount == c,
                    onSelected: (_) {
                      HapticService.selection();
                      setState(() => _questionCount = c);
                    },
                  );
                }).toList(),
              ),

              if (_mode != QuizMode.practice) ...[
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Countdown Timer', style: theme.textTheme.titleMedium),
                    Text(
                      '$_timerMinutes minutes',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(color: AppColors.caramel),
                    ),
                  ],
                ),
                Slider(
                  value: _timerMinutes.toDouble(),
                  min: 2,
                  max: 25,
                  divisions: 23,
                  activeColor: AppColors.caramel,
                  onChanged: (v) => setState(() => _timerMinutes = v.round()),
                ),
              ],

              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: matching.isEmpty
                    ? null
                    : () {
                        HapticService.medium();
                        final count = _questionCount == 999
                            ? matching.length
                            : _questionCount.clamp(1, matching.length);
                        context.push(
                          '/practice/session',
                          extra: QuizSessionConfig(
                            categoryId: widget.categoryId,
                            categoryName: cat?.name ?? 'Barista Quiz',
                            mode: _mode,
                            difficulty: _difficulty,
                            questionCount: count,
                            timerMinutes: _timerMinutes,
                          ),
                        );
                      },
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(
                  matching.isEmpty
                      ? 'No Questions Match Filter'
                      : 'Start ${_mode.label}',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
