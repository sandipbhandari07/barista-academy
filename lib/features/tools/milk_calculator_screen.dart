import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/coffee_math.dart';
import '../../core/utils/haptic_service.dart';

class MilkCalculatorScreen extends StatefulWidget {
  const MilkCalculatorScreen({super.key});

  @override
  State<MilkCalculatorScreen> createState() => _MilkCalculatorScreenState();
}

class _MilkCalculatorScreenState extends State<MilkCalculatorScreen> {
  double _cupOz = 8.0;
  double _espressoMl = 40.0;
  int _foamPercent = 25;
  String _tempLabel = '55–65 °C (Regular Sweetness)';
  String _selectedDrink = 'Café Latte';

  void _preset(
    String name,
    double oz,
    double espMl,
    int foam,
    String temp,
  ) {
    HapticService.selection();
    setState(() {
      _selectedDrink = name;
      _cupOz = oz;
      _espressoMl = espMl;
      _foamPercent = foam;
      _tempLabel = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final res = CoffeeMath.calculateMilk(
      cupSizeOz: _cupOz,
      espressoMl: _espressoMl,
      foamPercent: _foamPercent,
      targetTempC: _tempLabel,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Milk Pitching Calculator')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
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
                  'COLD MILK TO POUR ($_selectedDrink)'.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFFD89C66),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${res.coldMilkToPourMl.round()} ml',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '≈ ${CoffeeMath.mlToOz(res.coldMilkToPourMl).toStringAsFixed(1)} fl oz cold milk  •  ${res.recommendedPitcher}',
                  style: const TextStyle(
                    color: Color(0xFFCBD4DF),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Text('Beverage Presets', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                label: const Text('Piccolo (4 oz)'),
                onPressed: () =>
                    _preset('Piccolo', 4.5, 28, 18, '55–65 °C (Regular)'),
              ),
              ActionChip(
                label: const Text('Cortado (5 oz)'),
                onPressed: () =>
                    _preset('Cortado', 5, 42, 12, '65–70 °C (Cortado)'),
              ),
              ActionChip(
                label: const Text('Flat White (7 oz)'),
                onPressed: () =>
                    _preset('Flat White', 7.5, 42, 15, '65 °C (Silky)'),
              ),
              ActionChip(
                label: const Text('Cappuccino (8 oz)'),
                onPressed: () =>
                    _preset('Cappuccino', 8, 28, 45, '55–65 °C (Regular)'),
              ),
              ActionChip(
                label: const Text('Café Latte (10 oz)'),
                onPressed: () =>
                    _preset('Café Latte', 10, 28, 25, '65 °C (Silky)'),
              ),
              ActionChip(
                label: const Text('Double Grande (16 oz)'),
                onPressed: () =>
                    _preset('Double Grande', 16, 42, 22, '55–65 °C (Regular)'),
              ),
              ActionChip(
                label: const Text('Kids Steamer (10 oz)'),
                onPressed: () =>
                    _preset('Kids Steamer', 10, 0, 20, '55–60 °C STRICT MAX'),
              ),
            ],
          ),

          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Cup Size',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_cupOz.toStringAsFixed(1)} oz (${res.cupSizeMl.round()} ml)',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(color: AppColors.caramel),
                      ),
                    ],
                  ),
                  Slider(
                    value: _cupOz,
                    min: 4.0,
                    max: 20.0,
                    divisions: 32,
                    activeColor: AppColors.caramel,
                    onChanged: (v) => setState(() {
                      _selectedDrink = 'Custom';
                      _cupOz = v;
                    }),
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Espresso Volume',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall),
                      ),
                      const SizedBox(width: 8),
                      Text('${_espressoMl.round()} ml',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(color: AppColors.caramel)),
                    ],
                  ),
                  Slider(
                    value: _espressoMl,
                    min: 0.0,
                    max: 90.0,
                    divisions: 18,
                    activeColor: AppColors.caramel,
                    onChanged: (v) => setState(() => _espressoMl = v),
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Desired Microfoam',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall),
                      ),
                      const SizedBox(width: 8),
                      Text('$_foamPercent%',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(color: AppColors.caramel)),
                    ],
                  ),
                  Slider(
                    value: _foamPercent.toDouble(),
                    min: 10,
                    max: 55,
                    divisions: 9,
                    activeColor: AppColors.caramel,
                    onChanged: (v) => setState(() => _foamPercent = v.round()),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Steaming Specification',
                      style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Text('• Target Temperature: ${res.targetTempC}'),
                  Text('• Recommended Pitcher: ${res.recommendedPitcher}'),
                  Text(
                      '• Stretch Duration: ${_foamPercent <= 18 ? '1–2 sec (Flat White/Cortado)' : (_foamPercent <= 30 ? '2–3 sec (Latte microfoam)' : '4–5 sec (Cappuccino dome)')}'),
                  const SizedBox(height: 6),
                  Text(
                    'Tip: Pouring exact cold milk reduces café dairy waste by up to 25% while improving vortex rolling!',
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
}
