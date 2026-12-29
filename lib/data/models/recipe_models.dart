class DrinkLayer {
  const DrinkLayer({
    required this.label,
    required this.colorHex,
    required this.ratio,
  });

  final String label;
  final String colorHex;
  final double ratio;

  factory DrinkLayer.fromJson(Map<String, dynamic> json) => DrinkLayer(
        label: json['label'] as String? ?? '',
        colorHex: json['color'] as String? ?? '#6F4E37',
        ratio: (json['ratio'] as num? ?? 0.3).toDouble(),
      );
}

class ScalableIngredient {
  const ScalableIngredient({
    required this.name,
    required this.amount,
    required this.unit,
  });

  final String name;
  final double amount;
  final String unit;

  factory ScalableIngredient.fromJson(Map<String, dynamic> json) =>
      ScalableIngredient(
        name: json['name'] as String? ?? '',
        amount: (json['amount'] as num? ?? 0).toDouble(),
        unit: json['unit'] as String? ?? 'ml',
      );
}

class CoffeeRecipe {
  const CoffeeRecipe({
    required this.id,
    required this.number,
    required this.name,
    required this.category,
    required this.subtitle,
    required this.prepTime,
    required this.cupSize,
    required this.servingStandard,
    required this.espressoDose,
    required this.espressoYield,
    required this.milkQuantity,
    required this.milkTemperature,
    required this.ratio,
    required this.image,
    required this.vessel,
    required this.layers,
    required this.ingredients,
    required this.equipment,
    required this.steps,
    required this.baristaNotes,
    required this.variations,
    required this.commonMistakes,
    required this.scalableBase,
  });

  final String id;
  final int number;
  final String name;
  final String category;
  final String subtitle;
  final String prepTime;
  final String cupSize;
  final String servingStandard;
  final String espressoDose;
  final String espressoYield;
  final String milkQuantity;
  final String milkTemperature;
  final String ratio;
  final String image;
  final String vessel;
  final List<DrinkLayer> layers;
  final List<String> ingredients;
  final List<String> equipment;
  final List<String> steps;
  final List<String> baristaNotes;
  final List<String> variations;
  final List<String> commonMistakes;
  final List<ScalableIngredient> scalableBase;

  factory CoffeeRecipe.fromJson(Map<String, dynamic> json) => CoffeeRecipe(
        id: json['id'] as String,
        number: json['number'] as int? ?? 1,
        name: json['name'] as String,
        category: json['category'] as String? ?? 'Espresso Classics',
        subtitle: json['subtitle'] as String? ?? '',
        prepTime: json['prepTime'] as String? ?? '3 min',
        cupSize: json['cupSize'] as String? ?? '8 oz',
        servingStandard: json['servingStandard'] as String? ?? '',
        espressoDose: json['espressoDose'] as String? ?? 'N/A',
        espressoYield: json['espressoYield'] as String? ?? 'N/A',
        milkQuantity: json['milkQuantity'] as String? ?? 'N/A',
        milkTemperature: json['milkTemperature'] as String? ?? 'N/A',
        ratio: json['ratio'] as String? ?? 'Standard',
        image:
            json['image'] as String? ?? 'assets/images/espresso_classics.jpg',
        vessel: json['vessel'] as String? ?? 'cup',
        layers: (json['layers'] as List<dynamic>? ?? [])
            .map((e) => DrinkLayer.fromJson(e as Map<String, dynamic>))
            .toList(),
        ingredients:
            (json['ingredients'] as List<dynamic>? ?? []).cast<String>(),
        equipment: (json['equipment'] as List<dynamic>? ?? []).cast<String>(),
        steps: (json['steps'] as List<dynamic>? ?? []).cast<String>(),
        baristaNotes:
            (json['baristaNotes'] as List<dynamic>? ?? []).cast<String>(),
        variations: (json['variations'] as List<dynamic>? ?? []).cast<String>(),
        commonMistakes:
            (json['commonMistakes'] as List<dynamic>? ?? []).cast<String>(),
        scalableBase: (json['scalableBase'] as List<dynamic>? ?? [])
            .map((e) => ScalableIngredient.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
