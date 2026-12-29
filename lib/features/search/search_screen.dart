import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/app_providers.dart';

class _SearchResult {
  const _SearchResult({
    required this.category,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.icon,
  });

  final String category;
  final String title;
  final String subtitle;
  final String route;
  final IconData icon;
}

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';
  String _categoryFilter = 'All';

  static const _suggestions = [
    'Espresso',
    'V60',
    'Microfoam',
    'Channeling',
    'Flat White',
    'WDT',
    'Cold Brew',
    'Maillard',
    'Rosetta',
    'Alkalinity',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final modules = ref.watch(modulesProvider).valueOrNull ?? [];
    final recipes = ref.watch(recipesProvider).valueOrNull ?? [];
    final equipment = ref.watch(equipmentProvider).valueOrNull ?? [];
    final brewing = ref.watch(brewingMethodsProvider).valueOrNull ?? [];
    final quizzes = ref.watch(quizCategoriesProvider).valueOrNull ?? [];
    final troubles = ref.watch(troubleshootingProvider).valueOrNull ?? [];
    final recentSearches = ref.watch(progressProvider).recentSearches;

    final q = _query.trim().toLowerCase();
    final results = <_SearchResult>[];

    if (q.isNotEmpty) {
      // Modules, Lessons & Coffee Terminology
      for (final m in modules) {
        if (m.title.toLowerCase().contains(q) ||
            m.subtitle.toLowerCase().contains(q)) {
          results.add(_SearchResult(
            category: 'Modules',
            title: 'Module ${m.number}: ${m.title}',
            subtitle: m.subtitle,
            route: '/learn/module/${m.id}',
            icon: Icons.school_rounded,
          ));
        }
        for (final l in m.lessons) {
          if (l.title.toLowerCase().contains(q) ||
              l.subtitle.toLowerCase().contains(q) ||
              l.introduction.toLowerCase().contains(q)) {
            results.add(_SearchResult(
              category: 'Modules',
              title: l.title,
              subtitle: m.title,
              route: '/learn/lesson/${l.id}',
              icon: Icons.article_rounded,
            ));
          }
          for (final t in l.keyTerms) {
            if (t.term.toLowerCase().contains(q) ||
                t.definition.toLowerCase().contains(q)) {
              results.add(_SearchResult(
                category: 'Terminology',
                title: t.term,
                subtitle: t.definition,
                route: '/learn/lesson/${l.id}',
                icon: Icons.auto_stories_rounded,
              ));
            }
          }
        }
      }

      // Recipes
      for (final r in recipes) {
        if (r.name.toLowerCase().contains(q) ||
            r.category.toLowerCase().contains(q) ||
            r.subtitle.toLowerCase().contains(q) ||
            r.ingredients.any((i) => i.toLowerCase().contains(q))) {
          results.add(_SearchResult(
            category: 'Recipes',
            title: r.name,
            subtitle: '${r.category} • ${r.cupSize}',
            route: '/learn/recipe/${r.id}',
            icon: Icons.menu_book_rounded,
          ));
        }
      }

      // Equipment
      for (final e in equipment) {
        if (e.name.toLowerCase().contains(q) ||
            e.purpose.toLowerCase().contains(q)) {
          results.add(_SearchResult(
            category: 'Equipment',
            title: e.name,
            subtitle: e.purpose,
            route: '/learn/equipment',
            icon: Icons.precision_manufacturing_rounded,
          ));
        }
      }

      // Brewing Methods
      for (final b in brewing) {
        if (b.name.toLowerCase().contains(q) ||
            b.type.toLowerCase().contains(q) ||
            b.flavorProfile.toLowerCase().contains(q)) {
          results.add(_SearchResult(
            category: 'Brewing',
            title: b.name,
            subtitle: '${b.ratio} • ${b.brewTime}',
            route: '/learn/brewing',
            icon: Icons.filter_alt_rounded,
          ));
        }
      }

      // Quiz Topics
      for (final c in quizzes) {
        if (c.name.toLowerCase().contains(q) ||
            c.subtitle.toLowerCase().contains(q)) {
          results.add(_SearchResult(
            category: 'Quizzes',
            title: c.name,
            subtitle: c.subtitle,
            route: '/practice/config/${c.id}',
            icon: Icons.quiz_rounded,
          ));
        }
      }

      // Troubleshooting
      for (final t in troubles) {
        if (t.title.toLowerCase().contains(q) ||
            t.sensoryClues.toLowerCase().contains(q)) {
          results.add(_SearchResult(
            category: 'Troubleshooting',
            title: t.title,
            subtitle: t.sensoryClues,
            route: '/tools/troubleshooting',
            icon: Icons.build_circle_rounded,
          ));
        }
      }
    }

    final filtered = _categoryFilter == 'All'
        ? results
        : results.where((r) => r.category == _categoryFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search modules, terms, recipes, equipment...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: (v) => setState(() => _query = v),
          onSubmitted: (v) {
            if (v.trim().isNotEmpty) {
              ref.read(progressProvider.notifier).addSearch(v.trim());
            }
          },
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                _ctrl.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
      body: q.isEmpty
          ? ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
              children: [
                Text('Popular Coffee Topics',
                    style: theme.textTheme.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _suggestions
                      .map(
                        (s) => ActionChip(
                          label: Text(s),
                          onPressed: () {
                            _ctrl.text = s;
                            setState(() => _query = s);
                            ref.read(progressProvider.notifier).addSearch(s);
                          },
                        ),
                      )
                      .toList(),
                ),
                if (recentSearches.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recent Searches', style: theme.textTheme.titleSmall),
                      TextButton(
                        onPressed: () =>
                            ref.read(progressProvider.notifier).clearSearches(),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  ...recentSearches.map(
                    (s) => ListTile(
                      leading: const Icon(Icons.history_rounded, size: 19),
                      title: Text(s),
                      onTap: () {
                        _ctrl.text = s;
                        setState(() => _query = s);
                      },
                    ),
                  ),
                ],
              ],
            )
          : Column(
              children: [
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    children: [
                      'All',
                      'Modules',
                      'Terminology',
                      'Recipes',
                      'Equipment',
                      'Brewing',
                      'Quizzes',
                      'Troubleshooting',
                    ]
                        .map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(cat),
                              selected: _categoryFilter == cat,
                              onSelected: (_) =>
                                  setState(() => _categoryFilter = cat),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text('No offline matches found for that term.'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                          itemCount: filtered.length,
                          itemBuilder: (context, i) {
                            final r = filtered[i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: Icon(r.icon, color: AppColors.caramel),
                                title: Text(r.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                subtitle: Text(
                                  '${r.category.toUpperCase()} • ${r.subtitle}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onTap: () {
                                  ref
                                      .read(progressProvider.notifier)
                                      .addSearch(_query.trim());
                                  context.push(r.route);
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
