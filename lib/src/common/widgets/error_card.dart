import 'package:flutter/material.dart';

/// A Material 3 styled error card with retry functionality
///
/// Displays an error message with an optional retry button and icon.
/// Use this widget to show error states in a consistent way across the app.
class ErrorCard extends StatelessWidget {
  /// The error message to display
  final String message;

  /// Optional callback for retry action
  final VoidCallback? onRetry;

  /// Optional icon to show above the error message
  final IconData icon;

  /// Whether to show the card with elevation
  final bool elevated;

  const ErrorCard({
    super.key,
    required this.message,
    this.onRetry,
    this.icon = Icons.error_outline,
    this.elevated = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: elevated ? 2 : 0,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
