import 'package:flutter/material.dart';
import '../services/env_service.dart';

class MockModeBanner extends StatelessWidget {
  final Widget child;

  const MockModeBanner({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Banner(
      message: 'MOCK MODE',
      location: BannerLocation.topEnd,
      color: Colors.orange,
      child: child,
      layoutDirection: TextDirection.ltr,
      textDirection: TextDirection.ltr,
      textStyle: const TextStyle(
        color: Colors.white,
        fontSize: 12.0,
        fontWeight: FontWeight.bold,
        height: 1.0,
      ),
    );
  }
}
