import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/haptic_service.dart';
import '../../data/models/flashcard_models.dart';
import '../../providers/app_providers.dart';

class FlashcardsScreen extends ConsumerWidget {
  const FlashcardsScreen({super.key});

  Color _parseColor(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final decksAsync = ref.watch(flashcardDecksProvider);
    final cardsAsync = ref.watch(flashcardsProvider);
    final progress = ref.watch(progressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Flashcards & Revision')),
      body: decksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (decks) {
          final allCards = cardsAsync.valueOrNull ?? [];
          final progMap = progress.flashcardProgress.cast<String, FlashcardProgress>();
          final difficultCount =
              progMap.values.where((p) => p.status == 'difficult').length;
          final knownCount =
              progMap.values.where((p) => p.status == 'known').length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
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
                      const Text(
                        'SPACED REPETITION SYSTEM',
                        style: TextStyle(
                          color: Color(0xFFD89C66),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$knownCount Known • $difficultCount Difficult • ${allCards.length} Total',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF16181D),
                              ),
                              onPressed: () =>
                                  context.push('/practice/flashcards/due'),
                              icon: const Icon(Icons.auto_mode_rounded, size: 18),
                              label: const Text('Study Due Cards'),
                            ),
                          ),
                          if (difficultCount > 0) ...[
                            const SizedBox(width: 8),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: Colors.transparent,
                                side: const BorderSide(
                                    color: Color(0xFF8E9AA8)),
                              ),
                              onPressed: () => context
                                  .push('/practice/flashcards/difficult'),
                              child: Text('Hard ($difficultCount)'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ...decks.map((deck) {
                final deckCards =
                    allCards.where((c) => c.deckId == deck.id).toList();
                final mastered = deckCards
                    .where((c) => progMap[c.id]?.status == 'known')
                    .length;
                final due = deckCards
                    .where((c) => progMap[c.id]?.isDue ?? true)
                    .length;
                final accent = _parseColor(deck.colorHex);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () {
                      HapticService.light();
                      context.push('/practice/flashcards/${deck.id}');
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(Icons.style_rounded, color: accent),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(deck.title,
                                      style: theme.textTheme.titleSmall),
                                  const SizedBox(height: 2),
                                  Text(deck.subtitle,
                                      style: theme.textTheme.bodySmall),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          child: LinearProgressIndicator(
                                            value: deckCards.isEmpty
                                                ? 0
                                                : mastered / deckCards.length,
                                            minHeight: 6,
                                            backgroundColor: theme
                                                .colorScheme.outlineVariant,
                                            valueColor:
                                                AlwaysStoppedAnimation(accent),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        '$mastered/${deckCards.length} • $due due',
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    ],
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
            ],
          );
        },
      ),
    );
  }
}
