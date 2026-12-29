import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/quiz_models.dart';
import '../../features/ai_chat/barista_ai_chat_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/learn/brewing_methods_screen.dart';
import '../../features/learn/equipment_hub_screen.dart';
import '../../features/learn/latte_art_studio_screen.dart';
import '../../features/learn/learn_screen.dart';
import '../../features/learn/lesson_detail_screen.dart';
import '../../features/learn/module_detail_screen.dart';
import '../../features/learn/recipe_detail_screen.dart';
import '../../features/learn/recipes_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/practice/flashcard_study_screen.dart';
import '../../features/practice/flashcards_screen.dart';
import '../../features/practice/practice_screen.dart';
import '../../features/practice/quiz_config_screen.dart';
import '../../features/practice/quiz_results_screen.dart';
import '../../features/practice/quiz_session_screen.dart';
import '../../features/progress/achievements_screen.dart';
import '../../features/progress/backup_restore_screen.dart';
import '../../features/progress/bookmarks_screen.dart';
import '../../features/progress/progress_screen.dart';
import '../../features/progress/settings_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/tools/barista_timer_screen.dart';
import '../../features/tools/coffee_water_calculator_screen.dart';
import '../../features/tools/espresso_calculator_screen.dart';
import '../../features/tools/grind_size_guide_screen.dart';
import '../../features/tools/milk_calculator_screen.dart';
import '../../features/tools/tools_screen.dart';
import '../../features/tools/troubleshooting_screen.dart';
import '../../features/tools/unit_converter_screen.dart';
import '../../providers/app_providers.dart';
import '../constants/app_strings.dart';
import '../utils/haptic_service.dart';

class AppShellScaffold extends ConsumerWidget {
  const AppShellScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(settingsProvider).languageCode;
    final theme = Theme.of(context);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          border: Border(
            top: BorderSide(color: theme.colorScheme.outline, width: 0.9),
          ),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (idx) {
            HapticService.selection();
            navigationShell.goBranch(
              idx,
              initialLocation: idx == navigationShell.currentIndex,
            );
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: AppStrings.tr('nav_home', lang),
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book_rounded),
              label: AppStrings.tr('nav_learn', lang),
            ),
            const NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined),
              selectedIcon: Icon(Icons.auto_awesome_rounded),
              label: 'AI Coach',
            ),
            NavigationDestination(
              icon: const Icon(Icons.quiz_outlined),
              selectedIcon: const Icon(Icons.quiz_rounded),
              label: AppStrings.tr('nav_practice', lang),
            ),
            NavigationDestination(
              icon: const Icon(Icons.calculate_outlined),
              selectedIcon: const Icon(Icons.calculate_rounded),
              label: AppStrings.tr('nav_tools', lang),
            ),
          ],
        ),
      ),
    );
  }
}

GoRouter createAppRouter({required bool showOnboarding}) {
  return GoRouter(
    initialLocation: showOnboarding ? '/onboarding' : '/home',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/search',
        builder: (_, __) => const SearchScreen(),
      ),
      GoRoute(
        path: '/progress',
        builder: (_, __) => const ProgressScreen(),
        routes: [
          GoRoute(
            path: 'achievements',
            builder: (_, __) => const AchievementsScreen(),
          ),
          GoRoute(
            path: 'bookmarks',
            builder: (_, __) => const BookmarksScreen(),
          ),
          GoRoute(
            path: 'settings',
            builder: (_, __) => const SettingsScreen(),
          ),
          GoRoute(
            path: 'backup',
            builder: (_, __) => const BackupRestoreScreen(),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShellScaffold(navigationShell: navigationShell),
        branches: [
          // Tab 0: Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, __) => const HomeScreen(),
              ),
            ],
          ),
          // Tab 1: Learn
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/learn',
                builder: (_, __) => const LearnScreen(),
                routes: [
                  GoRoute(
                    path: 'module/:id',
                    builder: (_, state) => ModuleDetailScreen(
                      moduleId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'lesson/:id',
                    builder: (_, state) => LessonDetailScreen(
                      lessonId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'equipment',
                    builder: (_, __) => const EquipmentHubScreen(),
                  ),
                  GoRoute(
                    path: 'latte-art',
                    builder: (_, __) => const LatteArtStudioScreen(),
                  ),
                  GoRoute(
                    path: 'recipes',
                    builder: (_, __) => const RecipesScreen(),
                  ),
                  GoRoute(
                    path: 'recipe/:id',
                    builder: (_, state) => RecipeDetailScreen(
                      recipeId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'brewing',
                    builder: (_, __) => const BrewingMethodsScreen(),
                  ),
                ],
              ),
            ],
          ),
          // Tab 2: AI Coach (directly in bottom navbar!)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/ai-chat',
                builder: (_, __) => const BaristaAiChatScreen(),
              ),
            ],
          ),
          // Tab 3: Practice
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/practice',
                builder: (_, __) => const PracticeScreen(),
                routes: [
                  GoRoute(
                    path: 'config/:id',
                    builder: (_, state) => QuizConfigScreen(
                      categoryId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'session',
                    builder: (_, state) {
                      final cfg = state.extra as QuizSessionConfig? ??
                          const QuizSessionConfig(
                            categoryId: 'random_mixed',
                            categoryName: 'Barista Practice Quiz',
                            mode: QuizMode.practice,
                          );
                      return QuizSessionScreen(config: cfg);
                    },
                  ),
                  GoRoute(
                    path: 'results',
                    builder: (_, state) => QuizResultsScreen(
                      payload: state.extra as QuizResultsPayload,
                    ),
                  ),
                  GoRoute(
                    path: 'flashcards',
                    builder: (_, __) => const FlashcardsScreen(),
                    routes: [
                      GoRoute(
                        path: ':deckId',
                        builder: (_, state) => FlashcardStudyScreen(
                          deckId: state.pathParameters['deckId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Tab 4: Tools
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tools',
                builder: (_, __) => const ToolsScreen(),
                routes: [
                  GoRoute(
                    path: 'espresso-calc',
                    builder: (_, __) => const EspressoCalculatorScreen(),
                  ),
                  GoRoute(
                    path: 'coffee-water-calc',
                    builder: (_, __) => const CoffeeWaterCalculatorScreen(),
                  ),
                  GoRoute(
                    path: 'milk-calc',
                    builder: (_, __) => const MilkCalculatorScreen(),
                  ),
                  GoRoute(
                    path: 'grind-guide',
                    builder: (_, __) => const GrindSizeGuideScreen(),
                  ),
                  GoRoute(
                    path: 'troubleshooting',
                    builder: (_, __) => const TroubleshootingScreen(),
                  ),
                  GoRoute(
                    path: 'unit-converter',
                    builder: (_, __) => const UnitConverterScreen(),
                  ),
                  GoRoute(
                    path: 'timer',
                    builder: (_, __) => const BaristaTimerScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
