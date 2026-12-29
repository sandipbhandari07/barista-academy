import 'dart:convert';

enum QuizMode {
  practice('Practice Mode', 'Instant feedback & explanations after every question'),
  exam('Examination Mode', 'Timed assessment; answers revealed only at completion'),
  timeChallenge('Time Challenge', 'Beat the countdown clock across every question'),
  weakTopics('Weak Topics Mode', 'Targets questions you previously missed'),
  dailyChallenge('Daily Challenge', 'Fresh offline daily barista challenge seeded by date');

  const QuizMode(this.label, this.description);
  final String label;
  final String description;
}

class QuizCategoryMeta {
  const QuizCategoryMeta({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.level,
    required this.icon,
  });

  final String id;
  final String name;
  final String subtitle;
  final String level;
  final String icon;

  factory QuizCategoryMeta.fromJson(Map<String, dynamic> json) =>
      QuizCategoryMeta(
        id: json['id'] as String,
        name: json['name'] as String,
        subtitle: json['subtitle'] as String? ?? '',
        level: json['level'] as String? ?? 'All Levels',
        icon: json['icon'] as String? ?? 'coffee',
      );
}

class MatchPair {
  const MatchPair({required this.left, required this.right});
  final String left;
  final String right;

  factory MatchPair.fromJson(Map<String, dynamic> json) => MatchPair(
        left: json['left'] as String? ?? '',
        right: json['right'] as String? ?? '',
      );
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.categories,
    required this.difficulty,
    required this.type,
    required this.prompt,
    this.image,
    this.options = const [],
    this.correctIndex,
    this.correctIndices = const [],
    this.pairs = const [],
    this.correctOrder = const [],
    required this.explanation,
  });

  final String id;
  final List<String> categories;
  final String difficulty;
  final String type;
  final String prompt;
  final String? image;
  final List<String> options;
  final int? correctIndex;
  final List<int> correctIndices;
  final List<MatchPair> pairs;
  final List<String> correctOrder;
  final String explanation;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        id: json['id'] as String,
        categories:
            (json['categories'] as List<dynamic>? ?? []).cast<String>(),
        difficulty: json['difficulty'] as String? ?? 'Beginner',
        type: json['type'] as String? ?? 'singleChoice',
        prompt: json['prompt'] as String,
        image: json['image'] as String?,
        options: (json['options'] as List<dynamic>? ?? []).cast<String>(),
        correctIndex: json['correctIndex'] as int?,
        correctIndices:
            (json['correctIndices'] as List<dynamic>? ?? []).cast<int>(),
        pairs: (json['pairs'] as List<dynamic>? ?? [])
            .map((e) => MatchPair.fromJson(e as Map<String, dynamic>))
            .toList(),
        correctOrder:
            (json['correctOrder'] as List<dynamic>? ?? []).cast<String>(),
        explanation: json['explanation'] as String? ?? '',
      );

  /// Evaluates a user's submitted response accurately across all 9 question types.
  bool evaluateAnswer(QuizUserAnswer answer) {
    if (answer.skipped) return false;
    switch (type) {
      case 'multiSelect':
        final expected = correctIndices.toSet();
        final actual = answer.selectedIndices.toSet();
        return expected.length == actual.length &&
            expected.containsAll(actual);
      case 'matchPairs':
        if (answer.matchedPairs.length != pairs.length) return false;
        for (final p in pairs) {
          if (answer.matchedPairs[p.left] != p.right) return false;
        }
        return true;
      case 'orderSteps':
        if (answer.orderedSteps.length != correctOrder.length) return false;
        for (var i = 0; i < correctOrder.length; i++) {
          if (answer.orderedSteps[i] != correctOrder[i]) return false;
        }
        return true;
      default:
        // singleChoice, trueFalse, imageIdentify, equipmentIdentify, scenario, calculation
        return answer.selectedIndex != null &&
            answer.selectedIndex == correctIndex;
    }
  }
}

class QuizUserAnswer {
  const QuizUserAnswer({
    this.selectedIndex,
    this.selectedIndices = const [],
    this.matchedPairs = const {},
    this.orderedSteps = const [],
    this.skipped = false,
  });

  final int? selectedIndex;
  final List<int> selectedIndices;
  final Map<String, String> matchedPairs;
  final List<String> orderedSteps;
  final bool skipped;

  bool get hasResponse =>
      !skipped &&
      (selectedIndex != null ||
          selectedIndices.isNotEmpty ||
          matchedPairs.isNotEmpty ||
          orderedSteps.isNotEmpty);
}

class QuizSessionConfig {
  const QuizSessionConfig({
    required this.categoryId,
    required this.categoryName,
    required this.mode,
    this.difficulty = 'All',
    this.questionCount = 10,
    this.timerMinutes = 8,
  });

