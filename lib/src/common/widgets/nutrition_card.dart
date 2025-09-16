import 'package:flutter/material.dart';
import '../models/nutrition_summary.dart';

class NutritionCard extends StatelessWidget {
  final NutritionSummary nutrition;
  final bool animate;

  const NutritionCard({
    super.key,
    required this.nutrition,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nutrition Facts',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Divider(),
            _NutritionRow(
              label: 'Calories',
              value: nutrition.calories.toStringAsFixed(0),
              unit: 'kcal',
              animate: animate,
            ),
            _NutritionRow(
              label: 'Protein',
              value: nutrition.protein.toStringAsFixed(1),
              unit: 'g',
              animate: animate,
              delay: const Duration(milliseconds: 100),
            ),
            _NutritionRow(
              label: 'Carbs',
              value: nutrition.carbs.toStringAsFixed(1),
              unit: 'g',
              animate: animate,
              delay: const Duration(milliseconds: 200),
            ),
            _NutritionRow(
              label: 'Fat',
              value: nutrition.fat.toStringAsFixed(1),
              unit: 'g',
              animate: animate,
              delay: const Duration(milliseconds: 300),
            ),
            _NutritionRow(
              label: 'Fiber',
              value: nutrition.fiber.toStringAsFixed(1),
              unit: 'g',
              animate: animate,
              delay: const Duration(milliseconds: 400),
            ),
          ],
        ),
      ),
    );
  }
}

class _NutritionRow extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final bool animate;
  final Duration delay;

  const _NutritionRow({
    required this.label,
    required this.value,
    required this.unit,
    this.animate = true,
    this.delay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text('$value $unit'),
      ],
    );

    if (!animate) return row;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(20 * (1 - value), 0),
          child: child,
        ),
      ),
      child: row,
    );
  }
}
