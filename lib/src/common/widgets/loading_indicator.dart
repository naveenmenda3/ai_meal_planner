import 'package:flutter/material.dart';

/// A loading indicator with optional label text
///
/// Shows a centered loading spinner with an optional message below it.
/// Uses Material 3 circular progress indicator with brand color.
class LoadingIndicator extends StatelessWidget {
  /// Optional message to display below the loading spinner
  final String? message;

  /// Whether to show the loading indicator in an overlay
  final bool useOverlay;

  const LoadingIndicator({
    super.key,
    this.message,
    this.useOverlay = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            Theme.of(context).colorScheme.primary,
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 16),
          Text(
            message!,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );

    if (!useOverlay) {
      return Center(child: content);
    }

    return Container(
      color: Theme.of(context).colorScheme.surface.withOpacity(0.8),
      child: Center(child: content),
    );
  }
}
