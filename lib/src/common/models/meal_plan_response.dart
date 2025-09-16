import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';
import 'nutrition_summary.dart';

part 'meal_plan_response.g.dart';

@JsonSerializable(explicitToJson: true)
class MealPlanResponse {
  final int? id;
  final List<DailyMeals>? meals;
  @JsonKey(fromJson: _nutritionFromJson, toJson: _nutritionToJson)
  final NutritionSummary? weeklyNutrition;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? generatedAt;

  const MealPlanResponse({
    this.id,
    this.meals,
    this.weeklyNutrition,
    this.generatedAt,
  });

  factory MealPlanResponse.fromJson(Map<String, dynamic> json) =>
      _$MealPlanResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MealPlanResponseToJson(this);

  static DateTime? _dateTimeFromJson(String? value) =>
      value == null ? null : DateTime.parse(value);

  static String? _dateTimeToJson(DateTime? value) =>
      value?.toIso8601String();

  static NutritionSummary? _nutritionFromJson(Map<String, dynamic>? json) =>
      json == null ? null : NutritionSummary.fromJson(json);

  static Map<String, dynamic>? _nutritionToJson(NutritionSummary? nutrition) =>
      nutrition?.toJson();

  factory MealPlanResponse.fromGenerativeResponse(String text) {
    try {
      // First try parsing as JSON
      final json = jsonDecode(text);
      if (json is Map<String, dynamic>) {
        return MealPlanResponse.fromJson(json);
      }
    } catch (_) {
      // Not JSON, fall through to markdown parsing
    }

    try {
      final lines = text.split('\n');
      final dailyMeals = <DailyMeals>[];

      String currentDay = '';
      List<Meal> currentMeals = [];

      for (final rawLine in lines) {
        final line = rawLine.trim();
        if (line.isEmpty) continue;

        // Day header
        if (line.startsWith('## ') || RegExp(r'^Day\s+\d+', caseSensitive: false).hasMatch(line)) {
          if (currentDay.isNotEmpty && currentMeals.isNotEmpty) {
            dailyMeals.add(DailyMeals(day: currentDay, meals: List.from(currentMeals)));
            currentMeals.clear();
          }
          currentDay = line.replaceAll(RegExp(r'^##?\s*'), '').trim();
          continue;
        }

        // Meal line examples:
        // - Breakfast - Oatmeal with Berries - 400 calories
        // Breakfast - Oatmeal - 400 calories
        if (line.contains('calories')) {
          var cleaned = line;
          if (cleaned.startsWith('-')) {
            cleaned = cleaned.replaceFirst(RegExp(r'^-\s*'), '');
          }
          final parts = cleaned.split(' - ').where((p) => p.trim().isNotEmpty).toList();
          if (parts.length >= 3) {
            final mealType = parts[0].trim();
            final mealName = parts[1].trim();
            final caloriesSegment = parts.sublist(2).join(' - ');
            final calMatch = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(caloriesSegment);
            final calories = calMatch != null ? double.tryParse(calMatch.group(1)!) ?? 0.0 : 0.0;

            final nutrition = NutritionSummary(
              calories: calories.toDouble(),
              protein: calories * 0.30 / 4,
              carbs: calories * 0.50 / 4,
              fat: calories * 0.20 / 9,
              fiber: calories * 0.015,
            );

            currentMeals.add(Meal(
              name: mealName,
              type: mealType,
              calories: calories.toDouble(),
              recipe: '',
              ingredients: const [],
              nutrition: nutrition,
            ));
          }
        }
      }

      if (currentDay.isNotEmpty && currentMeals.isNotEmpty) {
        dailyMeals.add(DailyMeals(day: currentDay, meals: List.from(currentMeals)));
      }

      // Aggregate weekly nutrition
      NutritionSummary? weeklyNutrition;
      if (dailyMeals.isNotEmpty) {
        double c = 0, p = 0, carb = 0, f = 0, fib = 0;
        for (final d in dailyMeals) {
          for (final m in d.meals) {
            c += m.nutrition.calories;
            p += m.nutrition.protein;
            carb += m.nutrition.carbs;
            f += m.nutrition.fat;
            fib += m.nutrition.fiber;
          }
        }
        weeklyNutrition = NutritionSummary(
          calories: c,
            protein: p,
            carbs: carb,
            fat: f,
            fiber: fib,
        );
      }

      return MealPlanResponse(
        meals: dailyMeals.isEmpty ? null : dailyMeals,
        weeklyNutrition: weeklyNutrition,
        generatedAt: DateTime.now(),
      );
    } catch (e) {
      return const MealPlanResponse();
    }
  }
}

@JsonSerializable(explicitToJson: true)
class DailyMeals {
  final String day;
  final List<Meal> meals;

  const DailyMeals({
    required this.day,
    required this.meals,
  });

  factory DailyMeals.fromJson(Map<String, dynamic> json) =>
      _$DailyMealsFromJson(json);

  Map<String, dynamic> toJson() => _$DailyMealsToJson(this);
}

@JsonSerializable(explicitToJson: true)
class Meal {
  final String name;
  final String type;
  final String recipe;
  final List<String> ingredients;
  @JsonKey(fromJson: _nutritionFromJson, toJson: _nutritionToJson)
  final NutritionSummary nutrition;
  final double calories;

  const Meal({
    required this.name,
    required this.type,
    required this.recipe,
    required this.ingredients,
    required this.nutrition,
    required this.calories,
  });

  factory Meal.fromJson(Map<String, dynamic> json) => _$MealFromJson(json);

  Map<String, dynamic> toJson() => _$MealToJson(this);

  static NutritionSummary _nutritionFromJson(Map<String, dynamic> json) =>
      NutritionSummary.fromJson(json);

  static Map<String, dynamic> _nutritionToJson(NutritionSummary nutrition) =>
      nutrition.toJson();
}
