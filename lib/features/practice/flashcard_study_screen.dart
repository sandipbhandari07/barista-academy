import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../data/models/flashcard_models.dart';
import '../../providers/app_providers.dart';

class FlashcardStudyScreen extends ConsumerStatefulWidget {
  const FlashcardStudyScreen({super.key, required this.deckId});

  final String deckId; // specific deckId, 'due', or 'difficult'

  @override
  ConsumerState<FlashcardStudyScreen> createState() =>
      _FlashcardStudyScreenState();
}

class _FlashcardStudyScreenState extends ConsumerState<FlashcardStudyScreen> {
  List<FlashcardItem> _queue = [];
  bool _initialized = false;
  bool _flipped = false;
  bool _showHint = false;
  int _knownInSession = 0;
  int _difficultInSession = 0;

  void _initQueue(List<FlashcardItem> allCards) {
    if (_initialized) return;
    _initialized = true;
    final progMap =
        ref.read(progressProvider).flashcardProgress.cast<String, FlashcardProgress>();

    if (widget.deckId == 'difficult') {
      _queue = allCards
          .where((c) => progMap[c.id]?.status == 'difficult')
          .toList();
    } else if (widget.deckId == 'due') {
      _queue = allCards
          .where((c) => progMap[c.id]?.isDue ?? true)
          .take(20)
          .toList();
    } else {
      _queue = allCards.where((c) => c.deckId == widget.deckId).toList();
    }
  }

  Future<void> _gradeCurrent({required bool isKnown}) async {
    if (_queue.isEmpty) return;
    HapticService.medium();
    final card = _queue.removeAt(0);
    await ref.read(progressProvider.notifier).reviewFlashcard(
          cardId: card.id,
          deckId: card.deckId,
          isKnown: isKnown,
        );
    setState(() {
      _flipped = false;
      _showHint = false;
      if (isKnown) {
        _knownInSession++;
      } else {
        _difficultInSession++;
        // Repeat difficult card at the end of this session!
        _queue.add(card);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardsAsync = ref.watch(flashcardsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.deckId == 'difficult'
              ? 'Difficult Cards Drill'
              : (widget.deckId == 'due'
                  ? 'Due Spaced-Repetition'
                  : 'Flashcard Study'),
        ),
      ),
      body: cardsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (allCards) {
          _initQueue(allCards);

          if (_queue.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified_rounded,
                        color: AppColors.matchaSage, size: 64),
                    const SizedBox(height: 14),
                    Text('Revision Session Complete!',
                        style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text(
                      'Marked $_knownInSession known and repeated $_difficultInSession difficult cards. Spaced-repetition intervals updated offline.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to Flashcard Decks'),
                    ),
                  ],
                ),
              ),
            );
          }

          final card = _queue.first;

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_queue.length} cards left',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Known: $_knownInSession • Repeat: $_difficultInSession',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: AppColors.caramel),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Tap card to flip • Swipe left = Difficult • Swipe right = Known',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: Dismissible(
                    key: ValueKey('${card.id}_$_difficultInSession'),
                    background: Container(
                      decoration: BoxDecoration(
                        color: AppColors.matchaSage.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.only(left: 24),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle_rounded,
                              color: AppColors.matchaSage, size: 28),
                          SizedBox(width: 8),
                          Text('KNOWN',
                              style: TextStyle(
                                  color: AppColors.matchaSage,
                                  fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    secondaryBackground: Container(
                      decoration: BoxDecoration(
                        color: AppColors.cherryRoast.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('REPEAT AGAIN',
                              style: TextStyle(
                                  color: AppColors.cherryRoast,
                                  fontWeight: FontWeight.w800)),
                          SizedBox(width: 8),
                          Icon(Icons.replay_rounded,
                              color: AppColors.cherryRoast, size: 28),
                        ],
                      ),
                    ),
                    onDismissed: (dir) {
                      _gradeCurrent(isKnown: dir == DismissDirection.startToEnd);
                    },
                    child: GestureDetector(
                      onTap: () {
                        HapticService.light();
                        setState(() => _flipped = !_flipped);
                      },
                      child: TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                        tween: Tween<double>(begin: 0, end: _flipped ? 1 : 0),
                        builder: (context, val, _) {
                          final isBack = val > 0.5;
                          final angle = val * math.pi;
                          return Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0012)
                              ..rotateY(angle),
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..rotateY(isBack ? math.pi : 0),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  gradient: isBack
                                      ? const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Color(0xFF1F2631),
                                            Color(0xFF12161D),
                                          ],
                                        )
                                      : null,
                                  color: isBack ? null : theme.cardTheme.color,
                                  borderRadius: BorderRadius.circular(26),
                                  border: Border.all(
                                    color: isBack
                                        ? const Color(0xFF394352)
                                        : theme.colorScheme.outlineVariant,
                                    width: 1.4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.12),
                                      blurRadius: 18,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: (isBack
                                                    ? const Color(0xFFD89C66)
                                                    : theme
                                                        .colorScheme.secondary)
                                                .withValues(alpha: 0.16),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            isBack
                                                ? 'BARISTA ANSWER'
                                                : 'TERM / CONCEPT',
                                            style: TextStyle(
                                              color: isBack
                                                  ? const Color(0xFFD89C66)
                                                  : theme.colorScheme.secondary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 1.0,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                        Text(
                                          isBack ? card.back : card.front,
                                          textAlign: TextAlign.center,
                                          style: isBack
                                              ? theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                  color: AppColors.white,
                                                  height: 1.5,
                                                )
                                              : theme.textTheme.displaySmall,
                                        ),
                                        if (!isBack &&
                                            card.hint.isNotEmpty) ...[
                                          const SizedBox(height: 16),
                                          if (_showHint)
                                            Text(
                                              'Hint: ${card.hint}',
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: AppColors.caramel,
                                                fontStyle: FontStyle.italic,
                                              ),
                                            )
                                          else
                                            TextButton.icon(
                                              onPressed: () => setState(
                                                  () => _showHint = true),
                                              icon: const Icon(
                                                  Icons
                                                      .lightbulb_outline_rounded,
                                                  size: 16),
                                              label: const Text('Show Hint'),
                                            ),
                                        ],
                                        const SizedBox(height: 14),
                                        Text(
                                          isBack
                                              ? 'Tap to see front'
                                              : 'Tap card to reveal answer',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isBack
                                                ? AppColors.latteBeige
                                                : theme.colorScheme
                                                    .onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.cherryRoast,
                          side: const BorderSide(color: AppColors.cherryRoast),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 13),
                        ),
                        onPressed: () => _gradeCurrent(isKnown: false),
                        icon: const Icon(Icons.replay_rounded, size: 18),
                        label: const Text(
                          'Repeat',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.matchaSage,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 13),
                        ),
                        onPressed: () => _gradeCurrent(isKnown: true),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text(
                          'Known',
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
      ),
    );
  }
}
