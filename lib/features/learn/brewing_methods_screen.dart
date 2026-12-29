import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../data/models/learning_models.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/coffee_media.dart';

class BrewingMethodsScreen extends ConsumerWidget {
  const BrewingMethodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final brewAsync = ref.watch(brewingMethodsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('10 Coffee Brewing Methods')),
      body: brewAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (methods) {
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            itemCount: methods.length,
            itemBuilder: (context, i) {
              final m = methods[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: InkWell(
                    onTap: () {
                      HapticService.light();
                      _openMethodDetail(context, m);
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          CoffeeMedia(
                            assetPath: m.svg,
                            width: 86,
                            height: 74,
                            fit: BoxFit.contain,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.type.toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.caramel,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(m.name,
                                    style: theme.textTheme.titleMedium),
                                const SizedBox(height: 4),
                                Text(
                                  '${m.ratio} • ${m.brewTime}',
                                  style: theme.textTheme.bodySmall,
                                ),
                                Text(
                                  'Grind: ${m.grindSize}',
                                  style: theme.textTheme.labelSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openMethodDetail(BuildContext context, BrewingMethodItem m) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        maxChildSize: 0.95,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            CoffeeMedia(
              assetPath: m.svg,
              height: 165,
              fit: BoxFit.contain,
              borderRadius: BorderRadius.circular(18),
            ),
            const SizedBox(height: 12),
            Text(m.type.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.caramel, fontWeight: FontWeight.w800)),
            Text(m.name, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _kv(theme, 'Grind Size', m.grindSize),
                    _kv(theme, 'Water Temp', m.waterTemp),
                    _kv(theme, 'Brew Ratio', m.ratio),
                    _kv(theme, 'Brew Time', m.brewTime),
                    _kv(theme, 'Flavor Profile', m.flavorProfile),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('Required Equipment', style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: m.equipment.map((e) => Chip(label: Text(e))).toList(),
            ),
            const SizedBox(height: 14),
            Text('Step-by-Step Brewing Technique',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ...List.generate(
              m.technique.length,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('${i + 1}. ${m.technique[i]}',
                    style: theme.textTheme.bodyMedium),
              ),
            ),
            const SizedBox(height: 12),
            Text('Troubleshooting', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            ...m.troubleshooting.map(
              (t) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Issue: ${t.issue}',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(color: AppColors.cherryRoast)),
                      const SizedBox(height: 3),
                      Text('Fix: ${t.fix}', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);
                context.push('/tools/timer');
              },
              icon: const Icon(Icons.timer_rounded),
              label: const Text('Launch Guided Barista Brew Timer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kv(ThemeData theme, String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(k,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.caramel,
                  fontWeight: FontWeight.w800,
                )),
          ),
          Expanded(child: Text(v, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}
