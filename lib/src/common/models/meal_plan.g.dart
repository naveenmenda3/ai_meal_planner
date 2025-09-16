// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DailyMealPlan _$DailyMealPlanFromJson(Map<String, dynamic> json) =>
    DailyMealPlan(
      meals: (json['meals'] as List<dynamic>)
          .map((e) => Meal.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalNutrition: NutritionSummary.fromJson(
        json['total_nutrition'] as Map<String, dynamic>,
      ),
      date: DateTime.parse(json['date'] as String),
    );

Map<String, dynamic> _$DailyMealPlanToJson(DailyMealPlan instance) =>
    <String, dynamic>{
      'meals': instance.meals,
      'total_nutrition': instance.totalNutrition,
      'date': instance.date.toIso8601String(),
    };

Meal _$MealFromJson(Map<String, dynamic> json) => Meal(
  name: json['name'] as String,
  type: $enumDecode(_$MealTypeEnumMap, json['meal_type']),
  nutrition: NutritionSummary.fromJson(
    json['nutrition'] as Map<String, dynamic>,
  ),
  ingredients: (json['ingredients'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  recipe: json['recipe'] as String,
);

Map<String, dynamic> _$MealToJson(Meal instance) => <String, dynamic>{
  'name': instance.name,
  'meal_type': _$MealTypeEnumMap[instance.type]!,
  'nutrition': instance.nutrition,
  'ingredients': instance.ingredients,
  'recipe': instance.recipe,
};

const _$MealTypeEnumMap = {
  MealType.breakfast: 'breakfast',
  MealType.lunch: 'lunch',
  MealType.dinner: 'dinner',
  MealType.snack: 'snack',
};
