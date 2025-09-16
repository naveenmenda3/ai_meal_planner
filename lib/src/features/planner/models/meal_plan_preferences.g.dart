// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_plan_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MacroRatios _$MacroRatiosFromJson(Map<String, dynamic> json) => MacroRatios(
  proteinRatio: (json['proteinRatio'] as num).toDouble(),
  carbsRatio: (json['carbsRatio'] as num).toDouble(),
  fatRatio: (json['fatRatio'] as num).toDouble(),
);

Map<String, dynamic> _$MacroRatiosToJson(MacroRatios instance) =>
    <String, dynamic>{
      'proteinRatio': instance.proteinRatio,
      'carbsRatio': instance.carbsRatio,
      'fatRatio': instance.fatRatio,
    };

MealPlanPreferences _$MealPlanPreferencesFromJson(Map<String, dynamic> json) =>
    MealPlanPreferences(
      dietaryPreference: $enumDecode(
        _$DietaryPreferenceEnumMap,
        json['dietaryPreference'],
      ),
      allergies: (json['allergies'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      calorieTarget: (json['calorieTarget'] as num).toInt(),
      macroRatios: MacroRatios.fromJson(
        json['macroRatios'] as Map<String, dynamic>,
      ),
      includedMeals: MealPlanPreferences._mealTypesFromJson(
        json['includedMeals'] as List,
      ),
    );

Map<String, dynamic> _$MealPlanPreferencesToJson(
  MealPlanPreferences instance,
) => <String, dynamic>{
  'dietaryPreference': _$DietaryPreferenceEnumMap[instance.dietaryPreference]!,
  'allergies': instance.allergies,
  'calorieTarget': instance.calorieTarget,
  'macroRatios': instance.macroRatios.toJson(),
  'includedMeals': MealPlanPreferences._mealTypesToJson(instance.includedMeals),
};

const _$DietaryPreferenceEnumMap = {
  DietaryPreference.all: 'all',
  DietaryPreference.vegetarian: 'vegetarian',
  DietaryPreference.vegan: 'vegan',
  DietaryPreference.glutenFree: 'gluten_free',
  DietaryPreference.keto: 'keto',
  DietaryPreference.paleo: 'paleo',
};
