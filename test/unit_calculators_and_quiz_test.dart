import 'package:barista_academy/core/utils/coffee_math.dart';
import 'package:barista_academy/data/models/flashcard_models.dart';
import 'package:barista_academy/data/models/quiz_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CoffeeMath Calculator Accuracy Tests', () {
    test('Espresso ratio classification covers Ristretto, Normale, Standard 1:2.5, Lungo', () {
      final ristretto = CoffeeMath.analyzeEspresso(
        doseGrams: 18,
        yieldGrams: 27,
        extractionSeconds: 27,
      );
      expect(ristretto.ratio, closeTo(1.5, 0.01));
      expect(ristretto.styleLabel, 'Ristretto');

      final normale = CoffeeMath.analyzeEspresso(
        doseGrams: 18,
        yieldGrams: 36,
        extractionSeconds: 28,
      );
      expect(normale.ratio, closeTo(2.0, 0.01));
      expect(normale.styleLabel, contains('Normale'));

      final standard = CoffeeMath.analyzeEspresso(
        doseGrams: 18,
        yieldGrams: 45,
        extractionSeconds: 28,
      );
      expect(standard.ratio, closeTo(2.5, 0.01));
      expect(standard.styleLabel, contains('1:2.5'));

      final lungo = CoffeeMath.analyzeEspresso(
        doseGrams: 18,
        yieldGrams: 60,
        extractionSeconds: 30,
      );
      expect(lungo.ratio, closeTo(3.33, 0.02));
      expect(lungo.styleLabel, 'Lungo');
    });

    test('Espresso timing diagnosis flags fast under-extraction and slow over-extraction', () {
      final fast = CoffeeMath.analyzeEspresso(
        doseGrams: 18,
        yieldGrams: 40,
        extractionSeconds: 16,
      );
      expect(fast.diagnosis.toLowerCase(), contains('under-extracted'));

      final slow = CoffeeMath.analyzeEspresso(
        doseGrams: 18,
        yieldGrams: 40,
        extractionSeconds: 40,
      );
      expect(slow.diagnosis.toLowerCase(), contains('over-extraction'));
    });

    test('Coffee-to-Water bidirectional math matches V60 1:16 and AeroPress 1:14', () {
      expect(CoffeeMath.waterForCoffee(20, 16), 320.0);
      expect(CoffeeMath.waterForCoffee(20, 14), 280.0);
      expect(CoffeeMath.coffeeForWater(480, 16), 30.0);
    });

    test('Extraction Yield % formula calculates accurately', () {
      final ey = CoffeeMath.extractionYieldPercent(
        doseGrams: 18,
        beverageWeightGrams: 40,
        tdsPercent: 9.0,
      );
      expect(ey, closeTo(20.0, 0.001));
    });

    test('Milk calculator computes realistic cold milk pour & pitcher size', () {
      final cortado = CoffeeMath.calculateMilk(
        cupSizeOz: 5,
        espressoMl: 42,
        foamPercent: 12,
      );
      expect(cortado.coldMilkToPourMl, greaterThan(55));
      expect(cortado.coldMilkToPourMl, lessThan(115));
      expect(cortado.recommendedPitcher, contains('12 oz'));

      final grande = CoffeeMath.calculateMilk(
        cupSizeOz: 16,
        espressoMl: 42,
        foamPercent: 22,
      );
      expect(grande.coldMilkToPourMl, greaterThan(260));
      expect(grande.recommendedPitcher, contains('24–32 oz'));
    });

    test('Unit converter matches standardized barista conversions', () {
      expect(CoffeeMath.celsiusToFahrenheit(0), closeTo(32.0, 0.01));
      expect(CoffeeMath.celsiusToFahrenheit(65), closeTo(149.0, 0.01));
      expect(CoffeeMath.fahrenheitToCelsius(149), closeTo(65.0, 0.01));
      expect(CoffeeMath.ozToMl(1), closeTo(29.57, 0.05));
      expect(CoffeeMath.ouncesToGrams(1), closeTo(28.35, 0.05));
      expect(CoffeeMath.barToPsi(9), closeTo(130.53, 0.1));
    });
  });

  group('Quiz Scoring Engine Tests (All Question Types)', () {
    test('Evaluates singleChoice, multiSelect, matchPairs, orderSteps, and skips accurately', () {
      final qSingle = const QuizQuestion(
        id: 't1',
        categories: ['espresso'],
        difficulty: 'Beginner',
        type: 'singleChoice',
        prompt: 'Brew bar?',
        options: ['4 Bar', '9 Bar'],
        correctIndex: 1,
        explanation: '9 Bar',
      );
      final qMulti = const QuizQuestion(
        id: 't2',
        categories: ['coffee_beans'],
        difficulty: 'Intermediate',
        type: 'multiSelect',
        prompt: 'Enemies of coffee?',
        options: ['Oxygen', 'Heat', 'Valve'],
        correctIndices: [0, 1],
        explanation: 'Oxygen & heat',
      );
      final qMatch = const QuizQuestion(
        id: 't3',
        categories: ['coffee_equipment'],
        difficulty: 'Beginner',
        type: 'matchPairs',
        prompt: 'Match',
        pairs: [
          MatchPair(left: 'PID', right: 'Temp'),
          MatchPair(left: 'OPV', right: 'Pressure'),
        ],
        explanation: 'Exact pairs',
      );
      final qOrder = const QuizQuestion(
        id: 't4',
        categories: ['milk_steaming'],
        difficulty: 'Beginner',
        type: 'orderSteps',
        prompt: 'Order',
        correctOrder: ['Purge', 'Stretch', 'Roll'],
        explanation: 'Order matters',
      );

      final result = QuizScorer.scoreSession(
        config: const QuizSessionConfig(
          categoryId: 'random_mixed',
          categoryName: 'Test Exam',
          mode: QuizMode.exam,
        ),
        questions: [qSingle, qMulti, qMatch, qOrder],
        answers: {
          't1': const QuizUserAnswer(selectedIndex: 1), // right
          't2': const QuizUserAnswer(selectedIndices: [1, 0]), // right (order-independent)
          't3': const QuizUserAnswer(
              matchedPairs: {'PID': 'Temp', 'OPV': 'Pressure'}), // right
          't4': const QuizUserAnswer(skipped: true), // skipped
        },
        durationSeconds: 95,
      );

      expect(result.totalQuestions, 4);
      expect(result.correctCount, 3);
      expect(result.incorrectCount, 0);
      expect(result.skippedCount, 1);
      expect(result.scorePercent, 75.0);
      expect(result.passed, isTrue);
    });
  });

  group('Spaced Repetition Flashcard Engine Tests', () {
    test('Advances intervals on Known and resets immediately on Difficult', () {
      final t0 = DateTime(2026, 12, 26, 10, 0);
      final r1 = SpacedRepetitionEngine.schedule(
        cardId: 'fc01',
        deckId: 'deck_terminology',
        isKnown: true,
        now: t0,
      );
      expect(r1.status, 'known');
      expect(r1.intervalDays, 1);
      expect(r1.repetitions, 1);

      final r2 = SpacedRepetitionEngine.schedule(
        cardId: 'fc01',
        deckId: 'deck_terminology',
        previous: r1,
        isKnown: true,
        now: t0,
      );
      expect(r2.intervalDays, 3);
      expect(r2.repetitions, 2);

      final hard = SpacedRepetitionEngine.schedule(
        cardId: 'fc01',
        deckId: 'deck_terminology',
        previous: r2,
        isKnown: false,
        now: t0,
      );
      expect(hard.status, 'difficult');
      expect(hard.intervalDays, 0);
      expect(hard.repetitions, 0);
    });
  });
}
