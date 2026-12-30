import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/coffee_math.dart';
import '../../core/utils/haptic_service.dart';

class CoffeeWaterCalculatorScreen extends StatefulWidget {
  const CoffeeWaterCalculatorScreen({super.key});

  @override
  State<CoffeeWaterCalculatorScreen> createState() =>
      _CoffeeWaterCalculatorScreenState();
}

class _CoffeeWaterCalculatorScreenState
    extends State<CoffeeWaterCalculatorScreen> {
  double _coffeeGrams = 20.0;
  double _ratio = 16.0;
  bool _lockWater = false;
  double _waterMl = 320.0;

  void _setCoffee(double g) {
    setState(() {
      _coffeeGrams = g;
      _waterMl = CoffeeMath.waterForCoffee(g, _ratio);
    });
  }

  void _setWater(double ml) {
    setState(() {
      _waterMl = ml;
      _coffeeGrams = CoffeeMath.coffeeForWater(ml, _ratio);
    });
  }

  void _setRatio(double r) {
    setState(() {
      _ratio = r;
      if (_lockWater) {
        _coffeeGrams = CoffeeMath.coffeeForWater(_waterMl, r);
      } else {
        _waterMl = CoffeeMath.waterForCoffee(_coffeeGrams, r);
      }
    });
  }

  void _preset(double coffee, double ratio) {
    HapticService.selection();
    setState(() {
      _coffeeGrams = coffee;
      _ratio = ratio;
      _waterMl = CoffeeMath.waterForCoffee(coffee, ratio);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloomMl = _coffeeGrams * 3.0;
    final cups = (_waterMl / 240.0);

    return Scaffold(
      appBar: AppBar(title: const Text('Coffee-to-Water Calculator')),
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
            child: Row(
              children: [
                Expanded(
                  child: _metricCol(
                      'COFFEE', '${_coffeeGrams.toStringAsFixed(1)} g'),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text(':',
                      style: TextStyle(
                          color: Color(0xFFD89C66),
                          fontSize: 24,
                          fontWeight: FontWeight.w800)),
                ),
                Expanded(child: _metricCol('WATER', '${_waterMl.round()} ml')),
                Expanded(
                    child:
                        _metricCol('RATIO', '1:${_ratio.toStringAsFixed(1)}')),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Text('Brewing Method Presets', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                label: const Text('V60 (1:16)'),
                onPressed: () => _preset(20, 16),
              ),
              ActionChip(
                label: const Text('AeroPress (1:14)'),
                onPressed: () => _preset(20, 14),
              ),
              ActionChip(
                label: const Text('French Press (1:14)'),
                onPressed: () => _preset(25, 14),
              ),
              ActionChip(
                label: const Text('Chemex (1:15)'),
                onPressed: () => _preset(30, 15),
              ),
              ActionChip(
                label: const Text('Batch 2L (1:16.7)'),
                onPressed: () => _preset(120, 16.7),
              ),
              ActionChip(
                label: const Text('Cold Brew (1:8)'),
                onPressed: () => _preset(100, 8),
              ),
            ],
          ),

          const SizedBox(height: 14),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Calculate Coffee from Target Water',
                style: theme.textTheme.titleSmall),
            subtitle: const Text('Lock total water volume while tuning ratio'),
            value: _lockWater,
            activeThumbColor: AppColors.caramel,
            onChanged: (v) => setState(() => _lockWater = v),
          ),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Coffee Weight',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall),
                      ),
                      const SizedBox(width: 8),
                      Text('${_coffeeGrams.toStringAsFixed(1)} g',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(color: AppColors.caramel)),
                    ],
                  ),
                  Slider(
                    value: _coffeeGrams.clamp(8.0, 150.0),
                    min: 8,
                    max: 150,
                    activeColor: AppColors.caramel,
                    onChanged: _setCoffee,
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Water Volume',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall),
                      ),
                      const SizedBox(width: 8),
                      Text('${_waterMl.round()} ml',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(color: AppColors.slateWater)),
                    ],
                  ),
                  Slider(
                    value: _waterMl.clamp(100.0, 2200.0),
                    min: 100,
                    max: 2200,
                    activeColor: AppColors.slateWater,
                    onChanged: _setWater,
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Brew Ratio',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall),
                      ),
                      const SizedBox(width: 8),
                      Text('1 : ${_ratio.toStringAsFixed(1)}',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(color: AppColors.caramel)),
                    ],
                  ),
                  Slider(
                    value: _ratio.clamp(6.0, 20.0),
                    min: 6.0,
                    max: 20.0,
                    divisions: 28,
                    activeColor: AppColors.caramel,
                    onChanged: _setRatio,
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
                  Text('Pour-Over Schedule Guide',
                      style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Text('• First Pour (Bloom 3× dose, 45 s): ${bloomMl.round()} ml'),
                  Text(
                      '• Remaining Brew Water: ${(_waterMl - bloomMl).clamp(0, 5000).round()} ml'),
                  Text(
                      '• Estimated 8 oz (240 ml) Servings: ${cups.toStringAsFixed(1)} cups'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCol(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFCBD4DF),
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}
