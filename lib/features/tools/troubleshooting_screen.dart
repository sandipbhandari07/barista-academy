import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../providers/app_providers.dart';

class TroubleshootingScreen extends ConsumerStatefulWidget {
  const TroubleshootingScreen({super.key});

  @override
  ConsumerState<TroubleshootingScreen> createState() =>
      _TroubleshootingScreenState();
}

class _TroubleshootingScreenState extends ConsumerState<TroubleshootingScreen> {
  String _selectedCat = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final guidesAsync = ref.watch(troubleshootingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Troubleshooting Assistant')),
      body: guidesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (guides) {
          final cats = ['All', ...guides.map((g) => g.category).toSet()];
          final filtered = _selectedCat == 'All'
              ? guides
              : guides.where((g) => g.category == _selectedCat).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              Text(
                'Select the exact flavor, extraction, or milk problem you are experiencing for prioritized bar fixes:',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: cats.map((c) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: _selectedCat == c,
                        onSelected: (_) {
                          HapticService.selection();
                          setState(() => _selectedCat = c);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),
              ...filtered.map((g) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: ExpansionTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.cherryRoast.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.build_circle_rounded,
                            color: AppColors.cherryRoast),
                      ),
                      title: Text(g.title, style: theme.textTheme.titleSmall),
                      subtitle: Text(
                        '${g.category} • ${g.severity}',
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: AppColors.caramel),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Sensory & Visual Clues',
                                  style: theme.textTheme.labelLarge),
                              const SizedBox(height: 4),
                              Text(g.sensoryClues,
                                  style: theme.textTheme.bodySmall),
                              const SizedBox(height: 12),
                              Text('Likely Root Causes',
                                  style: theme.textTheme.labelLarge
                                      ?.copyWith(color: AppColors.cherryRoast)),
                              const SizedBox(height: 4),
                              ...g.likelyCauses.map((c) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text('• $c',
                                        style: theme.textTheme.bodySmall),
                                  )),
                              const SizedBox(height: 12),
                              Text('Prioritized Bar Adjustments',
                                  style: theme.textTheme.labelLarge
                                      ?.copyWith(color: AppColors.matchaSage)),
                              const SizedBox(height: 4),
                              ...List.generate(
                                g.adjustments.length,
                                (i) => Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: Text('${i + 1}. ${g.adjustments[i]}',
                                      style: theme.textTheme.bodyMedium),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.caramel.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Target Benchmark: ${g.targetMetrics}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
