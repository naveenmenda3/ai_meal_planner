import 'package:flutter/material.dart';
import 'features/analysis/analyze_screen.dart';
import 'features/history/history_screen.dart';
import 'features/planner/planner_screen.dart';

Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case '/':
      return MaterialPageRoute(builder: (_) => const AnalyzeScreen());
    case '/analyze':
      return MaterialPageRoute(builder: (_) => const AnalyzeScreen());
    case '/history':
      return MaterialPageRoute(builder: (_) => const HistoryScreen());
    case '/planner':
      return MaterialPageRoute(builder: (_) => const PlannerScreen());
    default:
      return MaterialPageRoute(
        builder: (_) => Scaffold(
          body: Center(
            child: Text('No route defined for ${settings.name}'),
          ),
        ),
      );
  }
}
