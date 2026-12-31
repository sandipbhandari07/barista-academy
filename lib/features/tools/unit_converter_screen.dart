import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/coffee_math.dart';

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final _gramsCtrl = TextEditingController(text: '18');
  final _mlCtrl = TextEditingController(text: '180');
  final _tempCCtrl = TextEditingController(text: '65');
  final _barCtrl = TextEditingController(text: '9.0');

  @override
  void dispose() {
    _gramsCtrl.dispose();
    _mlCtrl.dispose();
    _tempCCtrl.dispose();
    _barCtrl.dispose();
    super.dispose();
  }

  double _nonNegative(String raw) {
    final parsed = double.tryParse(raw.trim());
    if (parsed == null || !parsed.isFinite || parsed < 0) return 0;
    return parsed;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grams = _nonNegative(_gramsCtrl.text);
    final ml = _nonNegative(_mlCtrl.text);
    final rawTemp = double.tryParse(_tempCCtrl.text.trim());
    final tempC = (rawTemp == null || !rawTemp.isFinite) ? 0.0 : rawTemp;
    final bar = _nonNegative(_barCtrl.text);

    return Scaffold(
      appBar: AppBar(title: const Text('Coffee Unit Converter')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          _converterCard(
            theme,
            title: 'Coffee Weight (Grams ↔ Ounces)',
            icon: Icons.scale_rounded,
            controller: _gramsCtrl,
            suffix: 'g',
            resultText:
                '${CoffeeMath.gramsToOunces(grams).toStringAsFixed(2)} oz  (1 oz = 28.35 g)',
          ),
          const SizedBox(height: 12),
          _converterCard(
            theme,
            title: 'Liquid Volume (Millilitres ↔ Fluid Oz)',
            icon: Icons.local_drink_rounded,
            controller: _mlCtrl,
            suffix: 'ml',
            resultText:
                '${CoffeeMath.mlToOz(ml).toStringAsFixed(2)} fl oz  (1 fl oz = 29.6 ml)',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.thermostat_rounded,
                          color: AppColors.caramel),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('Temperature (°C ↔ °F)',
                            style: theme.textTheme.titleSmall),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _tempCCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Degrees Celsius',
                      suffixText: '°C',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '= ${CoffeeMath.celsiusToFahrenheit(tempC).toStringAsFixed(1)} °F',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(color: AppColors.caramel),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _tempChip('Kids 50°C', '50'),
                      _tempChip('Milk 65°C', '65'),
                      _tempChip('Extra Hot 75°C', '75'),
                      _tempChip('Espresso 92°C', '92'),
                      _tempChip('Water Tap 96°C', '96'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _converterCard(
            theme,
            title: 'Machine Pressure (Bar ↔ PSI)',
            icon: Icons.speed_rounded,
            controller: _barCtrl,
            suffix: 'Bar',
            resultText:
                '${CoffeeMath.barToPsi(bar).toStringAsFixed(1)} PSI  (Steam 1.1–1.5 Bar | Brew 9 Bar)',
          ),
        ],
      ),
    );
  }

  Widget _tempChip(String label, String val) {
    return ActionChip(
      label: Text(label),
      onPressed: () {
        setState(() => _tempCCtrl.text = val);
      },
    );
  }

  Widget _converterCard(
    ThemeData theme, {
    required String title,
    required IconData icon,
    required TextEditingController controller,
    required String suffix,
    required String resultText,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.caramel),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleSmall),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(suffixText: suffix),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            Text(
              resultText,
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: AppColors.caramel, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
