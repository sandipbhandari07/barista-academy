import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../data/models/quiz_models.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/coffee_media.dart';
import 'quiz_results_screen.dart';

class QuizSessionScreen extends ConsumerStatefulWidget {
  const QuizSessionScreen({super.key, required this.config});

  final QuizSessionConfig config;

  @override
  ConsumerState<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

class _QuizSessionScreenState extends ConsumerState<QuizSessionScreen> {
  List<QuizQuestion> _questions = [];
  final Map<String, QuizUserAnswer> _answers = {};
  final Map<String, List<String>> _shuffledRights = {};
  final Map<String, List<String>> _workingOrders = {};
  final Map<String, bool> _revealed = {};

  String? _pendingLeftMatch;
  int _index = 0;
  bool _initialized = false;
  bool _submitting = false;

  Timer? _timer;
  int _elapsedSeconds = 0;
  int _remainingSeconds = 0;

  bool get _hasCountdown =>
      widget.config.mode == QuizMode.exam ||
      widget.config.mode == QuizMode.timeChallenge ||
      widget.config.mode == QuizMode.dailyChallenge;

  bool get _instantFeedback => widget.config.mode == QuizMode.practice;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _initializeQuestions(List<QuizQuestion> bank) {
    if (_initialized) return;
    _initialized = true;

    final progress = ref.read(progressProvider);
    final now = DateTime.now();
    final rng = widget.config.mode == QuizMode.dailyChallenge
        ? Random(now.year * 10000 + now.month * 100 + now.day)
        : Random();

    List<QuizQuestion> pool;
    if (widget.config.mode == QuizMode.weakTopics) {
      pool = bank
          .where((q) => progress.weakQuestionIds.contains(q.id))
          .toList();
      if (pool.isEmpty) pool = List.of(bank);
    } else if (widget.config.categoryId == 'random_mixed') {
      pool = bank.where((q) {
        return widget.config.difficulty == 'All' ||
            q.difficulty == widget.config.difficulty;
      }).toList();
    } else {
      pool = bank.where((q) {
        final inCat = q.categories.contains(widget.config.categoryId);
        final inDiff = widget.config.difficulty == 'All' ||
            q.difficulty == widget.config.difficulty;
        return inCat && inDiff;
      }).toList();
      if (pool.isEmpty) {
        pool = bank
            .where((q) => q.categories.contains(widget.config.categoryId))
            .toList();
      }
    }

    pool.shuffle(rng);
    final selected = pool.take(widget.config.questionCount).toList();

    // Prepare randomized option orders for matchPairs & orderSteps
    for (final q in selected) {
      if (q.type == 'matchPairs') {
        final rights = q.pairs.map((p) => p.right).toList()..shuffle(rng);
        _shuffledRights[q.id] = rights;
      } else if (q.type == 'orderSteps') {
        final steps = List<String>.from(q.correctOrder)..shuffle(rng);
        if (steps.length > 1 && steps.first == q.correctOrder.first) {
          final first = steps.removeAt(0);
          steps.add(first);
        }
        _workingOrders[q.id] = steps;
      }
    }

    _questions = selected;
    _remainingSeconds = widget.config.timerMinutes * 60;

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds++;
        if (_hasCountdown && _remainingSeconds > 0) {
          _remainingSeconds--;
          if (_remainingSeconds == 0) {
            _finishQuiz();
          }
        }
      });
    });
  }

  Future<void> _finishQuiz() async {
    if (_submitting) return;
    _submitting = true;
    _timer?.cancel();
    HapticService.medium();

    final attempt = QuizScorer.scoreSession(
      config: widget.config,
      questions: _questions,
      answers: _answers,
      durationSeconds: _elapsedSeconds,
    );

    final perQ = <String, bool>{};
    for (final q in _questions) {
      final ans = _answers[q.id];
      if (ans != null && ans.hasResponse) {
        perQ[q.id] = q.evaluateAnswer(ans);
      } else {
        perQ[q.id] = false;
      }
    }

    await ref.read(progressProvider.notifier).recordQuizResult(attempt, perQ);

    if (!mounted) return;
    context.pushReplacement(
      '/practice/results',
      extra: QuizResultsPayload(
        config: widget.config,
        attempt: attempt,
        questions: _questions,
        answers: _answers,
      ),
    );
  }

  String _formatClock(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qAsync = ref.watch(quizQuestionsProvider);
    final progress = ref.watch(progressProvider);

    return qAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (bank) {
        _initializeQuestions(bank);
        if (_questions.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.config.categoryName)),
            body: const Center(child: Text('No questions found for this mode.')),
          );
        }

        final q = _questions[_index];
        final currentAnswer = _answers[q.id];
        final isRevealed = _instantFeedback && (_revealed[q.id] ?? false);
        final isBookmarked = progress.bookmarks
            .any((b) => b.itemId == q.id && b.itemType == 'question');

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Q ${_index + 1} / ${_questions.length}',
              style: theme.textTheme.titleMedium,
            ),
            actions: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: (_hasCountdown && _remainingSeconds <= 30)
                      ? AppColors.cherryRoast.withValues(alpha: 0.2)
                      : AppColors.caramel.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 16,
                      color: (_hasCountdown && _remainingSeconds <= 30)
                          ? AppColors.cherryRoast
                          : AppColors.caramel,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatClock(
                        _hasCountdown ? _remainingSeconds : _elapsedSeconds,
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: (_hasCountdown && _remainingSeconds <= 30)
                            ? AppColors.cherryRoast
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Bookmark Question',
                onPressed: () {
                  HapticService.selection();
                  ref.read(progressProvider.notifier).toggleBookmark(
                        itemId: q.id,
                        itemType: 'question',
                        title: q.prompt,
                        subtitle: '${q.difficulty} • ${q.explanation}',
                      );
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
          body: Column(
            children: [
              LinearProgressIndicator(
                value: (_index + 1) / _questions.length,
                minHeight: 5,
                backgroundColor: theme.colorScheme.outlineVariant,
                valueColor: const AlwaysStoppedAnimation(AppColors.caramel),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Chip(
                          label: Text(_questionTypeLabel(q.type)),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text(q.difficulty),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text(widget.config.mode.label),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(q.prompt, style: theme.textTheme.headlineSmall),
                    if (q.image != null) ...[
                      const SizedBox(height: 14),
                      CoffeeMedia(
                        assetPath: q.image!,
                        height: 170,
                        fit: BoxFit.contain,
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ],
                    const SizedBox(height: 18),

                    // Question Interaction UI by Type
                    if (q.type == 'multiSelect')
                      _buildMultiSelect(theme, q, currentAnswer, isRevealed)
                    else if (q.type == 'matchPairs')
                      _buildMatchPairs(theme, q, currentAnswer, isRevealed)
                    else if (q.type == 'orderSteps')
                      _buildOrderSteps(theme, q, currentAnswer, isRevealed)
                    else
                      _buildSingleChoice(theme, q, currentAnswer, isRevealed),

                    // Instant Feedback Explanation in Practice Mode
                    if (isRevealed) ...[
                      const SizedBox(height: 16),
                      _buildExplanationCard(
                        theme,
                        q,
                        currentAnswer != null && q.evaluateAnswer(currentAnswer),
                      ),
                    ],
                  ],
                ),
              ),

              // Bottom Action Bar
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    border: Border(
                      top: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                  ),
                  child: Row(
                    children: [
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                        ),
                        onPressed: _index > 0
                            ? () {
                                HapticService.selection();
                                setState(() {
                                  _pendingLeftMatch = null;
                                  _index--;
                                });
                              }
                            : null,
                        child: const Text('Prev'),
                      ),
                      const SizedBox(width: 6),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 12),
                        ),
                        onPressed: () {
                          HapticService.selection();
                          setState(() {
                            _answers[q.id] =
                                const QuizUserAnswer(skipped: true);
                            _pendingLeftMatch = null;
                            if (_index < _questions.length - 1) {
                              _index++;
                            } else {
                              _finishQuiz();
                            }
                          });
                        },
                        child: const Text('Skip'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 12),
                          ),
                          onPressed: () {
                            if (_instantFeedback &&
                                !isRevealed &&
                                (q.type == 'multiSelect' ||
                                    q.type == 'matchPairs' ||
                                    q.type == 'orderSteps')) {
                              HapticService.medium();
                              if (q.type == 'orderSteps' &&
                                  _answers[q.id] == null) {
                                _answers[q.id] = QuizUserAnswer(
                                  orderedSteps: List.of(_workingOrders[q.id]!),
                                );
                              }
                              setState(() => _revealed[q.id] = true);
                              return;
                            }
                            if (q.type == 'orderSteps' &&
                                _answers[q.id] == null) {
                              _answers[q.id] = QuizUserAnswer(
                                orderedSteps: List.of(_workingOrders[q.id]!),
                              );
                            }
                            if (_index < _questions.length - 1) {
                              HapticService.light();
                              setState(() {
                                _pendingLeftMatch = null;
                                _index++;
                              });
                            } else {
                              _finishQuiz();
                            }
                          },
                          icon: Icon(
                            _index == _questions.length - 1
                                ? Icons.check_rounded
                                : Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          label: Text(
                            (_instantFeedback &&
                                    !isRevealed &&
                                    (q.type == 'multiSelect' ||
                                        q.type == 'matchPairs' ||
                                        q.type == 'orderSteps'))
                                ? 'Check'
                                : (_index == _questions.length - 1
                                    ? 'Finish'
                                    : 'Next'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSingleChoice(
    ThemeData theme,
    QuizQuestion q,
    QuizUserAnswer? current,
    bool revealed,
  ) {
    return Column(
      children: List.generate(q.options.length, (i) {
        final selected = current?.selectedIndex == i;
        final isCorrect = i == q.correctIndex;
        Color? border;
        Color? bg;

        if (revealed) {
          if (isCorrect) {
            border = AppColors.matchaSage;
            bg = AppColors.matchaSage.withValues(alpha: 0.16);
          } else if (selected) {
            border = AppColors.cherryRoast;
            bg = AppColors.cherryRoast.withValues(alpha: 0.16);
          }
        } else if (selected) {
          border = AppColors.caramel;
          bg = AppColors.caramel.withValues(alpha: 0.14);
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            onTap: revealed
                ? null
                : () {
                    HapticService.selection();
                    setState(() {
                      _answers[q.id] = QuizUserAnswer(selectedIndex: i);
                      if (_instantFeedback) {
                        _revealed[q.id] = true;
                      }
                    });
                  },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: bg ?? theme.cardTheme.color,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: border ?? theme.colorScheme.outlineVariant,
                  width: border != null ? 1.8 : 1,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerHighest,
                    child: Text(
                      String.fromCharCode(65 + i),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(q.options[i], style: theme.textTheme.bodyLarge),
                  ),
                  if (revealed && isCorrect)
                    const Icon(Icons.check_circle_rounded,
                        color: AppColors.matchaSage),
                  if (revealed && selected && !isCorrect)
                    const Icon(Icons.cancel_rounded,
                        color: AppColors.cherryRoast),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildMultiSelect(
    ThemeData theme,
    QuizQuestion q,
    QuizUserAnswer? current,
    bool revealed,
  ) {
    final selectedSet = (current?.selectedIndices ?? []).toSet();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select ALL correct options:', style: theme.textTheme.labelMedium),
        const SizedBox(height: 10),
        ...List.generate(q.options.length, (i) {
          final checked = selectedSet.contains(i);
          final isCorrect = q.correctIndices.contains(i);
          Color? border;
          if (revealed) {
            border = isCorrect
                ? AppColors.matchaSage
                : (checked ? AppColors.cherryRoast : null);
          } else if (checked) {
            border = AppColors.caramel;
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: border ?? theme.colorScheme.outlineVariant,
                  width: border != null ? 1.8 : 1,
                ),
              ),
              child: CheckboxListTile(
                value: checked,
                activeColor: AppColors.caramel,
                title: Text(q.options[i], style: theme.textTheme.bodyLarge),
                onChanged: revealed
                    ? null
                    : (val) {
                        HapticService.selection();
                        final updated = Set<int>.from(selectedSet);
                        if (val == true) {
                          updated.add(i);
                        } else {
                          updated.remove(i);
                        }
                        setState(() {
                          _answers[q.id] = QuizUserAnswer(
                            selectedIndices: updated.toList()..sort(),
                          );
                        });
                      },
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMatchPairs(
    ThemeData theme,
    QuizQuestion q,
    QuizUserAnswer? current,
    bool revealed,
  ) {
    final map = Map<String, String>.from(current?.matchedPairs ?? {});
    final rights = _shuffledRights[q.id] ?? q.pairs.map((p) => p.right).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tap an item on the left, then tap its matching definition below:',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        ...q.pairs.map((pair) {
          final isActive = _pendingLeftMatch == pair.left;
          final matchedRight = map[pair.left];
          final rightCorrect = matchedRight == pair.right;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: revealed
                  ? null
                  : () {
                      HapticService.selection();
                      setState(() => _pendingLeftMatch = pair.left);
                    },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.caramel.withValues(alpha: 0.2)
                      : theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: revealed
                        ? (rightCorrect
                            ? AppColors.matchaSage
                            : AppColors.cherryRoast)
                        : (isActive
                            ? AppColors.caramel
                            : theme.colorScheme.outlineVariant),
                    width: isActive || revealed ? 1.8 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pair.left, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(
                      matchedRight != null
                          ? 'Matched → $matchedRight'
                          : 'Tap to select, then pick a match below',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: matchedRight != null
                            ? AppColors.caramel
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: matchedRight != null
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 10),
        Text('Matching Choices:', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        ...rights.map((r) {
          final used = map.containsValue(r);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              onPressed: (revealed || _pendingLeftMatch == null)
                  ? null
                  : () {
                      HapticService.light();
                      map.removeWhere((_, val) => val == r);
                      map[_pendingLeftMatch!] = r;
                      setState(() {
                        _answers[q.id] = QuizUserAnswer(matchedPairs: map);
                        _pendingLeftMatch = null;
                      });
                    },
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                backgroundColor: used
                    ? AppColors.caramel.withValues(alpha: 0.12)
                    : null,
              ),
              child: Row(
                children: [
                  Expanded(child: Text(r)),
                  if (used)
                    const Icon(Icons.link_rounded,
                        size: 16, color: AppColors.caramel),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildOrderSteps(
    ThemeData theme,
    QuizQuestion q,
    QuizUserAnswer? current,
    bool revealed,
  ) {
    final steps = _workingOrders[q.id] ?? List<String>.from(q.correctOrder);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Use the arrows (or drag) to arrange the steps from Step 1 to Step ${steps.length}:',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        ...List.generate(steps.length, (i) {
          final step = steps[i];
          final correctPos = revealed && q.correctOrder[i] == step;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: revealed
                    ? (correctPos
                        ? AppColors.matchaSage
                        : AppColors.cherryRoast)
                    : theme.colorScheme.outlineVariant,
                width: revealed ? 1.7 : 1,
              ),
            ),
            child: ListTile(
              leading: CircleAvatar(
                radius: 14,
                backgroundColor: theme.colorScheme.primary,
                child: Text(
                  '${i + 1}',
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              title: Text(step, style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              )),
              trailing: revealed
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                          onPressed: i == 0
                              ? null
                              : () {
                                  HapticService.selection();
                                  setState(() {
                                    final item = steps.removeAt(i);
                                    steps.insert(i - 1, item);
                                    _answers[q.id] = QuizUserAnswer(
                                      orderedSteps: List.of(steps),
                                    );
                                  });
                                },
                        ),
                        IconButton(
                          icon:
                              const Icon(Icons.arrow_downward_rounded, size: 18),
                          onPressed: i == steps.length - 1
                              ? null
                              : () {
                                  HapticService.selection();
                                  setState(() {
                                    final item = steps.removeAt(i);
                                    steps.insert(i + 1, item);
                                    _answers[q.id] = QuizUserAnswer(
                                      orderedSteps: List.of(steps),
                                    );
                                  });
                                },
                        ),
                      ],
                    ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildExplanationCard(
    ThemeData theme,
    QuizQuestion q,
    bool isCorrect,
  ) {
    final accent = isCorrect ? AppColors.matchaSage : AppColors.cherryRoast;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle_rounded : Icons.info_rounded,
                color: accent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isCorrect ? 'Correct!' : 'Review Explanation',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            q.explanation,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  String _questionTypeLabel(String type) {
    switch (type) {
      case 'multiSelect':
        return 'Multiple Select';
      case 'trueFalse':
        return 'True / False';
      case 'imageIdentify':
        return 'Image Identification';
      case 'equipmentIdentify':
        return 'Equipment Identification';
      case 'matchPairs':
        return 'Match the Following';
      case 'orderSteps':
        return 'Arrange Steps in Order';
      case 'scenario':
        return 'Barista Scenario';
      case 'calculation':
        return 'Recipe Calculation';
      default:
        return 'Single Choice';
    }
  }
}
