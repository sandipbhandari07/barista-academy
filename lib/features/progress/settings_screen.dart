import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/haptic_service.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/app_logo.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          // Appearance: Light Mode & Dark Mode ONLY
          Text('Appearance',
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: theme.colorScheme.secondary)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Display Mode', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment<bool>(
                          value: false,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Light Mode'),
                          ),
                          icon: Icon(Icons.light_mode_rounded, size: 17),
                        ),
                        ButtonSegment<bool>(
                          value: true,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Dark Mode'),
                          ),
                          icon: Icon(Icons.dark_mode_rounded, size: 17),
                        ),
                      ],
                      selected: {settings.isDarkMode},
                      onSelectionChanged: (sel) {
                        HapticService.selection();
                        notifier.setDarkMode(sel.first);
                      },
                    ),
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Text Size Scaling',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(settings.fontScale * 100).round()}%',
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: theme.colorScheme.secondary),
                      ),
                    ],
                  ),
                  Slider(
                    value: settings.fontScale,
                    min: 0.85,
                    max: 1.25,
                    divisions: 8,
                    activeColor: theme.colorScheme.primary,
                    onChanged: (v) => notifier.setFontScale(v),
                  ),
                  const Divider(height: 18),
                  DropdownButtonFormField<String>(
                    initialValue: settings.languageCode,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Interface Language',
                      prefixIcon: Icon(Icons.language_rounded),
                    ),
                    items: AppStrings.supportedLanguages
                        .map(
                          (l) => DropdownMenuItem(
                            value: l.code,
                            child: Text(
                              '${l.name} (${l.nativeName})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) notifier.setLanguage(v);
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),
          Text('My Academy Progress & Saved',
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: theme.colorScheme.secondary)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.insights_rounded),
                  title: const Text('Learning Progress & Stats'),
                  subtitle: const Text('Completed lessons, streaks & exam history'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/progress'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.workspace_premium_rounded),
                  title: const Text('Barista Achievements'),
                  subtitle: const Text('8 specialty coffee milestone badges'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/progress/achievements'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.bookmark_outline_rounded),
                  title: const Text('Saved Bookmarks'),
                  subtitle: const Text('Bookmarked lessons, recipes & tools'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/progress/bookmarks'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          Text('Experience & Device Performance',
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: theme.colorScheme.secondary)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Haptic Feedback'),
                  subtitle: const Text('Tactile clicks on cards & controls'),
                  value: settings.hapticsEnabled,
                  activeThumbColor: theme.colorScheme.primary,
                  onChanged: (v) => notifier.setHaptics(v),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Smooth Animations'),
                  subtitle: const Text(
                      'Disable for ultra-fast rendering on low-end devices'),
                  value: settings.animationsEnabled,
                  activeThumbColor: theme.colorScheme.primary,
                  onChanged: (v) => notifier.setAnimations(v),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Sound Effects'),
                  subtitle: const Text('Subtle timer & quiz audio cues'),
                  value: settings.soundEffectsEnabled,
                  activeThumbColor: theme.colorScheme.primary,
                  onChanged: (v) => notifier.setSoundEffects(v),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Daily Practice Reminder'),
                  subtitle: const Text('Local offline reminder preference'),
                  value: settings.notificationsEnabled,
                  activeThumbColor: theme.colorScheme.primary,
                  onChanged: (v) => notifier.setNotifications(v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          Text('Offline Data & Backup',
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: theme.colorScheme.secondary)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup_rounded,
                      color: AppColors.matchaSage),
                  title: const Text('Local Backup & Restore'),
                  subtitle: const Text(
                      'Export local JSON backup or restore on another device'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/progress/backup'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.slideshow_rounded),
                  title: const Text('Replay Welcome Onboarding'),
                  onTap: () => context.push('/onboarding'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete_forever_rounded,
                      color: AppColors.cherryRoast),
                  title: const Text(
                    'Reset All Learning Progress',
                    style: TextStyle(color: AppColors.cherryRoast),
                  ),
                  subtitle: const Text(
                      'Clears completed lessons, exams, flashcards & notes'),
                  onTap: () => _confirmReset(context, ref),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppLogo(size: 46, borderRadius: 13),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${AppStrings.appName} v${AppStrings.appVersion}',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppStrings.tagline,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '100% Offline Barista Academy — Zero accounts, zero internet required. Includes 13 modules, 64 standardized café recipes, offline AI Coach with visual figures, 105+ exam questions, 64 flashcards, and 7 barista tools.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset All Progress?'),
        content: const Text(
          'This will permanently clear all completed lessons, exam history, bookmarks, notes, achievements, and flashcard intervals on this device. Consider exporting a local backup first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.cherryRoast,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset Everything'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(progressProvider.notifier).resetAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All local learning progress reset.')),
        );
      }
    }
  }
}
