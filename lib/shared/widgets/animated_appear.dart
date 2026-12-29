import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/app_providers.dart';

/// Smooth, low-overhead entrance animation that automatically respects the user's
/// Animations Toggle setting for accessibility and low-end Android devices.
class AnimatedAppear extends ConsumerWidget {
  const AnimatedAppear({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.slideY = 0.08,
  });

  final Widget child;
  final int delayMs;
  final double slideY;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(settingsProvider).animationsEnabled;
    if (!enabled) return child;

    return child
        .animate(delay: Duration(milliseconds: delayMs))
        .fadeIn(duration: 320.ms, curve: Curves.easeOutCubic)
        .slideY(
          begin: slideY,
          end: 0,
          duration: 340.ms,
          curve: Curves.easeOutCubic,
        );
  }
}
