import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/ai/barista_ai_engine.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptic_service.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/apple_glass.dart';
import '../../shared/widgets/coffee_media.dart';

class BaristaAiChatScreen extends ConsumerStatefulWidget {
  const BaristaAiChatScreen({super.key});

  @override
  ConsumerState<BaristaAiChatScreen> createState() =>
      _BaristaAiChatScreenState();
}

class _BaristaAiChatScreenState extends ConsumerState<BaristaAiChatScreen> {
  static const _historyKey = 'barista_ai_chat_history_v2';

  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<AiChatMessage> _messages = [];
  bool _thinking = false;

  static const _starterPrompts = [
    'How to dial in espresso',
    'Flat White vs Café Latte',
    'Why is my espresso sour?',
    'How much water for 24g V60?',
    'Recipe for Java Chips Frappe',
    'How to steam oat milk',
    'Convert 65C to F',
    'How to pour a Rosetta',
  ];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_historyKey);
      if (raw != null && raw.isNotEmpty) {
        final list = jsonDecode(raw) as List<dynamic>;
        final loaded = list
            .map((e) => AiChatMessage.fromJson(e as Map<String, dynamic>))
            .toList();
        if (loaded.isNotEmpty && mounted) {
          setState(() => _messages.addAll(loaded));
          _scrollToBottom();
          return;
        }
      }
    } catch (_) {}

    if (mounted && _messages.isEmpty) {
      setState(() {
        _messages.add(
          AiChatMessage(
            id: 'welcome_ai',
            isUser: false,
            timestamp: DateTime.now(),
            topicBadge: 'Offline Barista Coach',
            figurePath: 'assets/images/hero_barista.jpg',
            figureCaption: 'Barista Academy • Offline Visual Coach',
            text:
                'Hello! Ask me any coffee or barista question — recipes, espresso dialing-in, milk steaming, latte art, equipment, or brew math. Every answer works **100% offline** with clear explanations and helpful visual figures.',
            followUps: const [
              'How to dial in espresso',
              'Flat White vs Latte',
              'Why is my espresso sour?',
              'How much water for 24g V60?',
            ],
          ),
        );
      });
    }
  }

  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final trimmed = _messages.length > 60
          ? _messages.sublist(_messages.length - 60)
          : _messages;
      await prefs.setString(
        _historyKey,
        jsonEncode(trimmed.map((m) => m.toJson()).toList()),
      );
    } catch (_) {}
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 60), () {
        if (mounted && _scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
          );
        }
      });
      Future<void>.delayed(const Duration(milliseconds: 260), () {
        if (mounted &&
            _scrollCtrl.hasClients &&
            _scrollCtrl.offset < _scrollCtrl.position.maxScrollExtent) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
          );
        }
      });
    });
  }

  Future<void> _send(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || _thinking) return;

    HapticService.light();
    _inputCtrl.clear();

    final userMsg = AiChatMessage(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      isUser: true,
      text: text,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _thinking = true;
    });
    _scrollToBottom();

    final engine = ref.read(baristaAiEngineProvider);
    final results = await Future.wait<dynamic>([
      engine.answer(text),
      Future<void>.delayed(const Duration(milliseconds: 220)),
    ]);
    final reply = results.first as AiChatMessage;

    if (!mounted) return;
    HapticService.selection();
    setState(() {
      _messages.add(reply);
      _thinking = false;
    });
    await _saveHistory();
    _scrollToBottom();
  }

  Future<void> _clearChat() async {
    HapticService.medium();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
    setState(() => _messages.clear());
    await _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.mistBackground(isDark)),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Clean Minimal Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        color: theme.colorScheme.onPrimary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Coach',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                            ),
                          ),
                          Text(
                            '100% Offline Barista Assistant',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    AppleIconPill(
                      icon: Icons.delete_sweep_outlined,
                      tooltip: 'Clear Chat',
                      onTap: _clearChat,
                    ),
                    const SizedBox(width: 8),
                    AppleIconPill(
                      icon: Icons.settings_outlined,
                      tooltip: 'Settings',
                      onTap: () => context.push('/progress/settings'),
                    ),
                  ],
                ),
              ),

              // Starter Chips
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  itemCount: _starterPrompts.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final prompt = _starterPrompts[i];
                    return ActionChip(
                      label: Text(prompt),
                      onPressed: () => _send(prompt),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),

              // Clean Conversation List
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                  itemCount: _messages.length + (_thinking ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (_thinking && i == _messages.length) {
                      return const _ThinkingBubble();
                    }
                    return _MessageBubble(
                      msg: _messages[i],
                      onFollowUpTap: _send,
                    );
                  },
                ),
              ),

              // Clean Input Composer
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: theme.colorScheme.outline),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputCtrl,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _send,
                          maxLines: 3,
                          minLines: 1,
                          decoration: const InputDecoration(
                            hintText: 'Ask any barista question...',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        label: 'Send message',
                        button: true,
                        child: Tooltip(
                          message: 'Send message',
                          child: InkWell(
                            onTap: () => _send(_inputCtrl.text),
                            borderRadius: BorderRadius.circular(22),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_upward_rounded,
                                color: theme.colorScheme.onPrimary,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.msg,
    required this.onFollowUpTap,
  });

  final AiChatMessage msg;
  final ValueChanged<String> onFollowUpTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (msg.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12, left: 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(22),
              topRight: Radius.circular(22),
              bottomLeft: Radius.circular(22),
              bottomRight: Radius.circular(6),
            ),
          ),
          child: Text(
            msg.text,
            style: TextStyle(
              color: theme.colorScheme.onPrimary,
              fontSize: 14.5,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14, right: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(22),
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
                side: BorderSide(color: theme.colorScheme.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Visual Figure (Always shown for clear visual learning!)
                  if (msg.figurePath != null && msg.figurePath!.isNotEmpty) ...[
                    Stack(
                      children: [
                        CoffeeMedia(
                          assetPath: msg.figurePath!,
                          height: 150,
                          width: double.infinity,
                          fit: msg.figurePath!.endsWith('.svg')
                              ? BoxFit.contain
                              : BoxFit.cover,
                        ),
                        if (msg.figureCaption != null)
                          Positioned(
                            left: 10,
                            bottom: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                msg.figureCaption!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],

                  // Clean, Simple Answer Body (NO redirection buttons!)
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (msg.topicBadge != null) ...[
                          Text(
                            msg.topicBadge!.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.secondary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        _FormattedAiText(text: msg.text),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Simple Follow-Up Question Chips
            if (msg.followUps.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: msg.followUps
                    .map(
                      (q) => ActionChip(
                        label: Text(q, style: const TextStyle(fontSize: 11.5)),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => onFollowUpTap(q),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ThinkingBubble extends StatelessWidget {
  const _ThinkingBubble();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text('Thinking...', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormattedAiText extends StatelessWidget {
  const _FormattedAiText({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle =
        theme.textTheme.bodyLarge ?? const TextStyle(fontSize: 14.5);
    final spans = <TextSpan>[];
    final regex = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*');
    var cursor = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      if (match.group(1) != null) {
        spans.add(TextSpan(
          text: match.group(1),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ));
      } else if (match.group(2) != null) {
        spans.add(TextSpan(
          text: match.group(2),
          style: TextStyle(
            fontStyle: FontStyle.italic,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ));
      }
      cursor = match.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return SelectionArea(
      child: Text.rich(
        TextSpan(style: baseStyle, children: spans),
      ),
    );
  }
}
