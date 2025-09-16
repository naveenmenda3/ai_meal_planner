import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screen.dart';

class AnalyzeTab extends ConsumerWidget {
  const AnalyzeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AnalyzeScreen();
  }
}
