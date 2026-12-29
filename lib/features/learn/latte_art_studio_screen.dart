import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../data/models/learning_models.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/coffee_media.dart';

class LatteArtStudioScreen extends ConsumerWidget {
  const LatteArtStudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final artAsync = ref.watch(latteArtProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Latte Art Studio')),
      body: artAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (patterns) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              CoffeeMedia(
                assetPath: 'assets/images/latte_art_gallery.jpg',
                height: 170,
                width: double.infinity,
                borderRadius: BorderRadius.circular(20),
              ),
              const SizedBox(height: 14),
              Text(
                'Tap any pattern below for cup tilt angle, milk microfoam spec, pouring speed, mistakes, and practice drills.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: patterns.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.84,
                ),
                itemBuilder: (context, i) {
                  final p = patterns[i];
                  return InkWell(
                    onTap: () {
                      HapticService.light();
                      _openPatternSheet(context, p);
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CoffeeMedia(
                              assetPath: p.svg,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.caramel
                                        .withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    p.difficulty,
                                    style: const TextStyle(
                                      color: AppColors.caramel,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  p.name,
                                  style: theme.textTheme.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _openPatternSheet(BuildContext context, LatteArtPattern p) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.86,
        maxChildSize: 0.95,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          children: [
            CoffeeMedia(
              assetPath: p.svg,
              height: 180,
              fit: BoxFit.contain,
              borderRadius: BorderRadius.circular(18),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                    child: Text(p.name, style: theme.textTheme.headlineMedium)),
                Chip(label: Text(p.difficulty)),
              ],
            ),
            const SizedBox(height: 12),
            _specTile(theme, Icons.water_drop_rounded, 'Milk Texture', p.milkTexture),
            _specTile(theme, Icons.rotate_90_degrees_ccw_rounded, 'Cup Positioning', p.cupPositioning),
            _specTile(theme, Icons.height_rounded, 'Pouring Angle & Height', p.pouringAngle),
            _specTile(theme, Icons.speed_rounded, 'Pouring Speed', p.pouringSpeed),
            const SizedBox(height: 14),
            Text('Step-by-Step Choreography', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ...List.generate(
              p.steps.length,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('${i + 1}. ${p.steps[i]}',
                    style: theme.textTheme.bodyMedium),
              ),
            ),
            const SizedBox(height: 12),
            Text('Common Mistakes',
                style: theme.textTheme.titleSmall
                    ?.copyWith(color: AppColors.cherryRoast)),
            const SizedBox(height: 6),
            ...p.commonMistakes.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $m', style: theme.textTheme.bodyMedium),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.matchaSage.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recommended Practice Drill',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(color: AppColors.matchaSage)),
                  const SizedBox(height: 4),
                  Text(p.practiceExercise, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _specTile(ThemeData theme, IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.caramel),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: theme.textTheme.bodyMedium,
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
