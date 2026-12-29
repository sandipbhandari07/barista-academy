import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../shared/widgets/animated_appear.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  static const _tools = [
    (
      title: 'Espresso Calculator',
      subtitle: 'Dose, yield, brew ratio, time presets & live extraction diagnosis',
      icon: Icons.local_cafe_rounded,
      color: AppColors.caramel,
      route: '/tools/espresso-calc',
    ),
    (
      title: 'Coffee-to-Water Calculator',
      subtitle: 'Filter & immersion brew ratio math with automatic 3× bloom water',
      icon: Icons.water_drop_rounded,
      color: AppColors.slateWater,
      route: '/tools/coffee-water-calc',
    ),
    (
      title: 'Milk Pitching Calculator',
      subtitle: 'Exact cold milk ml to pour by cup size, espresso shot & foam %',
      icon: Icons.opacity_rounded,
      color: Color(0xFF4B89B8),
      route: '/tools/milk-calc',
    ),
    (
      title: 'Grind Size Visual Guide',
      subtitle: 'Select any brew method for micron range, texture & dial-in direction',
      icon: Icons.grain_rounded,
      color: Color(0xFF9E7752),
      route: '/tools/grind-guide',
    ),
    (
      title: 'Troubleshooting Assistant',
      subtitle: 'Diagnose sour, bitter, watery, channeling, bubbly milk & latte art',
      icon: Icons.build_circle_rounded,
      color: AppColors.cherryRoast,
      route: '/tools/troubleshooting',
    ),
    (
      title: 'Coffee Unit Converter',
      subtitle: 'Instant grams, ml, oz, °C ↔ °F & Bar ↔ PSI conversions',
      icon: Icons.swap_horiz_rounded,
      color: AppColors.matchaSage,
      route: '/tools/unit-converter',
    ),
    (
      title: 'Multi-Mode Barista Timer',
      subtitle: 'Espresso shot gauge, guided V60/AeroPress/Press & milk steaming timers',
      icon: Icons.timer_rounded,
      color: AppColors.cremaGold,
      route: '/tools/timer',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Barista Practice Tools'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push('/progress/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Text(
            'Precision offline bar utilities built for daily calibration, dialing in, and café training.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ...List.generate(_tools.length, (i) {
            final t = _tools[i];
            return AnimatedAppear(
              delayMs: i * 40,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      HapticService.light();
                      context.push(t.route);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: t.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Icon(t.icon, color: t.color, size: 25),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t.title, style: theme.textTheme.titleMedium),
                                const SizedBox(height: 3),
                                Text(t.subtitle, style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
