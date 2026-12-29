import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/animated_appear.dart';
import '../../shared/widgets/coffee_media.dart';
import '../../shared/widgets/section_header.dart';

class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  String _selectedLevel = 'All';

  static const _levels = [
    'All',
    'Beginner',
    'Intermediate',
    'Advanced',
    'Professional',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final modulesAsync = ref.watch(modulesProvider);
    final progress = ref.watch(progressProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Barista Academy'),
        actions: [
          IconButton(
            tooltip: 'Search Curriculum',
            onPressed: () => context.push('/search'),
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push('/progress/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: modulesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (modules) {
          final filtered = _selectedLevel == 'All'
              ? modules
              : modules.where((m) => m.level == _selectedLevel).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              // Interactive Specialty Hubs Strip
              const SectionHeader(
                title: 'Interactive Libraries',
                subtitle: 'Hands-on visual guides, 64 recipes & studios',
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 128,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _HubShortcutCard(
                      title: '64 Café Recipes',
                      subtitle: 'Scalable manual',
                      icon: Icons.menu_book_rounded,
                      color: AppColors.caramel,
                      onTap: () => context.push('/learn/recipes'),
                    ),
                    const SizedBox(width: 10),
                    _HubShortcutCard(
                      title: 'Equipment Guide',
                      subtitle: '12 bar tools',
                      icon: Icons.precision_manufacturing_rounded,
                      color: AppColors.slateWater,
                      onTap: () => context.push('/learn/equipment'),
                    ),
                    const SizedBox(width: 10),
                    _HubShortcutCard(
                      title: 'Latte Art Studio',
                      subtitle: '8 pour patterns',
                      icon: Icons.favorite_rounded,
                      color: AppColors.cherryRoast,
                      onTap: () => context.push('/learn/latte-art'),
                    ),
                    const SizedBox(width: 10),
                    _HubShortcutCard(
                      title: 'Brewing Methods',
                      subtitle: '10 manual brewers',
                      icon: Icons.filter_alt_rounded,
                      color: AppColors.matchaSage,
                      onTap: () => context.push('/learn/brewing'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Filter Chips
              const SectionHeader(
                title: '13 Academy Modules',
                subtitle: 'Complete path from coffee cherry to café mastery',
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _levels.map((lvl) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(lvl),
                        selected: _selectedLevel == lvl,
                        onSelected: (_) {
                          HapticService.selection();
                          setState(() => _selectedLevel = lvl);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // Module Cards
              ...List.generate(filtered.length, (idx) {
                final mod = filtered[idx];
                final doneCount = mod.lessons
                    .where((l) => progress.completedLessonIds.contains(l.id))
                    .length;
                final total = mod.lessons.length;
                final pct = total == 0 ? 0.0 : doneCount / total;
                final completed = total > 0 && doneCount == total;

                return AnimatedAppear(
                  delayMs: (idx * 35).clamp(0, 280),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: InkWell(
                      onTap: () {
                        HapticService.light();
                        context.push('/learn/module/${mod.id}');
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                CoffeeMedia(
                                  assetPath: mod.heroImage,
                                  height: 126,
                                  width: double.infinity,
                                ),
                                Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.black.withValues(alpha: 0.15),
                                          Colors.black.withValues(alpha: 0.72),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 14,
                                  top: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.espressoBrown
                                          .withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'MODULE ${mod.number.toString().padLeft(2, '0')} • ${mod.level.toUpperCase()}',
                                      style: const TextStyle(
                                        color: AppColors.latteBeige,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ),
                                ),
                                if (completed)
                                  Positioned(
                                    right: 12,
                                    top: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.matchaSage,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.check_rounded,
                                              color: Colors.white, size: 14),
                                          SizedBox(width: 4),
                                          Text(
                                            'Completed',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  left: 14,
                                  right: 14,
                                  bottom: 12,
                                  child: Text(
                                    mod.title,
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mod.subtitle,
                                    style: theme.textTheme.bodySmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: LinearProgressIndicator(
                                            value: pct,
                                            minHeight: 7,
                                            backgroundColor: theme
                                                .colorScheme.outlineVariant,
                                            valueColor: AlwaysStoppedAnimation(
                                              completed
                                                  ? AppColors.matchaSage
                                                  : AppColors.caramel,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '$doneCount/$total lessons • ${mod.estimatedMinutes}m',
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                ],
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
}

class _HubShortcutCard extends StatelessWidget {
  const _HubShortcutCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 158,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticService.selection();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
