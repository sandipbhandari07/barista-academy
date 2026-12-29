import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/coffee_media.dart';
import 'interactive_diagrams.dart';

class RecipeDetailScreen extends ConsumerStatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  ConsumerState<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends ConsumerState<RecipeDetailScreen> {
  double _servings = 1.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recipesAsync = ref.watch(recipesProvider);
    final progress = ref.watch(progressProvider);

    return recipesAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (recipes) {
        final recipe =
            recipes.where((r) => r.id == widget.recipeId).firstOrNull;
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Recipe not found')),
          );
        }

        final isBookmarked = progress.bookmarks
            .any((b) => b.itemId == recipe.id && b.itemType == 'recipe');

        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.name),
            actions: [
              IconButton(
                onPressed: () {
                  HapticService.selection();
                  ref.read(progressProvider.notifier).toggleBookmark(
                        itemId: recipe.id,
                        itemType: 'recipe',
                        title: recipe.name,
                        subtitle: recipe.category,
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
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              CoffeeMedia(
                assetPath: recipe.image,
                height: 185,
                width: double.infinity,
                borderRadius: BorderRadius.circular(20),
              ),
              const SizedBox(height: 14),
              Text(
                '#${recipe.number.toString().padLeft(2, '0')} • ${recipe.category.toUpperCase()}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.caramel,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(recipe.name, style: theme.textTheme.displaySmall),
              const SizedBox(height: 4),
              Text(recipe.subtitle, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 14),

              // Quick Spec Grid
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      _spec('Prep Time', recipe.prepTime),
                      _spec('Cup Size', recipe.cupSize),
                      _spec('Dose', recipe.espressoDose),
                      _spec('Yield', recipe.espressoYield),
                      _spec('Milk Qty', recipe.milkQuantity),
                      _spec('Milk Temp', recipe.milkTemperature),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Drink Layer Visualizer
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Beverage Architecture',
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 12),
                      DrinkLayerVisualizerWidget(layers: recipe.layers),
                    ],
                  ),
                ),
              ),

              // Interactive Recipe Measurement Scaler
              if (recipe.scalableBase.isNotEmpty) ...[
                const SizedBox(height: 14),
                Card(
                  color: theme.colorScheme.secondaryContainer
                      .withValues(alpha: 0.35),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calculate_rounded,
                                color: AppColors.caramel, size: 20),
                            const SizedBox(width: 8),
                            Text('Interactive Recipe Scaler',
                                style: theme.textTheme.titleSmall),
                            const Spacer(),
                            Text(
                              '${_servings == _servings.roundToDouble() ? _servings.round() : _servings.toStringAsFixed(1)}×',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.caramel,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _servings,
                          min: 0.5,
                          max: 6.0,
                          divisions: 11,
                          activeColor: AppColors.caramel,
                          onChanged: (v) {
                            HapticService.selection();
                            setState(() => _servings = v);
                          },
                        ),
                        ...recipe.scalableBase.map((ing) {
                          final scaled = ing.amount * _servings;
                          final formatted = scaled == scaled.roundToDouble()
                              ? scaled.round().toString()
                              : scaled.toStringAsFixed(1);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(ing.name,
                                    style: theme.textTheme.bodyMedium),
                                Text(
                                  '$formatted ${ing.unit}',
                                  style: theme.textTheme.titleSmall
                                      ?.copyWith(color: AppColors.caramel),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 14),
              _listCard(theme, 'Ingredients', Icons.checklist_rounded,
                  recipe.ingredients),
              const SizedBox(height: 12),
              _listCard(theme, 'Required Tools & Equipment',
                  Icons.build_outlined, recipe.equipment),
              const SizedBox(height: 12),

              // Steps
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Step-by-Step Preparation',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      ...List.generate(
                        recipe.steps.length,
                        (i) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: theme.colorScheme.primary,
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    color: theme.colorScheme.onPrimary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(recipe.steps[i],
                                    style: theme.textTheme.bodyLarge),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Serving Standard',
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(recipe.servingStandard,
                          style: theme.textTheme.bodyMedium),
                      if (recipe.baristaNotes.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        ...recipe.baristaNotes.map(
                          (n) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text('Note: $n',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.caramel,
                                  fontStyle: FontStyle.italic,
                                )),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),
              _listCard(theme, 'Popular Variations', Icons.auto_awesome_rounded,
                  recipe.variations),
              const SizedBox(height: 12),
              _listCard(theme, 'Common Mistakes to Avoid',
                  Icons.warning_amber_rounded, recipe.commonMistakes),
            ],
          ),
        );
      },
    );
  }

  Widget _spec(String label, String value) {
    return SizedBox(
      width: 135,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.caramel,
              )),
          const SizedBox(height: 2),
          Text(value,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _listCard(
    ThemeData theme,
    String title,
    IconData icon,
    List<String> items,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.caramel, size: 19),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 8),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• $item', style: theme.textTheme.bodyMedium),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
