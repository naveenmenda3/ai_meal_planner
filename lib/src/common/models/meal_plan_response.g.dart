// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_plan_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MealPlanResponse _$MealPlanResponseFromJson(Map<String, dynamic> json) =>
    MealPlanResponse(
      id: (json['id'] as num?)?.toInt(),
      meals: (json['meals'] as List<dynamic>?)
          ?.map((e) => DailyMeals.fromJson(e as Map<String, dynamic>))
          .toList(),
      weeklyNutrition: MealPlanResponse._nutritionFromJson(
        json['weeklyNutrition'] as Map<String, dynamic>?,
      ),
      generatedAt: MealPlanResponse._dateTimeFromJson(
        json['generatedAt'] as String?,
      ),
    );

Map<String, dynamic> _$MealPlanResponseToJson(MealPlanResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'meals': instance.meals?.map((e) => e.toJson()).toList(),
      'weeklyNutrition': MealPlanResponse._nutritionToJson(
        instance.weeklyNutrition,
      ),
      'generatedAt': MealPlanResponse._dateTimeToJson(instance.generatedAt),
    };

DailyMeals _$DailyMealsFromJson(Map<String, dynamic> json) => DailyMeals(
  day: json['day'] as String,
  meals: (json['meals'] as List<dynamic>)
      .map((e) => Meal.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$DailyMealsToJson(DailyMeals instance) =>
    <String, dynamic>{
      'day': instance.day,
      'meals': instance.meals.map((e) => e.toJson()).toList(),
    };

Meal _$MealFromJson(Map<String, dynamic> json) => Meal(
  name: json['name'] as String,
  type: json['type'] as String,
  recipe: json['recipe'] as String,
  ingredients: (json['ingredients'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  nutrition: Meal._nutritionFromJson(json['nutrition'] as Map<String, dynamic>),
  calories: (json['calories'] as num).toDouble(),
);

Map<String, dynamic> _$MealToJson(Meal instance) => <String, dynamic>{
  'name': instance.name,
  'type': instance.type,
  'recipe': instance.recipe,
  'ingredients': instance.ingredients,
  'nutrition': Meal._nutritionToJson(instance.nutrition),
  'calories': instance.calories,
};
