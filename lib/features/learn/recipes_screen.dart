import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/coffee_media.dart';

class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({super.key});

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  String _selectedCat = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recipesAsync = ref.watch(recipesProvider);
    final progress = ref.watch(progressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Café Recipe Library (64)')),
      body: recipesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (recipes) {
          final categories = ['All', ...recipes.map((r) => r.category).toSet()];
          final filtered = recipes.where((r) {
            final matchCat =
                _selectedCat == 'All' || r.category == _selectedCat;
            final q = _query.trim().toLowerCase();
            final matchQ = q.isEmpty ||
                r.name.toLowerCase().contains(q) ||
                r.subtitle.toLowerCase().contains(q) ||
                r.ingredients.any((i) => i.toLowerCase().contains(q));
            return matchCat && matchQ;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Search 64 standardized café recipes...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  children: categories.map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: _selectedCat == cat,
                        onSelected: (_) {
                          HapticService.selection();
                          setState(() => _selectedCat = cat);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final r = filtered[i];
                    final bookmarked = progress.bookmarks.any(
                      (b) => b.itemId == r.id && b.itemType == 'recipe',
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () {
                          HapticService.light();
                          context.push('/learn/recipe/${r.id}');
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                CoffeeMedia(
                                  assetPath: r.image,
                                  width: 72,
                                  height: 72,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '#${r.number.toString().padLeft(2, '0')} • ${r.category.toUpperCase()}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: AppColors.caramel,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(r.name,
                                          style: theme.textTheme.titleSmall),
                                      const SizedBox(height: 2),
                                      Text(
                                        r.subtitle,
                                        style: theme.textTheme.bodySmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${r.prepTime} • ${r.cupSize}',
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                if (bookmarked)
                                  const Icon(Icons.bookmark_rounded,
                                      color: AppColors.caramel, size: 18),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
