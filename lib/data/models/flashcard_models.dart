class FlashcardDeck {
  const FlashcardDeck({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colorHex,
  });

  final String id;
  final String title;
  final String subtitle;
  final String icon;
  final String colorHex;

  factory FlashcardDeck.fromJson(Map<String, dynamic> json) => FlashcardDeck(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String? ?? '',
        icon: json['icon'] as String? ?? 'style',
        colorHex: json['color'] as String? ?? '#6F4E37',
      );
}

class FlashcardItem {
  const FlashcardItem({
    required this.id,
    required this.deckId,
    required this.front,
    required this.back,
    required this.hint,
  });

  final String id;
  final String deckId;
  final String front;
  final String back;
  final String hint;

  factory FlashcardItem.fromJson(Map<String, dynamic> json) => FlashcardItem(
        id: json['id'] as String,
        deckId: json['deckId'] as String,
        front: json['front'] as String,
        back: json['back'] as String,
        hint: json['hint'] as String? ?? '',
      );
}

class FlashcardProgress {
  const FlashcardProgress({
    required this.cardId,
    required this.deckId,
    required this.status, // 'new', 'difficult', 'known'
    required this.repetitions,
    required this.easeFactor,
    required this.intervalDays,
    required this.nextReviewAt,
    required this.updatedAt,
  });

  final String cardId;
  final String deckId;
  final String status;
  final int repetitions;
  final double easeFactor;
  final int intervalDays;
  final DateTime nextReviewAt;
  final DateTime updatedAt;

  bool get isDue => !nextReviewAt.isAfter(DateTime.now());

  Map<String, dynamic> toDbMap() => {
        'card_id': cardId,
        'deck_id': deckId,
        'status': status,
        'repetitions': repetitions,
        'ease_factor': easeFactor,
        'interval_days': intervalDays,
        'next_review_at': nextReviewAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory FlashcardProgress.fromDbMap(Map<String, dynamic> map) =>
      FlashcardProgress(
        cardId: map['card_id'] as String,
        deckId: map['deck_id'] as String,
        status: map['status'] as String? ?? 'new',
        repetitions: map['repetitions'] as int? ?? 0,
        easeFactor: (map['ease_factor'] as num? ?? 2.5).toDouble(),
        intervalDays: map['interval_days'] as int? ?? 1,
        nextReviewAt:
            DateTime.tryParse(map['next_review_at'] as String? ?? '') ??
                DateTime.now(),
        updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
            DateTime.now(),
      );
}

/// Lightweight SM-2 spaced repetition scheduler for offline revision.
class SpacedRepetitionEngine {
  SpacedRepetitionEngine._();

  static FlashcardProgress schedule({
    required String cardId,
    required String deckId,
    FlashcardProgress? previous,
    required bool isKnown,
    DateTime? now,
  }) {
    final ts = now ?? DateTime.now();
    final prevReps = previous?.repetitions ?? 0;
    final prevEase = previous?.easeFactor ?? 2.5;
    final prevInterval = previous?.intervalDays ?? 1;

    if (!isKnown) {
      return FlashcardProgress(
        cardId: cardId,
        deckId: deckId,
        status: 'difficult',
        repetitions: 0,
        easeFactor: (prevEase - 0.2).clamp(1.3, 3.0),
        intervalDays: 0,
        nextReviewAt: ts,
        updatedAt: ts,
      );
    }

    final newReps = prevReps + 1;
    final newEase = (prevEase + 0.1).clamp(1.3, 3.0);
    final int nextDays;
    if (newReps == 1) {
      nextDays = 1;
    } else if (newReps == 2) {
      nextDays = 3;
    } else {
      nextDays = (prevInterval * newEase).round().clamp(4, 60);
    }

    return FlashcardProgress(
      cardId: cardId,
      deckId: deckId,
      status: 'known',
      repetitions: newReps,
      easeFactor: newEase,
      intervalDays: nextDays,
      nextReviewAt: ts.add(Duration(days: nextDays)),
      updatedAt: ts,
    );
  }
}
