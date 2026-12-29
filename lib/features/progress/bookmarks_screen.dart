import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/app_providers.dart';

class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bookmarks = ref.watch(progressProvider).bookmarks;

    final filtered = _filter == 'All'
        ? bookmarks
        : bookmarks.where((b) => b.itemType == _filter.toLowerCase()).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Bookmarks')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
            child: Row(
              children: ['All', 'Lesson', 'Recipe', 'Equipment', 'Question']
                  .map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.bookmark_border_rounded,
                              size: 48, color: AppColors.caramel),
                          const SizedBox(height: 10),
                          Text('No bookmarks in this category yet',
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Tap the bookmark icon on any lesson, recipe, equipment tool, or quiz question to save it offline.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final b = filtered[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: Icon(
                            b.itemType == 'recipe'
                                ? Icons.menu_book_rounded
                                : (b.itemType == 'equipment'
                                    ? Icons.precision_manufacturing_rounded
                                    : (b.itemType == 'question'
                                        ? Icons.quiz_rounded
                                        : Icons.school_rounded)),
                            color: AppColors.caramel,
                          ),
                          title: Text(b.title,
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                            '${b.itemType.toUpperCase()} • ${b.subtitle}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () {
                              ref.read(progressProvider.notifier).toggleBookmark(
                                    itemId: b.itemId,
                                    itemType: b.itemType,
                                    title: b.title,
                                    subtitle: b.subtitle,
                                  );
                            },
                          ),
                          onTap: () {
                            if (b.itemType == 'lesson') {
                              context.push('/learn/lesson/${b.itemId}');
                            } else if (b.itemType == 'recipe') {
                              context.push('/learn/recipe/${b.itemId}');
                            } else if (b.itemType == 'equipment') {
                              context.push('/learn/equipment');
                            }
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
