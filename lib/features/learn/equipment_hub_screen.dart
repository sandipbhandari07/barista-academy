import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../data/models/learning_models.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/coffee_media.dart';

class EquipmentHubScreen extends ConsumerStatefulWidget {
  const EquipmentHubScreen({super.key});

  @override
  ConsumerState<EquipmentHubScreen> createState() => _EquipmentHubScreenState();
}

class _EquipmentHubScreenState extends ConsumerState<EquipmentHubScreen> {
  String _selectedCat = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eqAsync = ref.watch(equipmentProvider);
    final progress = ref.watch(progressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Barista Equipment Guide')),
      body: eqAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          final cats = ['All', ...items.map((e) => e.category).toSet()];
          final filtered = _selectedCat == 'All'
              ? items
              : items.where((e) => e.category == _selectedCat).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: cats
                      .map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c),
                            selected: _selectedCat == c,
                            onSelected: (_) {
                              HapticService.selection();
                              setState(() => _selectedCat = c);
                            },
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 14),
              ...filtered.map((item) {
                final bookmarked = progress.bookmarks.any(
                  (b) => b.itemId == item.id && b.itemType == 'equipment',
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _showDetail(context, item),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            CoffeeMedia(
                              assetPath: item.svg,
                              width: 96,
                              height: 76,
                              fit: BoxFit.contain,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.category.toUpperCase(),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: AppColors.caramel,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(item.name,
                                      style: theme.textTheme.titleMedium),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.purpose,
                                    style: theme.textTheme.bodySmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                HapticService.selection();
                                ref
                                    .read(progressProvider.notifier)
                                    .toggleBookmark(
                                      itemId: item.id,
                                      itemType: 'equipment',
                                      title: item.name,
                                      subtitle: item.category,
                                    );
                              },
                              icon: Icon(
                                bookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_outline_rounded,
                                color: bookmarked ? AppColors.caramel : null,
                              ),
                            ),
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

  void _showDetail(BuildContext context, EquipmentItem item) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          children: [
            CoffeeMedia(
              assetPath: item.svg,
              height: 170,
              fit: BoxFit.contain,
              borderRadius: BorderRadius.circular(18),
            ),
            const SizedBox(height: 14),
            Text(item.category.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.caramel, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(item.name, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 14),
            _infoBlock(theme, 'Purpose', item.purpose),
            const SizedBox(height: 12),
            Text('How to Use It', style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            ...List.generate(
              item.howToUse.length,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('${i + 1}. ${item.howToUse[i]}',
                    style: theme.textTheme.bodyMedium),
              ),
            ),
            const SizedBox(height: 12),
            _infoBlock(theme, 'Correct Handling', item.correctHandling),
            const SizedBox(height: 12),
            _infoBlock(theme, 'Cleaning & Sanitation', item.cleaningMethod),
            const SizedBox(height: 12),
            Text('Common Mistakes to Avoid',
                style: theme.textTheme.titleSmall
                    ?.copyWith(color: AppColors.cherryRoast)),
            const SizedBox(height: 6),
            ...item.commonMistakes.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text('• $m', style: theme.textTheme.bodyMedium),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoBlock(ThemeData theme, String label, String body) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(body, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
