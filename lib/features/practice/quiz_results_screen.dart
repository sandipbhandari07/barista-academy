import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../data/models/quiz_models.dart';
import '../../providers/app_providers.dart';

class QuizResultsPayload {
  const QuizResultsPayload({
    required this.config,
    required this.attempt,
    required this.questions,
    required this.answers,
  });

  final QuizSessionConfig config;
  final QuizAttemptRecord attempt;
  final List<QuizQuestion> questions;
  final Map<String, QuizUserAnswer> answers;
}

class QuizResultsScreen extends ConsumerStatefulWidget {
  const QuizResultsScreen({super.key, required this.payload});

  final QuizResultsPayload payload;

  @override
  ConsumerState<QuizResultsScreen> createState() => _QuizResultsScreenState();
}

class _QuizResultsScreenState extends ConsumerState<QuizResultsScreen> {
  late final ConfettiController _confetti;
  String _reviewFilter = 'All'; // All, Correct, Incorrect

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    if (widget.payload.attempt.passed &&
        ref.read(settingsProvider).animationsEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _confetti.play();
      });
    }
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  String _formatDuration(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m}m ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = widget.payload.attempt;
    final weakAreas = a.categoryBreakdown.entries
        .where((e) => e.value < 75)
        .map((e) => e.key.replaceAll('_', ' '))
        .toList();

    final filteredReview = widget.payload.questions.where((q) {
      final ans = widget.payload.answers[q.id];
      final ok = ans != null && q.evaluateAnswer(ans);
      if (_reviewFilter == 'Correct') return ok;
      if (_reviewFilter == 'Incorrect') return !ok;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Examination Results')),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
            children: [
              // Result Hero Banner
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: a.passed
                      ? const LinearGradient(
                          colors: [Color(0xFF2F6347), Color(0xFF438361)],
                        )
                      : const LinearGradient(
                          colors: [Color(0xFF1F2631), Color(0xFF12161D)],
                        ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Icon(
                      a.passed
                          ? Icons.emoji_events_rounded
                          : Icons.school_rounded,
                      color: AppColors.white,
                      size: 44,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      a.passed ? 'EXCELLENT WORK • PASSED' : 'KEEP PRACTICING',
                      style: const TextStyle(
                        color: AppColors.latteBeige,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${a.scorePercent.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${a.correctCount} / ${a.totalQuestions} Correct • Time: ${_formatDuration(a.durationSeconds)}',
                      style: const TextStyle(
                        color: Color(0xFFF5EFE6),
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Summary Grid
              Row(
                children: [
                  _statChip(
                      'Total', '${a.totalQuestions}', theme.colorScheme.onSurface),
                  const SizedBox(width: 8),
                  _statChip('Correct', '${a.correctCount}', AppColors.matchaSage),
                  const SizedBox(width: 8),
                  _statChip('Wrong', '${a.incorrectCount}', AppColors.cherryRoast),
                  const SizedBox(width: 8),
                  _statChip('Skipped', '${a.skippedCount}', AppColors.caramel),
                ],
              ),

              const SizedBox(height: 18),

              // Category Breakdown
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Performance by Topic',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      ...a.categoryBreakdown.entries.map((entry) {
                        final label = entry.key.replaceAll('_', ' ');
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    label[0].toUpperCase() + label.substring(1),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text('${entry.value.round()}%',
                                      style: theme.textTheme.labelSmall),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: LinearProgressIndicator(
                                  value: (entry.value / 100).clamp(0.0, 1.0),
                                  minHeight: 7,
                                  backgroundColor:
                                      theme.colorScheme.outlineVariant,
                                  valueColor: AlwaysStoppedAnimation(
                                    entry.value >= 75
                                        ? AppColors.matchaSage
                                        : AppColors.cherryRoast,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (weakAreas.isNotEmpty) ...[
                        const Divider(height: 18),
                        Text(
                          'Areas to Strengthen: ${weakAreas.join(', ')}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.cherryRoast,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 13),
                      ),
                      onPressed: () => context.go('/practice'),
                      icon: const Icon(Icons.grid_view_rounded, size: 17),
                      label: const Text(
                        'All Quizzes',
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
                      onPressed: () => context.pushReplacement(
                        '/practice/session',
                        extra: widget.payload.config,
                      ),
                      icon: const Icon(Icons.replay_rounded, size: 17),
                      label: const Text(
                        'Retake Exam',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Answer Review
              Text('Review Answers', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'All', label: Text('All')),
                    ButtonSegment(value: 'Correct', label: Text('Right')),
                    ButtonSegment(value: 'Incorrect', label: Text('Wrong')),
                  ],
                  selected: {_reviewFilter},
                  onSelectionChanged: (s) =>
                      setState(() => _reviewFilter = s.first),
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              ...filteredReview.map((q) {
                final ans = widget.payload.answers[q.id];
                final ok = ans != null && q.evaluateAnswer(ans);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              ok
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              color: ok
                                  ? AppColors.matchaSage
                                  : AppColors.cherryRoast,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(q.prompt,
                                  style: theme.textTheme.titleSmall),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (q.correctIndex != null &&
                            q.correctIndex! < q.options.length)
                          Text(
                            'Correct Answer: ${q.options[q.correctIndex!]}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.matchaSage,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        const SizedBox(height: 4),
                        Text(q.explanation, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              AppColors.caramel,
              AppColors.cremaGold,
              AppColors.matchaSage,
              AppColors.latteBeige,
            ],
          ),
        ],
      ),
    );
  }

  Widget _statChip(String label, String val, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Column(
            children: [
              Text(
                val,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(label, style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
