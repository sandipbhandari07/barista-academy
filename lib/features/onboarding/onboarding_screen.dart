import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptic_service.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/coffee_media.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    (
      image: 'assets/images/hero_barista.jpg',
      eyebrow: 'BARISTA ACADEMY',
      title: 'Learn Coffee.\nMaster Skills.',
      body:
          'A clean, 100% offline barista training academy crafted to guide you from beginner to specialty coffee professional — with no account or internet required.',
    ),
    (
      image: 'assets/images/espresso_extraction.jpg',
      eyebrow: '13 ACADEMY MODULES',
      title: 'From Coffee Cherry\nto 9-Bar Espresso',
      body:
          'Explore interactive diagrams, roast curves, grind comparisons, milk steaming science, latte art steps, water chemistry, and 64 standardized café recipes.',
    ),
    (
      image: 'assets/images/latte_art_gallery.jpg',
      eyebrow: 'OFFLINE AI COACH & EXAMS',
      title: 'Ask Anything Offline.\nPractice Daily.',
      body:
          'Chat with the built-in offline Barista AI Coach with visual figures, test yourself across 15 quiz categories, and revise with spaced-repetition flashcards.',
    ),
    (
      image: 'assets/images/espresso_equipment.jpg',
      eyebrow: 'PRECISION BAR TOOLS',
      title: 'Calculators, Timers\n& Troubleshooting',
      body:
          'Dial in recipes with Espresso, Brew Ratio, and Milk Calculators, Guided Brew Timers, Grind Guides, and instant shot troubleshooting — all saved locally.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    HapticService.medium();
    await ref.read(settingsProvider.notifier).setOnboardingCompleted(true);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.mistBackground(isDark)),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    const AppLogo(size: 36, borderRadius: 11),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppStrings.appName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _finish,
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) {
                    HapticService.selection();
                    setState(() => _page = i);
                  },
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 520,
                                maxHeight: 260,
                              ),
                              child: AspectRatio(
                                aspectRatio: 16 / 10,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(26),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.10),
                                        blurRadius: 24,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: CoffeeMedia(
                                    assetPath: slide.image,
                                    borderRadius: BorderRadius.circular(26),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.secondary
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              slide.eyebrow,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.secondary,
                                letterSpacing: 0.9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(slide.title,
                              style: theme.textTheme.displayLarge),
                          const SizedBox(height: 12),
                          Text(slide.body, style: theme.textTheme.bodyLarge),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
                child: Row(
                  children: [
                    Row(
                      children: List.generate(_slides.length, (i) {
                        final active = i == _page;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          margin: const EdgeInsets.only(right: 6),
                          height: 7,
                          width: active ? 24 : 7,
                          decoration: BoxDecoration(
                            color: active
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () {
                        if (isLast) {
                          _finish();
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                          );
                        }
                      },
                      icon: Icon(
                        isLast
                            ? Icons.arrow_forward_rounded
                            : Icons.arrow_forward_rounded,
                        size: 18,
                      ),
                      label: Text(isLast ? 'Get Started' : 'Next'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
