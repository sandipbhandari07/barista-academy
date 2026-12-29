import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/app_providers.dart';
import '../learn/interactive_diagrams.dart';

class GrindSizeGuideScreen extends ConsumerStatefulWidget {
  const GrindSizeGuideScreen({super.key});

  @override
  ConsumerState<GrindSizeGuideScreen> createState() =>
      _GrindSizeGuideScreenState();
}

class _GrindSizeGuideScreenState extends ConsumerState<GrindSizeGuideScreen> {
  String _selectedId = 'bm_v60';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brewAsync = ref.watch(brewingMethodsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Grind Size Visual Guide')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          const GrindSizeComparisonWidget(),
          const SizedBox(height: 18),
          Text('Lookup by Brewing Method', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          brewAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
            data: (methods) {
              final active = methods
                      .where((m) => m.id == _selectedId)
                      .firstOrNull ??
                  methods.first;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: methods.map((m) {
                      return ChoiceChip(
                        label: Text(m.name.split(' (').first),
                        selected: m.id == active.id,
                        onSelected: (_) => setState(() => _selectedId = m.id),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(active.name, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Text('Recommended Grind: ${active.grindSize}',
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(color: AppColors.caramel)),
                          const SizedBox(height: 6),
                          Text('Brew Ratio: ${active.ratio}'),
                          Text('Water Temp: ${active.waterTemp}'),
                          Text('Target Brew Time: ${active.brewTime}'),
                          const Divider(height: 20),
                          Text('How to Adjust:',
                              style: theme.textTheme.titleSmall),
                          const SizedBox(height: 4),
                          const Text(
                              '• Tastes SOUR / runs too FAST → Turn burrs FINER (while spinning) & purge.'),
                          const Text(
                              '• Tastes BITTER / runs too SLOW → Turn burrs COARSER & purge.'),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
