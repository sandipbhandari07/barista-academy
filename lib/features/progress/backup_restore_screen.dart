import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/app_colors.dart';
import '../../providers/app_providers.dart';

class BackupRestoreScreen extends ConsumerStatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  ConsumerState<BackupRestoreScreen> createState() =>
      _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends ConsumerState<BackupRestoreScreen> {
  final _pasteCtrl = TextEditingController();
  List<File> _localFiles = [];
  String? _statusMessage;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadBackups();
  }

  @override
  void dispose() {
    _pasteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadBackups() async {
    final list = await ref.read(backupServiceProvider).listLocalBackups();
    if (mounted) setState(() => _localFiles = list);
  }

  Future<void> _exportFile() async {
    setState(() => _busy = true);
    final settings = ref.read(settingsProvider);
    final res =
        await ref.read(backupServiceProvider).exportToLocalFile(settings);
    await _loadBackups();
    if (mounted) {
      setState(() {
        _busy = false;
        _statusMessage = res.message;
      });
    }
  }

  Future<void> _copyJson() async {
    final settings = ref.read(settingsProvider);
    final json = await ref.read(backupServiceProvider).exportToJson(settings);
    await Clipboard.setData(ClipboardData(text: json));
    if (mounted) {
      setState(() => _statusMessage =
          'Complete offline JSON backup copied to clipboard (${json.length} bytes).');
    }
  }

  Future<void> _restoreJson(String raw) async {
    if (raw.trim().isEmpty) return;
    setState(() => _busy = true);
    final res = await ref.read(backupServiceProvider).restoreFromJson(raw);
    if (res.success) {
      if (res.restoredSettings != null) {
        await ref
            .read(settingsProvider.notifier)
            .replaceAll(res.restoredSettings!);
      }
      await ref.read(progressProvider.notifier).refresh();
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _statusMessage = res.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Local Backup & Restore')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Export Learning Progress Offline',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Creates a complete portable JSON snapshot of your completed lessons, quiz history, weak topics, flashcards, bookmarks, notes, achievements, and preferences.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 13),
                          ),
                          onPressed: _busy ? null : _exportFile,
                          icon: const Icon(Icons.save_alt_rounded, size: 17),
                          label: const Text(
                            'Save File',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 13),
                          ),
                          onPressed: _busy ? null : _copyJson,
                          icon: const Icon(Icons.copy_rounded, size: 17),
                          label: const Text(
                            'Copy JSON',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          if (_statusMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.matchaSage.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.matchaSage.withValues(alpha: 0.4),
                ),
              ),
              child: Text(_statusMessage!, style: theme.textTheme.bodySmall),
            ),
          ],

          if (_localFiles.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('Saved Local Backup Files',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ..._localFiles.map(
              (f) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.description_outlined,
                      color: AppColors.caramel),
                  title: Text(p.basename(f.path),
                      style: theme.textTheme.bodySmall),
                  trailing: TextButton(
                    onPressed: _busy
                        ? null
                        : () async {
                            final raw = await f.readAsString();
                            await _restoreJson(raw);
                          },
                    child: const Text('Restore'),
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Restore from Backup JSON',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Paste a Barista Academy backup JSON copied from another device to transfer all your progress completely offline.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _pasteCtrl,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText: '{ "app": "barista_academy", ... }',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: _busy
                          ? null
                          : () => _restoreJson(_pasteCtrl.text),
                      icon: const Icon(Icons.restore_rounded, size: 18),
                      label: const Text('Validate & Restore'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
