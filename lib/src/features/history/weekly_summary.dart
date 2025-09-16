import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../common/models/meal_analysis.dart';
import '../analysis/meal_analysis_notifier.dart';

class WeeklySummary {
  final Map<DateTime, List<MealAnalysis>> dailyAnalyses;
  final double totalCalories;
  final double avgCaloriesPerDay;

  WeeklySummary({
    required this.dailyAnalyses,
    required this.totalCalories,
    required this.avgCaloriesPerDay,
  });

  static WeeklySummary fromAnalyses(List<MealAnalysis> analyses) {
    // Get dates for the last 7 days
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));

    // Filter and group analyses by day
    final Map<DateTime, List<MealAnalysis>> dailyGroups = {};
    double totalCalories = 0;

    for (var analysis in analyses) {
      if (analysis.analyzedAt.isAfter(weekAgo)) {
        final date = DateTime(
          analysis.analyzedAt.year,
          analysis.analyzedAt.month,
          analysis.analyzedAt.day,
        );

        dailyGroups.putIfAbsent(date, () => []).add(analysis);
        totalCalories += analysis.nutrition.calories;
      }
    }

    return WeeklySummary(
      dailyAnalyses: dailyGroups,
      totalCalories: totalCalories,
      avgCaloriesPerDay: totalCalories / 7,
    );
  }
}

final weeklySummaryProvider = Provider.autoDispose<AsyncValue<WeeklySummary>>((ref) {
  final analysesValue = ref.watch(previousAnalysesProvider);

  return analysesValue.when(
    data: (analyses) => AsyncValue.data(WeeklySummary.fromAnalyses(analyses)),
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});
