import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/haptic_service.dart';
import '../../data/models/recipe_models.dart';

/// 1. Interactive Coffee Cherry Cross-Section Anatomy Diagram
class CoffeeCherryAnatomyWidget extends StatefulWidget {
  const CoffeeCherryAnatomyWidget({super.key});

  @override
  State<CoffeeCherryAnatomyWidget> createState() =>
      _CoffeeCherryAnatomyWidgetState();
}

class _CoffeeCherryAnatomyWidgetState extends State<CoffeeCherryAnatomyWidget> {
  int _selected = 0;

  static const _layers = [
    (
      name: 'Exocarp (Outer Skin)',
      color: Color(0xFFB5483A),
      detail:
          'Deep red or yellow outer cherry skin protecting the fruit. Ripeness color signals peak sugar development for harvesting.'
    ),
    (
      name: 'Mesocarp (Sweet Mucilage)',
      color: Color(0xFFE09F4F),
      detail:
          'Sticky pectin-rich fruity pulp wrapping the seed. Drives sweetness & fermentation notes in Honey and Natural processing.'
    ),
    (
      name: 'Endocarp (Parchment Hull)',
      color: Color(0xFFD8B99C),
      detail:
          'Tough papery protective shell (pergamino) surrounding each bean until dry-milling right before export.'
    ),
    (
      name: 'Spermoderm (Silverskin)',
      color: Color(0xFFEEE5D8),
      detail:
          'Ultra-thin papery coat clinging to the green seed that flakes off as chaff during First Crack in the roaster.'
    ),
    (
      name: 'Endosperm (Green Coffee Bean)',
      color: Color(0xFF6A8354),
      detail:
          'Two flat-sided seeds nestled face-to-face (~95% of cherries) or a single round Peaberry (~5%). Roasted into specialty coffee!'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = _layers[_selected];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.touch_app_rounded,
                    color: AppColors.caramel, size: 18),
                const SizedBox(width: 6),
                Text('Interactive Coffee Cherry Anatomy',
                    style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: SizedBox(
                width: 210,
                height: 210,
                child: CustomPaint(
                  painter: _CherryPainter(selectedIndex: _selected),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List.generate(_layers.length, (i) {
                final l = _layers[i];
                final isSel = i == _selected;
                return ChoiceChip(
                  label: Text(l.name.split(' ').first),
                  selected: isSel,
                  onSelected: (_) {
                    HapticService.selection();
                    setState(() => _selected = i);
                  },
                );
              }),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: active.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: active.color.withValues(alpha: 0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(active.name,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(active.detail, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CherryPainter extends CustomPainter {
  _CherryPainter({required this.selectedIndex});
  final int selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final radii = [92.0, 74.0, 56.0, 44.0];
    final colors = [
      const Color(0xFFB5483A),
      const Color(0xFFE09F4F),
      const Color(0xFFD8B99C),
      const Color(0xFFF5EFE6),
    ];

    for (var i = 0; i < radii.length; i++) {
      final paint = Paint()..color = colors[i];
      canvas.drawCircle(c, radii[i], paint);
      if (selectedIndex == i) {
        canvas.drawCircle(
          c,
          radii[i],
          Paint()
            ..color = AppColors.espressoBrown
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5,
        );
      }
    }

    // Twin green coffee seeds
    final beanPaint = Paint()..color = const Color(0xFF6A8354);
    final leftBean = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(c.dx - 14, c.dy), width: 24, height: 50),
      const Radius.circular(12),
    );
    final rightBean = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(c.dx + 14, c.dy), width: 24, height: 50),
      const Radius.circular(12),
    );
    canvas.drawRRect(leftBean, beanPaint);
    canvas.drawRRect(rightBean, beanPaint);
    if (selectedIndex == 4) {
      final hi = Paint()
        ..color = AppColors.espressoBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawRRect(leftBean, hi);
      canvas.drawRRect(rightBean, hi);
    }
  }

  @override
  bool shouldRepaint(covariant _CherryPainter old) =>
      old.selectedIndex != selectedIndex;
}

/// 2. Interactive Coffee Roast Curve Explorer
class RoastCurveInteractiveWidget extends StatefulWidget {
  const RoastCurveInteractiveWidget({super.key});

  @override
  State<RoastCurveInteractiveWidget> createState() =>
      _RoastCurveInteractiveWidgetState();
}

class _RoastCurveInteractiveWidgetState
    extends State<RoastCurveInteractiveWidget> {
  double _minute = 9.5;

  String get _stageTitle {
    if (_minute < 4.0) return 'Drying Phase (0–4 min • <150 °C)';
    if (_minute < 8.0) return 'Maillard & Browning (4–8 min • 150–196 °C)';
    if (_minute < 9.2) return 'First Crack Onset (~8–9 min • 196–205 °C)';
    if (_minute < 11.2) return 'Development — Light to Medium (205–218 °C)';
    return 'Second Crack — Medium-Dark to Dark (224 °C+)';
  }

  String get _stageNotes {
    if (_minute < 4.0) {
      return 'Free water evaporates as green beans pale to yellow. Aroma shifts from grassy to toasted hay.';
    }
    if (_minute < 8.0) {
      return 'Amino acids & sugars fuse via the Maillard reaction, forming caramel, toasted nut, and chocolate flavor precursors.';
    }
    if (_minute < 9.2) {
      return 'Audible popcorn-like snap! Internal steam expands the bean ~60% in volume and sheds silverskin chaff.';
    }
    if (_minute < 11.2) {
      return 'Optimal Development Time Ratio (14–22% DTR). Balancing vibrant origin acidity with sweet caramelized body.';
    }
    return 'Cellulose fractures in a fine crackle; surface oils emerge, acidity drops, and smoky roast bitterness dominates.';
  }

  double _tempAt(double m) {
    // Realistic turning-point curve: drops from 180 to 90 at 1.2 min, climbs to 230 at 13 min
    if (m <= 1.2) return 175 - (m / 1.2) * 85;
    final t = (m - 1.2) / 11.8;
    return (90 + 142 * math.pow(t, 0.82)).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final temp = _tempAt(_minute);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.show_chart_rounded,
                    color: AppColors.caramel, size: 18),
                const SizedBox(width: 6),
                Text('Interactive Roast Curve Simulator',
                    style: theme.textTheme.titleSmall),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.espressoBrown,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_minute.toStringAsFixed(1)} min • ${temp.round()} °C',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 165,
              width: double.infinity,
              child: CustomPaint(
                painter: _RoastCurvePainter(
                  currentMinute: _minute,
                  tempAt: _tempAt,
                  textColor: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Slider(
              value: _minute,
              min: 0.5,
              max: 13.0,
              divisions: 25,
              activeColor: AppColors.caramel,
              onChanged: (v) {
                HapticService.selection();
                setState(() => _minute = v);
              },
            ),
            Text(_stageTitle,
                style: theme.textTheme.titleSmall
                    ?.copyWith(color: AppColors.caramel)),
            const SizedBox(height: 4),
            Text(_stageNotes, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _RoastCurvePainter extends CustomPainter {
  _RoastCurvePainter({
    required this.currentMinute,
    required this.tempAt,
    required this.textColor,
  });

  final double currentMinute;
  final double Function(double) tempAt;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = textColor.withValues(alpha: 0.16)
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Plot bean temperature curve
    final path = Path();
    for (var i = 0; i <= 60; i++) {
      final m = (i / 60) * 13.0;
      final t = tempAt(m);
      final x = (m / 13.0) * size.width;
      final y = size.height - ((t - 70) / 175).clamp(0.0, 1.0) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.caramel
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    // First crack & second crack vertical markers
    for (final marker in [(8.5, AppColors.matchaSage), (11.5, AppColors.cherryRoast)]) {
      final mx = (marker.$1 / 13.0) * size.width;
      canvas.drawLine(
        Offset(mx, 0),
        Offset(mx, size.height),
        Paint()
          ..color = marker.$2.withValues(alpha: 0.45)
          ..strokeWidth = 1.5,
      );
    }

    // Active scrubber dot
    final cx = (currentMinute / 13.0) * size.width;
    final ct = tempAt(currentMinute);
    final cy = size.height - ((ct - 70) / 175).clamp(0.0, 1.0) * size.height;
    canvas.drawCircle(Offset(cx, cy), 8, Paint()..color = AppColors.espressoBrown);
    canvas.drawCircle(Offset(cx, cy), 4, Paint()..color = AppColors.white);
  }

  @override
  bool shouldRepaint(covariant _RoastCurvePainter old) =>
      old.currentMinute != currentMinute;
}

/// 3. Interactive Grind Size Visual Particle Comparison
class GrindSizeComparisonWidget extends StatefulWidget {
  const GrindSizeComparisonWidget({super.key});

  @override
  State<GrindSizeComparisonWidget> createState() =>
      _GrindSizeComparisonWidgetState();
}

class _GrindSizeComparisonWidgetState extends State<GrindSizeComparisonWidget> {
  int _index = 1;

  static const _grinds = [
    (
      label: 'Extra-Fine',
      microns: '<150 µm',
      feel: 'Powdered flour',
      methods: 'Turkish Cezve / Ibrik',
      radius: 1.5,
      count: 260,
      adjust: 'Too gritty? Use true Turkish burrs and rest 60 s before sipping.'
    ),
    (
      label: 'Fine',
      microns: '200–350 µm',
      feel: 'Finer than table salt, clumps lightly when pinched',
      methods: '9-Bar Espresso, Ristretto, Lungo',
      radius: 2.5,
      count: 170,
      adjust: 'Sour/fast (<22 s) → finer. Bitter/slow (>35 s) → coarser.'
    ),
    (
      label: 'Medium-Fine',
      microns: '450–650 µm',
      feel: 'Fine granulated sugar / beach sand',
      methods: 'Moka Pot, Hario V60, AeroPress, Siphon',
      radius: 3.8,
      count: 110,
      adjust: 'V60 drawdown under 2:45 → finer; stalling over 3:45 → coarser.'
    ),
    (
      label: 'Medium',
      microns: '650–800 µm',
      feel: 'Kosher salt / coarse sand',
      methods: 'Flat-Bottom Drip, Batch Brew, Chemex',
      radius: 5.0,
      count: 78,
      adjust: 'Adjust finer for small single-cup batches, coarser for 2 L urns.'
    ),
    (
      label: 'Coarse',
      microns: '850–1050 µm',
      feel: 'Cracked black pepper / coarse sea salt',
      methods: 'French Press, Cupping Bowls',
      radius: 6.8,
      count: 52,
      adjust: 'Muddy silt in cup? Grind slightly coarser and plunge gently.'
    ),
    (
      label: 'Extra-Coarse',
      microns: '1100+ µm',
      feel: 'Rough peppercorns / crushed rock salt',
      methods: 'Cold Brew Immersion (14–18 hr)',
      radius: 8.6,
      count: 34,
      adjust: 'Woody or cloudy cold brew? Keep extra-coarse and paper-filter.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = _grinds[_index];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.grain_rounded,
                    color: AppColors.caramel, size: 18),
                const SizedBox(width: 6),
                Text('Interactive Grind-Size Particle Guide',
                    style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 130,
                width: double.infinity,
                color: const Color(0xFFF3EAE0),
                child: CustomPaint(
                  painter: _GrindParticlePainter(
                    particleRadius: g.radius,
                    count: g.count,
                    seed: _index + 7,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_grinds.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(_grinds[i].label),
                      selected: i == _index,
                      onSelected: (_) {
                        HapticService.selection();
                        setState(() => _index = i);
                      },
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${g.label} (${g.microns})',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(color: AppColors.caramel),
                  ),
                ),
                Text(g.methods, style: theme.textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: 4),
            Text('Tactile Feel: ${g.feel}', style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            Text('Calibration Cue: ${g.adjust}',
                style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _GrindParticlePainter extends CustomPainter {
  _GrindParticlePainter({
    required this.particleRadius,
    required this.count,
    required this.seed,
  });

  final double particleRadius;
  final int count;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(seed);
    final shades = [
      const Color(0xFF3B241B),
      const Color(0xFF523222),
      const Color(0xFF6F4E37),
      const Color(0xFF2B1810),
    ];
    for (var i = 0; i < count; i++) {
      final x = 14 + rng.nextDouble() * (size.width - 28);
      final y = 14 + rng.nextDouble() * (size.height - 28);
      final r = particleRadius * (0.72 + rng.nextDouble() * 0.56);
      final paint = Paint()..color = shades[i % shades.length];
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GrindParticlePainter old) =>
      old.seed != seed || old.particleRadius != particleRadius;
}

/// 4. Interactive Espresso Machine Anatomy & Animated Shot Simulator
class EspressoMachineDiagramWidget extends StatefulWidget {
  const EspressoMachineDiagramWidget({super.key});

  @override
  State<EspressoMachineDiagramWidget> createState() =>
      _EspressoMachineDiagramWidgetState();
}

class _EspressoMachineDiagramWidgetState
    extends State<EspressoMachineDiagramWidget>
    with SingleTickerProviderStateMixin {
  int _partIndex = 0;
  late final AnimationController _anim;
  bool _extracting = false;

  static const _parts = [
    (
      name: 'Boiler & PID Controller',
      spec: '88–92 °C Brew | 1.1–1.5 Bar Steam',
      desc:
          'Heats brewing water with ±0.2 °C PID accuracy while generating dry pressurized steam for milk texturing.'
    ),
    (
      name: 'Rotary Pump & OPV',
      spec: '9.0 Bar Extraction Pressure',
      desc:
          'Pressurizes incoming filtered water cleanly to 9 Bar; Over-Pressure Valve bleeds off excess pressure.'
    ),
    (
      name: 'Group Head & Shower Screen',
      spec: 'Even Water Dispersion',
      desc:
          'Heavy thermally stable metal hub dispersing hot water gently like rainfall across the tamped puck.'
    ),
    (
      name: '3-Way Solenoid Valve',
      spec: 'Instant Puck Pressure Release',
      desc:
          'Vents leftover water pressure off the puck into the drip tray when the shot stops, yielding a dry knockable puck.'
    ),
    (
      name: 'Portafilter & Precision Basket',
      spec: 'Single 9–11 g | Double 16–18 g | Triple 20–22 g',
      desc:
          'Locks into the group head holding finely ground, WDT-distributed, level-tamped coffee grounds.'
    ),
    (
      name: 'Steam Wand',
      spec: 'Dry Steam Microfoam',
      desc:
          'Always purge 1–2 s before steaming, stretch while milk is cold, vortex-roll to 55–65 °C, then wipe & purge immediately.'
    ),
  ];

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _toggleSimulation() {
    HapticService.medium();
    if (_extracting) {
      _anim.stop();
      setState(() => _extracting = false);
    } else {
      _anim.repeat();
      setState(() => _extracting = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final part = _parts[_partIndex];
    final phaseLabel = !_extracting
        ? 'Tap Simulate to watch Pre-Infusion → 9-Bar Honey Extraction'
        : (_anim.value < 0.25
            ? 'Phase 1: Low-Pressure Pre-Infusion (2–4 Bar wetting puck)'
            : (_anim.value < 0.85
                ? 'Phase 2: 9-Bar Extraction — Tiger-Striped Honey Stream'
                : 'Phase 3: Target Yield Reached — 3-Way Solenoid Release'));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.precision_manufacturing_rounded,
                    color: AppColors.caramel, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Interactive Espresso Machine & Shot Sim',
                      style: theme.textTheme.titleSmall),
                ),
                TextButton.icon(
                  onPressed: _toggleSimulation,
                  icon: Icon(_extracting
                      ? Icons.stop_circle_outlined
                      : Icons.play_circle_fill_rounded),
                  label: Text(_extracting ? 'Stop' : 'Simulate'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              height: 155,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.espressoBrown.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: CustomPaint(
                painter: _EspressoSimPainter(
                  progress: _extracting ? _anim.value : 0.0,
                  activePart: _partIndex,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              phaseLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: _extracting ? AppColors.matchaSage : AppColors.caramel,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List.generate(_parts.length, (i) {
                return ChoiceChip(
                  label: Text(_parts[i].name.split(' ').first),
                  selected: i == _partIndex,
                  onSelected: (_) {
                    HapticService.selection();
                    setState(() => _partIndex = i);
                  },
                );
              }),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.caramel.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${part.name} • ${part.spec}',
                      style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(part.desc, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EspressoSimPainter extends CustomPainter {
  _EspressoSimPainter({required this.progress, required this.activePart});
  final double progress;
  final int activePart;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    // Machine chassis
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 88, 14, 176, 48),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFF3B241B),
    );
    // Pressure Gauge
    canvas.drawCircle(
      Offset(cx - 56, 38),
      13,
      Paint()..color = AppColors.cream,
    );
    final needleAngle = -math.pi * 0.8 +
        (progress > 0.2 ? 0.72 : progress * 2.2) * math.pi;
    canvas.drawLine(
      Offset(cx - 56, 38),
      Offset(
        cx - 56 + math.cos(needleAngle) * 9,
        38 + math.sin(needleAngle) * 9,
      ),
      Paint()
        ..color = AppColors.cherryRoast
        ..strokeWidth = 2,
    );
    // Group Head
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, 70), width: 46, height: 18),
      Paint()
        ..color = activePart == 2 ? AppColors.caramel : const Color(0xFF8C8680),
    );
    // Portafilter + handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, 84), width: 38, height: 12),
        const Radius.circular(3),
      ),
      Paint()
        ..color = activePart == 4 ? AppColors.caramel : const Color(0xFF5A534E),
    );
    canvas.drawLine(
      Offset(cx + 18, 84),
      Offset(cx + 70, 84),
      Paint()
        ..color = const Color(0xFF6F4E37)
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
    // Steam wand
    canvas.drawLine(
      Offset(cx - 64, 62),
      Offset(cx - 76, 114),
      Paint()
        ..color = activePart == 5 ? AppColors.caramel : const Color(0xFFAAA39C)
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
    // Animated Espresso Streams
    if (progress > 0.12) {
      final streamColor = progress < 0.35
          ? const Color(0xFF3D1C0C)
          : (progress < 0.8
              ? const Color(0xFFB56E34)
              : const Color(0xFFD89E5A));
      final streamPaint = Paint()
        ..color = streamColor
        ..strokeWidth = 3.2;
      canvas.drawLine(Offset(cx - 7, 90), Offset(cx - 7, 134), streamPaint);
      canvas.drawLine(Offset(cx + 7, 90), Offset(cx + 7, 134), streamPaint);
    }
    // Demitasse Cup
    final cupRect = Rect.fromCenter(center: Offset(cx, 128), width: 46, height: 34);
    canvas.drawRRect(
      RRect.fromRectAndRadius(cupRect, const Radius.circular(8)),
      Paint()..color = AppColors.white,
    );
    if (progress > 0.15) {
      final fillH = (progress * 26).clamp(4.0, 26.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 19, 141 - fillH, 38, fillH),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF4B2412),
      );
      canvas.drawRect(
        Rect.fromLTWH(cx - 19, 141 - fillH, 38, 4),
        Paint()..color = AppColors.cremaGold,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EspressoSimPainter old) =>
      old.progress != progress || old.activePart != activePart;
}

/// 5. Interactive 4-Step Milk Steaming Guide Diagram
class MilkSteamingDiagramWidget extends StatefulWidget {
  const MilkSteamingDiagramWidget({super.key});

  @override
  State<MilkSteamingDiagramWidget> createState() =>
      _MilkSteamingDiagramWidgetState();
}

class _MilkSteamingDiagramWidgetState extends State<MilkSteamingDiagramWidget> {
  int _step = 0;

  static const _steps = [
    (
      title: '1. Measure & Purge',
      temp: '4 °C Chilled Milk',
      sound: 'Sharp dry steam hiss (over drip tray)',
      desc:
          'Fill chilled pitcher just below the spout crease. Purge steam wand 1–2 seconds to expel condensation so only dry steam enters the milk.'
    ),
    (
      title: '2. Stretch (Aeration)',
      temp: '4 °C → 35 °C (< Body Temp)',
      sound: 'Gentle paper-tearing "tss-tss-tss"',
      desc:
          'Place wand tip slightly off-center (3 or 9 o\'clock) just beneath surface. Introduce fine sips of air for 2 s (Flat White), 3 s (Latte), or 4–5 s (Cappuccino).'
    ),
    (
      title: '3. Submerge & Vortex Roll',
      temp: '35 °C → 62 °C (Shut off early!)',
      sound: 'Quiet, smooth swirling hum',
      desc:
          'Raise pitcher 1 cm to stop air intake and spin a rapid whirlpool that shreds bubbles into glossy wet-paint microfoam. Shut steam OFF 3–4 °C below target.'
    ),
    (
      title: '4. Wipe, Purge & Polish',
      temp: '55–65 °C Regular | 70–75 °C Extra Hot',
      sound: 'Short clean purge burst',
      desc:
          'Remove wand only AFTER valve is completely closed. Immediately wipe with dedicated damp cloth, purge wand, tap pitcher once, and swirl to mirror gloss.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cur = _steps[_step];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.water_drop_rounded,
                    color: AppColors.slateWater, size: 18),
                const SizedBox(width: 6),
                Text('Interactive 4-Step Milk Steaming Guide',
                    style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: List.generate(_steps.length, (i) {
                final sel = i == _step;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < 3 ? 6 : 0),
                    child: InkWell(
                      onTap: () {
                        HapticService.selection();
                        setState(() => _step = i);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: sel
                              ? theme.colorScheme.primary
                              : theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Step ${i + 1}',
                          style: TextStyle(
                            color: sel
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.slateWater.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cur.title,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.thermostat, size: 16),
                        label: Text(cur.temp),
                        visualDensity: VisualDensity.compact,
                      ),
                      Chip(
                        avatar: const Icon(Icons.hearing_rounded, size: 16),
                        label: Text(cur.sound),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(cur.desc, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 6. Interactive SCA-Inspired Coffee Flavour Wheel
class CoffeeFlavourWheelWidget extends StatefulWidget {
  const CoffeeFlavourWheelWidget({super.key});

  @override
  State<CoffeeFlavourWheelWidget> createState() =>
      _CoffeeFlavourWheelWidgetState();
}

class _CoffeeFlavourWheelWidgetState extends State<CoffeeFlavourWheelWidget> {
  int _selected = 0;

  static const _families = [
    (
      name: 'Fruity',
      color: Color(0xFFD9534F),
      notes: 'Blueberry, Strawberry, Peach, Bergamot, Sweet Orange, Blackcurrant',
      origins: 'Ethiopia (Washed & Natural), Kenya SL28, Panama, Rwanda',
      cue: 'Shines in light-to-medium roasts brewed at 92–94 °C on V60/Chemex.'
    ),
    (
      name: 'Floral',
      color: Color(0xFFD87A9E),
      notes: 'Jasmine, Orange Blossom, Chamomile, Rose Tea, Honeysuckle',
      origins: 'Ethiopian Yirgacheffe, Panamanian Gesha, High-Altitude Colombia',
      cue: 'Requires ultra-clean paper filtration & low-alkalinity balanced water.'
    ),
    (
      name: 'Sweet',
      color: Color(0xFFE09F3E),
      notes: 'Caramel, Brown Sugar, Honey, Maple Syrup, Vanilla, Molasses',
      origins: 'Colombia, Costa Rica (Honey Process), Guatemala, Brazil',
      cue: 'Unlocked when Extraction Yield sits cleanly inside the 18–22% sweet spot.'
    ),
    (
      name: 'Nutty / Cocoa',
      color: Color(0xFF7B4B2A),
      notes: 'Dark Chocolate, Milk Chocolate, Roasted Hazelnut, Almond, Peanut',
      origins: 'Brazil, Honduras, Peru, Classic House Espresso Blends',
      cue: 'Medium to medium-dark roasts; pairs effortlessly with steamed dairy & oat milk.'
    ),
    (
      name: 'Spices',
      color: Color(0xFFB55D35),
      notes: 'Cinnamon, Clove, Nutmeg, Cardamom, Black Pepper, Anise',
      origins: 'Guatemala, Sumatra, India Monsoon, Papua New Guinea',
      cue: 'Prominent in washed highland Central American and wet-hulled Indonesian lots.'
    ),
    (
      name: 'Roasted',
      color: Color(0xFF4A3429),
      notes: 'Toasted Malt, Smoky, Pipe Tobacco, Burnt Sugar, Ashy (in excess)',
      origins: 'Dark Italian / French Roast Profiles (Roast-Driven)',
      cue: 'Lower brew temp (86–89 °C) and tighter ratios keep dark roasts sweet, not acrid.'
    ),
    (
      name: 'Green / Herbal',
      color: Color(0xFF5D8A58),
      notes: 'Fresh Herb, Green Tea, Olive, Under-ripe Pea (defect if grassy)',
      origins: 'Sumatra (Herbal) or Under-Developed Roasts (Grassy)',
      cue: 'Delicate herbal notes can be lovely; sharp raw pea signals under-development.'
    ),
    (
      name: 'Sour / Fermented',
      color: Color(0xFFC5A33E),
      notes: 'Winey, Cider, Boozy Cherry (Anaerobic), Vinegar (defect)',
      origins: 'Experimental Anaerobic / Natural Lots or Under-Extracted Shots',
      cue: 'Pleasant sparkling winey fruit is specialty; harsh vinegar signals over-fermentation.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fam = _families[_selected];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.donut_large_rounded,
                    color: AppColors.caramel, size: 18),
                const SizedBox(width: 6),
                Text('Interactive Coffee Flavour Wheel',
                    style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 6),
            Text('Tap any wheel segment or chip to explore flavor notes:',
                style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            Center(
              child: GestureDetector(
                onTapUp: (details) {
                  final local = details.localPosition;
                  const center = Offset(110, 110);
                  final dx = local.dx - center.dx;
                  final dy = local.dy - center.dy;
                  var angle = math.atan2(dy, dx);
                  if (angle < 0) angle += 2 * math.pi;
                  final idx =
                      ((angle / (2 * math.pi)) * _families.length).floor() %
                          _families.length;
                  HapticService.selection();
                  setState(() => _selected = idx);
                },
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: CustomPaint(
                    painter: _FlavourWheelPainter(
                      colors: _families.map((f) => f.color).toList(),
                      selectedIndex: _selected,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List.generate(_families.length, (i) {
                return ChoiceChip(
                  label: Text(_families[i].name),
                  selected: i == _selected,
                  onSelected: (_) {
                    HapticService.selection();
                    setState(() => _selected = i);
                  },
                );
              }),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: fam.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: fam.color.withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fam.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: fam.color,
                      )),
                  const SizedBox(height: 6),
                  Text('Specific Descriptors: ${fam.notes}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurface)),
                  const SizedBox(height: 4),
                  Text('Typical Origins: ${fam.origins}',
                      style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text('Barista Cue: ${fam.cue}',
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlavourWheelPainter extends CustomPainter {
  _FlavourWheelPainter({required this.colors, required this.selectedIndex});
  final List<Color> colors;
  final int selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final sweep = (2 * math.pi) / colors.length;

    for (var i = 0; i < colors.length; i++) {
      final isSel = i == selectedIndex;
      final outerR = isSel ? 102.0 : 94.0;
      final rect = Rect.fromCircle(center: center, radius: outerR);
      final paint = Paint()
        ..color = colors[i].withValues(alpha: isSel ? 1.0 : 0.78)
        ..style = PaintingStyle.fill;
      canvas.drawArc(rect, i * sweep, sweep - 0.03, true, paint);

      if (isSel) {
        canvas.drawArc(
          rect,
          i * sweep,
          sweep - 0.03,
          true,
          Paint()
            ..color = AppColors.espressoBrown
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
    }

    // Inner neutral coffee ring
    canvas.drawCircle(center, 34, Paint()..color = AppColors.cream);
    canvas.drawCircle(center, 22, Paint()..color = AppColors.espressoBrown);
  }

  @override
  bool shouldRepaint(covariant _FlavourWheelPainter old) =>
      old.selectedIndex != selectedIndex;
}

/// 7. Interactive Brewing Control Chart (Extraction Yield % vs Strength TDS %)
class BrewingControlChartWidget extends StatefulWidget {
  const BrewingControlChartWidget({super.key});

  @override
  State<BrewingControlChartWidget> createState() =>
      _BrewingControlChartWidgetState();
}

class _BrewingControlChartWidgetState extends State<BrewingControlChartWidget> {
  int _selectedCell = 4; // Center = Ideal Sweet Spot

  static const _cells = [
    ('Strong & Under', 'Intense yet sharply sour. Grind finer & lengthen ratio slightly.'),
    ('Strong & Balanced', 'Rich, punchy & sweet. Dilute slightly (bypass) if too heavy.'),
    ('Strong & Bitter', 'Heavy, harsh & astringent. Grind coarser & loosen brew ratio.'),
    ('Medium & Under', 'Sour, sharp, thin finish. Grind finer or raise water temp +2 °C.'),
    ('IDEAL SWEET SPOT', '18–22% EY • 1.2–1.45% Filter / 9–11% Espresso TDS. Sweet, clean & balanced!'),
    ('Medium & Bitter', 'Dry, hollow, bitter finish. Grind coarser or lower water temp -2 °C.'),
    ('Weak & Under', 'Watery AND sour. Tighten ratio (more coffee) AND grind finer.'),
    ('Weak & Balanced', 'Clean & delicate yet light. Tighten ratio (e.g., 1:17 → 1:15).'),
    ('Weak & Bitter', 'Watery AND bitter/dry! Tighten ratio AND grind noticeably coarser.'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cell = _cells[_selectedCell];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.grid_view_rounded,
                    color: AppColors.slateWater, size: 18),
                const SizedBox(width: 6),
                Text('Interactive Brewing Control Chart',
                    style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 6),
            Text('Vertical = Strength (TDS %) • Horizontal = Extraction Yield (EY %)',
                style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 9,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 1.65,
              ),
              itemBuilder: (context, i) {
                final isCenter = i == 4;
                final isSel = i == _selectedCell;
                final bg = isCenter
                    ? AppColors.matchaSage.withValues(alpha: isSel ? 0.9 : 0.25)
                    : (isSel
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerHighest);
                return InkWell(
                  onTap: () {
                    HapticService.selection();
                    setState(() => _selectedCell = i);
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _cells[i].$1,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: isSel
                            ? (isCenter
                                ? Colors.white
                                : theme.colorScheme.onPrimary)
                            : (isCenter
                                ? AppColors.matchaSage
                                : theme.colorScheme.onSurface),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (_selectedCell == 4
                        ? AppColors.matchaSage
                        : AppColors.caramel)
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cell.$1, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(cell.$2, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 8. Layered Coffee Drink Cross-Section Visualizer (used in all 64 Recipes)
class DrinkLayerVisualizerWidget extends StatelessWidget {
  const DrinkLayerVisualizerWidget({
    super.key,
    required this.layers,
    this.height = 140,
  });

  final List<DrinkLayer> layers;
  final double height;

  Color _parseHex(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = layers.fold<double>(0, (s, l) => s + l.ratio);
    final safeTotal = total <= 0 ? 1.0 : total;

    return Row(
      children: [
        // Glass / Cup silhouette with stacked layers (bottom -> top)
        Container(
          width: 88,
          height: height,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
            border: Border.all(
              color: theme.colorScheme.outline,
              width: 2,
            ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(18),
            ),
            child: Column(
              children: layers.reversed.map((layer) {
                final flex = ((layer.ratio / safeTotal) * 100).round().clamp(8, 100);
                return Expanded(
                  flex: flex,
                  child: Container(color: _parseHex(layer.colorHex)),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: layers.reversed.map((layer) {
              final pct = ((layer.ratio / safeTotal) * 100).round();
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _parseHex(layer.colorHex),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        layer.label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text('$pct%', style: theme.textTheme.labelSmall),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
