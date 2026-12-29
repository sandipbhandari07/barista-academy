import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/coffee_math.dart';
import '../../core/utils/haptic_service.dart';

class EspressoCalculatorScreen extends StatefulWidget {
  const EspressoCalculatorScreen({super.key});

  @override
  State<EspressoCalculatorScreen> createState() =>
      _EspressoCalculatorScreenState();
}

class _EspressoCalculatorScreenState extends State<EspressoCalculatorScreen> {
  double _dose = 18.0;
  double _yield = 45.0;
  int _seconds = 28;
  double _tds = 9.5;

  void _applyPreset(double dose, double ratio, int secs) {
    HapticService.selection();
    setState(() {
      _dose = dose;
      _yield = double.parse((dose * ratio).toStringAsFixed(1));
      _seconds = secs;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = CoffeeMath.analyzeEspresso(
      doseGrams: _dose,
      yieldGrams: _yield,
      extractionSeconds: _seconds,
    );
    final ey = CoffeeMath.extractionYieldPercent(
      doseGrams: _dose,
      beverageWeightGrams: _yield,
      tdsPercent: _tds,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Espresso Calculator')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          // Live Ratio Result Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1F2631), Color(0xFF12161D)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                Text(
                  result.styleLabel.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFFD89C66),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '1 : ${result.ratio.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '${_dose.toStringAsFixed(1)} g in  →  ${_yield.toStringAsFixed(1)} g/ml out  •  $_seconds s',
                  style: const TextStyle(
                    color: Color(0xFFCBD4DF),
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Text('Target Ratio Presets', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                label: const Text('Ristretto 1:1.5'),
                onPressed: () => _applyPreset(18, 1.5, 27),
              ),
              ActionChip(
                label: const Text('Normale 1:2.0'),
                onPressed: () => _applyPreset(18, 2.0, 28),
              ),
              ActionChip(
                label: const Text('Café Std 1:2.5'),
                onPressed: () => _applyPreset(18, 2.5, 28),
              ),
              ActionChip(
                label: const Text('Single 1:2.5'),
                onPressed: () => _applyPreset(10, 2.5, 26),
              ),
              ActionChip(
                label: const Text('Lungo 1:3.3'),
                onPressed: () => _applyPreset(18, 3.3, 30),
              ),
            ],
          ),

          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _sliderRow(
                    theme,
                    'Dry Coffee Dose',
                    '${_dose.toStringAsFixed(1)} g',
                    _dose,
                    7.0,
                    24.0,
                    34,
                    (v) => setState(() => _dose = v),
                  ),
                  const Divider(height: 22),
                  _sliderRow(
                    theme,
                    'Beverage Yield',
                    '${_yield.toStringAsFixed(1)} g / ml',
                    _yield,
                    15.0,
                    85.0,
                    140,
                    (v) => setState(() => _yield = v),
                  ),
                  const Divider(height: 22),
                  _sliderRow(
                    theme,
                    'Extraction Time',
                    '$_seconds sec',
                    _seconds.toDouble(),
                    10.0,
                    50.0,
                    40,
                    (v) => setState(() => _seconds = v.round()),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Diagnosis Card
          Card(
            color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.35),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Extraction Analysis', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(result.diagnosis, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 10),
                  Text('Expected Cup Profile', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(result.tastingNotes, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Optional Refractometer Extraction Yield % Calculator
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Refractometer EY % Check',
                          style: theme.textTheme.titleSmall),
                      Text(
                        '${ey.toStringAsFixed(1)}% EY',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: (ey >= 18 && ey <= 22.5)
                              ? AppColors.matchaSage
                              : AppColors.caramel,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  _sliderRow(
                    theme,
                    'Measured Brew TDS',
                    '${_tds.toStringAsFixed(1)}%',
                    _tds,
                    6.0,
                    14.0,
                    80,
                    (v) => setState(() => _tds = v),
                  ),
                  Text(
                    'Classic balanced target: 18–22% Extraction Yield. Always calibrate by taste.',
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

  Widget _sliderRow(
    ThemeData theme,
    String label,
    String valText,
    double value,
    double min,
    double max,
    int divisions,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              valText,
              style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.caramel, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          activeColor: AppColors.caramel,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
