/// Precision coffee calculation engine used by all interactive calculators
/// and verified by automated unit tests.
class EspressoResult {
  const EspressoResult({
    required this.doseGrams,
    required this.yieldGrams,
    required this.ratio,
    required this.extractionSeconds,
    required this.styleLabel,
    required this.diagnosis,
    required this.tastingNotes,
  });

  final double doseGrams;
  final double yieldGrams;
  final double ratio;
  final int extractionSeconds;
  final String styleLabel;
  final String diagnosis;
  final String tastingNotes;
}

class MilkCalcResult {
  const MilkCalcResult({
    required this.cupSizeMl,
    required this.espressoMl,
    required this.coldMilkToPourMl,
    required this.expectedFoamPercent,
    required this.targetTempC,
    required this.recommendedPitcher,
  });

  final double cupSizeMl;
  final double espressoMl;
  final double coldMilkToPourMl;
  final int expectedFoamPercent;
  final String targetTempC;
  final String recommendedPitcher;
}

class CoffeeMath {
  CoffeeMath._();

  /// Computes espresso brew ratio, style classification, and extraction guidance.
  static EspressoResult analyzeEspresso({
    required double doseGrams,
    required double yieldGrams,
    required int extractionSeconds,
  }) {
    final safeDose = (!doseGrams.isFinite || doseGrams <= 0) ? 18.0 : doseGrams;
    final safeYield =
        (!yieldGrams.isFinite || yieldGrams <= 0) ? 36.0 : yieldGrams;
    final safeSeconds = extractionSeconds < 0 ? 0 : extractionSeconds;
    final ratio = safeYield / safeDose;

    final String styleLabel;
    final String tastingNotes;
    if (ratio < 1.75) {
      styleLabel = 'Ristretto';
      tastingNotes = 'Syrupy heavy body, intense cocoa sweetness, punchy aroma, lower bitterness.';
    } else if (ratio <= 2.25) {
      styleLabel = 'Normale (Classic Specialty)';
      tastingNotes = 'Balanced sweetness, vibrant caramel clarity, velvety crema, versatile for solo or milk.';
    } else if (ratio <= 2.75) {
      styleLabel = 'Standard Café Espresso (1:2.5)';
      tastingNotes = 'Mild acidity, medium sweetness, smooth dark-chocolate finish (training manual standard).';
    } else {
      styleLabel = 'Lungo';
      tastingNotes = 'Longer lighter body, heightened aromatics, watch for astringency if pulled too fine.';
    }

    final String diagnosis;
    if (safeSeconds < 21) {
      diagnosis = 'Fast shot ($safeSeconds s) — likely under-extracted & sour. Grind finer (while burrs run), purge retention, and aim for 25–30 s.';
    } else if (safeSeconds <= 32) {
      diagnosis = 'Optimal time window ($safeSeconds s) — stir thoroughly and taste for balanced sweetness. Starting guideline; fine-tune by palate!';
    } else {
      diagnosis = 'Slow shot ($safeSeconds s) — risk of bitter, dry over-extraction. Grind slightly coarser and re-time toward 25–30 s.';
    }

    return EspressoResult(
      doseGrams: safeDose,
      yieldGrams: safeYield,
      ratio: ratio,
      extractionSeconds: safeSeconds,
      styleLabel: styleLabel,
      diagnosis: diagnosis,
      tastingNotes: tastingNotes,
    );
  }

  /// Given coffee grams and ratio (e.g. 16 for 1:16), returns required water in ml.
  static double waterForCoffee(double coffeeGrams, double ratio) {
    if (!coffeeGrams.isFinite || !ratio.isFinite || coffeeGrams <= 0 || ratio <= 0) {
      return 0;
    }
    return coffeeGrams * ratio;
  }

  /// Given water ml and ratio (e.g. 16 for 1:16), returns required coffee in grams.
  static double coffeeForWater(double waterMl, double ratio) {
    if (!waterMl.isFinite || !ratio.isFinite || waterMl <= 0 || ratio <= 0) {
      return 0;
    }
    return waterMl / ratio;
  }

  /// Extraction Yield % = (Beverage Weight × TDS %) ÷ Dry Coffee Dose.
  static double extractionYieldPercent({
    required double doseGrams,
    required double beverageWeightGrams,
    required double tdsPercent,
  }) {
    if (!doseGrams.isFinite ||
        !beverageWeightGrams.isFinite ||
        !tdsPercent.isFinite ||
        doseGrams <= 0 ||
        beverageWeightGrams < 0 ||
        tdsPercent < 0) {
      return 0;
    }
    return (beverageWeightGrams * tdsPercent) / doseGrams;
  }

  /// Calculates exact cold milk to pour into pitcher accounting for steam stretch expansion.
  static MilkCalcResult calculateMilk({
    required double cupSizeOz,
    required double espressoMl,
    required int foamPercent,
    String targetTempC = '55–65 °C',
  }) {
    final safeCupOz =
        (!cupSizeOz.isFinite || cupSizeOz <= 0) ? 8.0 : cupSizeOz.clamp(2.0, 32.0);
    final safeEspresso =
        (!espressoMl.isFinite || espressoMl < 0) ? 0.0 : espressoMl.clamp(0.0, 180.0);
    final safeFoam = foamPercent.clamp(0, 80);

    final cupMl = ozToMl(safeCupOz);
    final headroomMl = (cupMl * 0.08).clamp(8.0, 25.0);
    final availableForSteamedMilk =
        (cupMl - safeEspresso - headroomMl).clamp(30.0, 600.0);
    // Cold milk expands roughly by foamPercent% during stretching + ~5% steam condensate
    final expansionFactor = 1.0 + (safeFoam / 100.0) * 0.65 + 0.05;
    final coldMilk =
        (availableForSteamedMilk / expansionFactor).clamp(30.0, 500.0);

    final String pitcher;
    if (coldMilk <= 130) {
      pitcher = '12 oz (350 ml) Pitcher';
    } else if (coldMilk <= 240) {
      pitcher = '16–20 oz (500–600 ml) Pitcher';
    } else {
      pitcher = '24–32 oz (700–950 ml) Pitcher';
    }

    return MilkCalcResult(
      cupSizeMl: cupMl,
      espressoMl: safeEspresso,
      coldMilkToPourMl: coldMilk,
      expectedFoamPercent: safeFoam,
      targetTempC: targetTempC,
      recommendedPitcher: pitcher,
    );
  }

  // Unit conversions (matching manual standards: 1 fl oz = 29.6 ml, 1 oz = 28.35 g)
  static double gramsToOunces(double g) => g / 28.3495;
  static double ouncesToGrams(double oz) => oz * 28.3495;
  static double mlToOz(double ml) => ml / 29.5735;
  static double ozToMl(double oz) => oz * 29.5735;
  static double celsiusToFahrenheit(double c) => (c * 9.0 / 5.0) + 32.0;
  static double fahrenheitToCelsius(double f) => (f - 32.0) * 5.0 / 9.0;
  static double barToPsi(double bar) => bar * 14.5038;
  static double psiToBar(double psi) => psi / 14.5038;
}
