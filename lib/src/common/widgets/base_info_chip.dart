import 'package:flutter/material.dart';

/// A base chip widget for displaying nutrition and ingredient information
///
/// Used as a foundation for specialized chips like NutrientChip and IngredientChip.
/// Provides consistent styling and layout for all chips in the app.
class BaseInfoChip extends StatelessWidget {
  /// The primary label text to display
  final String label;

  /// Optional value to display (e.g., amount of nutrient)
  final String? value;

  /// Optional unit text (e.g., "g" for grams)
  final String? unit;

  /// Background color of the chip
  final Color? backgroundColor;

  /// Whether the chip is selected (for filtering)
  final bool selected;

  /// Callback when the chip is tapped
  final VoidCallback? onTap;

  /// Icon to display at the start of the chip
  final IconData? icon;

  const BaseInfoChip({
    super.key,
    required this.label,
    this.value,
    this.unit,
    this.backgroundColor,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return RawChip(
      label: Wrap(
        spacing: 4,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 16,
              color: selected
                  ? colorScheme.onSecondaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
          ],
          Text(
            label,
            softWrap: true,
            overflow: TextOverflow.visible,
          ),
          if (value != null)
            Text(
              '$value${unit != null ? ' $unit' : ''}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
        ],
      ),
      selected: selected,
      onSelected: onTap != null ? (_) => onTap!() : null,
      backgroundColor: backgroundColor ?? colorScheme.surfaceVariant,
      selectedColor: colorScheme.secondaryContainer,
      labelStyle: TextStyle(
        color: selected
            ? colorScheme.onSecondaryContainer
            : colorScheme.onSurfaceVariant,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      visualDensity: VisualDensity.compact,
    );
  }
}