  final String categoryId;
  final String categoryName;
  final QuizMode mode;
  final String difficulty;
  final int questionCount;
  final int timerMinutes;
}

class QuizAttemptRecord {
  const QuizAttemptRecord({
    this.id,
    required this.categoryId,
    required this.categoryName,
    required this.mode,
    required this.difficulty,
    required this.totalQuestions,
    required this.correctCount,
    required this.incorrectCount,
    required this.skippedCount,
    required this.scorePercent,
    required this.durationSeconds,
    required this.passed,
    required this.completedAt,
    required this.categoryBreakdown,
  });

  final int? id;
  final String categoryId;
  final String categoryName;
  final String mode;
  final String difficulty;
  final int totalQuestions;
  final int correctCount;
  final int incorrectCount;
  final int skippedCount;
  final double scorePercent;
  final int durationSeconds;
  final bool passed;
  final DateTime completedAt;
  final Map<String, double> categoryBreakdown;

  Map<String, dynamic> toDbMap() => {
        if (id != null) 'id': id,
        'category_id': categoryId,
        'category_name': categoryName,
        'mode': mode,
        'difficulty': difficulty,
        'total_questions': totalQuestions,
        'correct_count': correctCount,
        'incorrect_count': incorrectCount,
        'skipped_count': skippedCount,
        'score_percent': scorePercent,
        'duration_seconds': durationSeconds,
        'passed': passed ? 1 : 0,
        'completed_at': completedAt.toIso8601String(),
        'category_breakdown_json': jsonEncode(categoryBreakdown),
      };

  factory QuizAttemptRecord.fromDbMap(Map<String, dynamic> map) {
    final rawBreakdown = map['category_breakdown_json'] as String? ?? '{}';
    final decoded = (jsonDecode(rawBreakdown) as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, (v as num).toDouble()),
    );
    return QuizAttemptRecord(
      id: map['id'] as int?,
      categoryId: map['category_id'] as String? ?? '',
      categoryName: map['category_name'] as String? ?? 'Quiz',
      mode: map['mode'] as String? ?? 'Practice Mode',
      difficulty: map['difficulty'] as String? ?? 'All',
      totalQuestions: map['total_questions'] as int? ?? 0,
      correctCount: map['correct_count'] as int? ?? 0,
      incorrectCount: map['incorrect_count'] as int? ?? 0,
      skippedCount: map['skipped_count'] as int? ?? 0,
      scorePercent: (map['score_percent'] as num? ?? 0).toDouble(),
      durationSeconds: map['duration_seconds'] as int? ?? 0,
      passed: (map['passed'] as int? ?? 0) == 1,
      completedAt: DateTime.tryParse(map['completed_at'] as String? ?? '') ??
          DateTime.now(),
      categoryBreakdown: decoded,
    );
  }
}

/// Pure quiz scoring engine for deterministic scoring & unit testability.
class QuizScorer {
  QuizScorer._();

  static QuizAttemptRecord scoreSession({
    required QuizSessionConfig config,
    required List<QuizQuestion> questions,
    required Map<String, QuizUserAnswer> answers,
    required int durationSeconds,
    DateTime? now,
  }) {
    var correct = 0;
    var incorrect = 0;
    var skipped = 0;

    final catTotal = <String, int>{};
    final catCorrect = <String, int>{};

    for (final q in questions) {
      final primaryCat = q.categories.isNotEmpty ? q.categories.first : 'general';
      catTotal[primaryCat] = (catTotal[primaryCat] ?? 0) + 1;

      final ans = answers[q.id];
      if (ans == null || ans.skipped || !ans.hasResponse) {
        skipped++;
      } else if (q.evaluateAnswer(ans)) {
        correct++;
        catCorrect[primaryCat] = (catCorrect[primaryCat] ?? 0) + 1;
      } else {
        incorrect++;
      }
    }

    final total = questions.length;
    final pct = total == 0 ? 0.0 : (correct / total) * 100.0;
    final breakdown = <String, double>{};
    for (final entry in catTotal.entries) {
      final hits = catCorrect[entry.key] ?? 0;
      breakdown[entry.key] = (hits / entry.value) * 100.0;
    }

    return QuizAttemptRecord(
      categoryId: config.categoryId,
      categoryName: config.categoryName,
      mode: config.mode.label,
      difficulty: config.difficulty,
      totalQuestions: total,
      correctCount: correct,
      incorrectCount: incorrect,
      skippedCount: skipped,
      scorePercent: double.parse(pct.toStringAsFixed(1)),
      durationSeconds: durationSeconds,
      passed: pct >= 70.0,
      completedAt: now ?? DateTime.now(),
      categoryBreakdown: breakdown,
    );
  }
}
