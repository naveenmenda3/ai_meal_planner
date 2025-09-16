import 'package:flutter/material.dart';
import 'base_info_chip.dart';

/// A chip widget specifically designed for displaying nutrient information
///
/// Shows a nutrient name, amount, and unit in a Material 3 styled chip.
/// Optionally supports selection for filtering nutrients.
class NutrientChip extends StatelessWidget {
  /// The name of the nutrient (e.g., "Protein", "Carbs")
  final String nutrient;

  /// The amount of the nutrient
  final double amount;

  /// The unit of measurement (e.g., "g", "mg")
  final String unit;

  /// Whether the chip is selected
  final bool selected;

  /// Callback when the chip is tapped
  final VoidCallback? onTap;

  /// The icon to represent the nutrient
  final IconData? icon;

  const NutrientChip({
    super.key,
    required this.nutrient,
    required this.amount,
    required this.unit,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  /// Factory constructor for protein chip
  factory NutrientChip.protein({
    required double amount,
    bool selected = false,
    VoidCallback? onTap,
  }) {
    return NutrientChip(
      nutrient: 'Protein',
      amount: amount,
      unit: 'g',
      selected: selected,
      onTap: onTap,
      icon: Icons.egg_outlined,
    );
  }

  /// Factory constructor for carbs chip
  factory NutrientChip.carbs({
    required double amount,
    bool selected = false,
    VoidCallback? onTap,
  }) {
    return NutrientChip(
      nutrient: 'Carbs',
      amount: amount,
      unit: 'g',
      selected: selected,
      onTap: onTap,
      icon: Icons.grain,
    );
  }

  /// Factory constructor for fat chip
  factory NutrientChip.fat({
    required double amount,
    bool selected = false,
    VoidCallback? onTap,
  }) {
    return NutrientChip(
      nutrient: 'Fat',
      amount: amount,
      unit: 'g',
      selected: selected,
      onTap: onTap,
      icon: Icons.oil_barrel,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseInfoChip(
      label: nutrient,
      value: amount.toStringAsFixed(1),
      unit: unit,
      selected: selected,
      onTap: onTap,
      icon: icon,
      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
    );
  }
}
