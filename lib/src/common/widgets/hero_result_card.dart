import 'package:flutter/material.dart';

/// A widget that provides hero animation between preview and result
/// while also animating its children with scale and fade effects.
class HeroResultCard extends StatelessWidget {
  final String heroTag;
  final Widget child;
  final bool animate;
  final Duration duration;
  final Curve curve;

  const HeroResultCard({
    super.key,
    required this.heroTag,
    required this.child,
    this.animate = true,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeOut,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: heroTag,
      child: Card(
        child: animate
            ? TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.8, end: 1.0),
                duration: duration,
                curve: curve,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Opacity(
                      opacity: value,
                      child: child,
                    ),
                  );
                },
                child: child,
              )
            : child,
      ),
    );
  }
}
