import 'package:json_annotation/json_annotation.dart';
import 'nutrition_summary.dart';

part 'meal_plan.g.dart';

@JsonSerializable()
class DailyMealPlan {
  final List<Meal> meals;
  @JsonKey(name: 'total_nutrition')
  final NutritionSummary totalNutrition;
  final DateTime date;

  const DailyMealPlan({
    required this.meals,
    required this.totalNutrition,
    required this.date,
  });

  factory DailyMealPlan.fromJson(Map<String, dynamic> json) =>
      _$DailyMealPlanFromJson(json);

  Map<String, dynamic> toJson() => _$DailyMealPlanToJson(this);
}

@JsonSerializable()
class Meal {
  final String name;
  @JsonKey(name: 'meal_type')
  final MealType type;
  final NutritionSummary nutrition;
  final List<String> ingredients;
  final String recipe;

  const Meal({
    required this.name,
    required this.type,
    required this.nutrition,
    required this.ingredients,
    required this.recipe,
  });

  factory Meal.fromJson(Map<String, dynamic> json) => _$MealFromJson(json);

  Map<String, dynamic> toJson() => _$MealToJson(this);
}

@JsonEnum()
enum MealType {
  @JsonValue('breakfast')
  breakfast,
  @JsonValue('lunch')
  lunch,
  @JsonValue('dinner')
  dinner,
  @JsonValue('snack')
  snack
}
