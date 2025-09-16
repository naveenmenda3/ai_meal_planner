import 'package:flutter/material.dart';
import 'base_info_chip.dart';

/// A chip widget for displaying ingredient information
///
/// Shows an ingredient name in a Material 3 styled chip.
/// Supports selection for filtering ingredients and customizable icons.
class IngredientChip extends StatelessWidget {
  /// The name of the ingredient
  final String ingredient;

  /// Whether the chip is selected
  final bool selected;

  /// Callback when the chip is tapped
  final VoidCallback? onTap;

  /// Optional amount of the ingredient
  final String? amount;

  const IngredientChip({
    super.key,
    required this.ingredient,
    this.selected = false,
    this.onTap,
    this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return BaseInfoChip(
      label: ingredient,
      value: amount,
      selected: selected,
      onTap: onTap,
      icon: Icons.restaurant,
      backgroundColor: Theme.of(context).colorScheme.tertiaryContainer.withOpacity(0.5),
    );
  }
}
