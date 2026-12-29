import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';

class BaristaTimerScreen extends StatefulWidget {
  const BaristaTimerScreen({super.key});

  @override
  State<BaristaTimerScreen> createState() => _BaristaTimerScreenState();
}

class _BaristaTimerScreenState extends State<BaristaTimerScreen> {
  int _modeIndex = 0; // 0 = Espresso, 1 = Pour-Over / Brew, 2 = Milk Steaming
  String _brewPreset = 'V60 (3:15)';

  Timer? _timer;
  int _elapsedTenths = 0;
  bool _running = false;
  final List<String> _lapLog = [];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    HapticService.medium();
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
        if (!mounted) return;
        setState(() => _elapsedTenths++);
      });
    }
  }

  void _reset() {
    HapticService.light();
    _timer?.cancel();
    setState(() {
      _running = false;
      _elapsedTenths = 0;
    });
  }

  void _logSplit() {
    HapticService.selection();
    final sec = (_elapsedTenths / 10).toStringAsFixed(1);
    final label = _modeIndex == 0
        ? 'Espresso Shot'
        : (_modeIndex == 1 ? _brewPreset : 'Milk Steam');
    setState(() {
      _lapLog.insert(0, '$label — ${sec}s ($_currentCue)');
      if (_lapLog.length > 8) _lapLog.removeLast();
    });
  }

  double get _seconds => _elapsedTenths / 10.0;

  double get _targetMax {
    if (_modeIndex == 0) return 35.0;
    if (_modeIndex == 2) return 22.0;
    switch (_brewPreset) {
      case 'AeroPress (3:00)':
        return 180.0;
      case 'French Press (4:00)':
        return 240.0;
      case 'Chemex (4:15)':
        return 255.0;
      default:
        return 195.0;
    }
  }

  String get _currentCue {
    final s = _seconds;
    if (_modeIndex == 0) {
      if (s == 0) return 'Ready: Lock portafilter & start immediately';
      if (s < 6) return 'Pre-Infusion & Saturation (First drops forming)';
      if (s < 24) return 'Building Extraction — Watch honey stream flow';
      if (s <= 31) return 'OPTIMAL ESPRESSO WINDOW (25–30 s Sweet Spot!)';
      return 'Long Shot (>31 s) — Watch for bitter over-extraction';
    }
    if (_modeIndex == 2) {
      if (s == 0) return 'Purge wand, submerge tip off-center, start full steam';
      if (s <= 4.5) return 'STRETCHING: Gentle paper-tearing air sips (3–5 s)';
      if (s <= 14) return 'VORTEX ROLL: Submerge deeper & spin glossy whirlpool';
      if (s <= 18) return 'APPROACHING 60–65 °C: Prepare to shut steam valve off';
      return 'STOP! Shut valve off, wipe & purge wand immediately';
    }
    // Pour-Over / Brew
    if (s == 0) return 'Rinse filter, dose 20 g, tare scale & begin Bloom';
    if (s <= 45) return 'STAGE 1 — BLOOM: Pour 60 ml (3× dose) & let CO₂ degas';
    if (_brewPreset == 'V60 (3:15)') {
      if (s <= 95) return 'STAGE 2 — SECOND POUR: Pour 130 ml smoothly (total 190 ml)';
      if (s <= 155) return 'STAGE 3 — FINAL POUR: Pour remaining 130 ml (total 320 ml)';
      return 'DRAWDOWN: Gentle single swirl & finish at 3:00–3:30';
    }
    if (s <= _targetMax - 35) return 'STEADY BREW / STEEP: Maintain even slurry temperature';
    return 'FINISH / PRESS: Complete extraction & serve fresh!';
  }

  Color get _ringColor {
    final s = _seconds;
    if (_modeIndex == 0) {
      if (s >= 24 && s <= 31) return AppColors.matchaSage;
      if (s > 31) return AppColors.cherryRoast;
      return AppColors.caramel;
    }
    if (_modeIndex == 2) {
      if (s > 18) return AppColors.cherryRoast;
      if (s <= 4.5 && s > 0) return AppColors.slateWater;
      return AppColors.caramel;
    }
    if (s > 0 && s <= 45) return AppColors.slateWater;
    return AppColors.matchaSage;
  }

  String _fmtClock(double s) {
    final mins = (s ~/ 60).toString().padLeft(2, '0');
    final secs = (s % 60).floor().toString().padLeft(2, '0');
    final tenths = ((s * 10).floor() % 10);
    return '$mins:$secs.$tenths';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = (_seconds / _targetMax).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: const Text('Multi-Mode Barista Timer')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Espresso')),
              ButtonSegment(value: 1, label: Text('Brewing')),
              ButtonSegment(value: 2, label: Text('Milk Steam')),
            ],
            selected: {_modeIndex},
            onSelectionChanged: (sel) {
              _reset();
              setState(() => _modeIndex = sel.first);
            },
          ),
          if (_modeIndex == 1) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                'V60 (3:15)',
                'AeroPress (3:00)',
                'French Press (4:00)',
                'Chemex (4:15)',
              ]
                  .map(
                    (p) => ChoiceChip(
                      label: Text(p),
                      selected: _brewPreset == p,
                      onSelected: (_) {
                        _reset();
                        setState(() => _brewPreset = p);
                      },
                    ),
                  )
                  .toList(),
            ),
          ],

          const SizedBox(height: 24),

          // Circular Live Gauge
          Center(
            child: SizedBox(
              width: 230,
              height: 230,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    backgroundColor: theme.colorScheme.outlineVariant,
                    valueColor: AlwaysStoppedAnimation(_ringColor),
                    strokeCap: StrokeCap.round,
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _fmtClock(_seconds),
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _modeIndex == 0
                              ? 'Target: 25–30 s'
                              : (_modeIndex == 1
                                  ? _brewPreset
                                  : 'Target: 15–18 s'),
                          style: theme.textTheme.labelMedium
                              ?.copyWith(color: _ringColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Live Stage Coaching Banner
          Card(
            color: _ringColor.withValues(alpha: 0.14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.assistant_navigation, color: _ringColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _currentCue,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Controls
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _toggle,
                  style: FilledButton.styleFrom(
                    backgroundColor: _running
                        ? AppColors.cherryRoast
                        : theme.colorScheme.primary,
                    foregroundColor: _running
                        ? Colors.white
                        : theme.colorScheme.onPrimary,
                  ),
                  icon: Icon(
                      _running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                  label: Text(_running ? 'Pause' : 'Start Timer'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: _seconds > 0 ? _logSplit : null,
                child: const Text('Log'),
              ),
            ],
          ),

          if (_lapLog.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text('Recent Practice Log', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            ..._lapLog.map(
              (entry) => Card(
                margin: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.history_rounded,
                      color: AppColors.caramel, size: 18),
                  title: Text(entry, style: theme.textTheme.bodySmall),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
