import 'package:json_annotation/json_annotation.dart';

part 'meal_plan_preferences.g.dart';

enum DietaryPreference {
  @JsonValue('all')
  all('No Restrictions'),
  @JsonValue('vegetarian')
  vegetarian('Vegetarian'),
  @JsonValue('vegan')
  vegan('Vegan'),
  @JsonValue('gluten_free')
  glutenFree('Gluten Free'),
  @JsonValue('keto')
  keto('Keto'),
  @JsonValue('paleo')
  paleo('Paleo');

  final String displayName;
  const DietaryPreference(this.displayName);
}

enum MealType {
  @JsonValue('breakfast')
  breakfast('Breakfast'),
  @JsonValue('lunch')
  lunch('Lunch'),
  @JsonValue('dinner')
  dinner('Dinner'),
  @JsonValue('snack')
  snack('Snack');

  final String displayName;
  const MealType(this.displayName);
}

@JsonSerializable(explicitToJson: true)
class MacroRatios {
  final double proteinRatio;
  final double carbsRatio;
  final double fatRatio;

  const MacroRatios({
    required this.proteinRatio,
    required this.carbsRatio,
    required this.fatRatio,
  });

  MacroRatios copyWith({
    double? proteinRatio,
    double? carbsRatio,
    double? fatRatio,
  }) {
    return MacroRatios(
      proteinRatio: proteinRatio ?? this.proteinRatio,
      carbsRatio: carbsRatio ?? this.carbsRatio,
      fatRatio: fatRatio ?? this.fatRatio,
    );
  }

  factory MacroRatios.fromJson(Map<String, dynamic> json) =>
      _$MacroRatiosFromJson(json);

  Map<String, dynamic> toJson() => _$MacroRatiosToJson(this);
}

@JsonSerializable(explicitToJson: true)
class MealPlanPreferences {
  final DietaryPreference dietaryPreference;
  final List<String> allergies;
  final int calorieTarget;
  final MacroRatios macroRatios;
  @JsonKey(toJson: _mealTypesToJson, fromJson: _mealTypesFromJson)
  final Set<MealType> includedMeals;

  const MealPlanPreferences({
    required this.dietaryPreference,
    required this.allergies,
    required this.calorieTarget,
    required this.macroRatios,
    required this.includedMeals,
  });

  MealPlanPreferences copyWith({
    DietaryPreference? dietaryPreference,
    List<String>? allergies,
    int? calorieTarget,
    MacroRatios? macroRatios,
    Set<MealType>? includedMeals,
  }) {
    return MealPlanPreferences(
      dietaryPreference: dietaryPreference ?? this.dietaryPreference,
      allergies: allergies ?? List.from(this.allergies),
      calorieTarget: calorieTarget ?? this.calorieTarget,
      macroRatios: macroRatios ?? this.macroRatios,
      includedMeals: includedMeals ?? Set.from(this.includedMeals),
    );
  }

  factory MealPlanPreferences.fromJson(Map<String, dynamic> json) =>
      _$MealPlanPreferencesFromJson(json);

  Map<String, dynamic> toJson() => _$MealPlanPreferencesToJson(this);

  static List<String> _mealTypesToJson(Set<MealType> meals) =>
      meals.map((m) => m.name).toList();

  static Set<MealType> _mealTypesFromJson(List<dynamic> list) =>
      list.map((e) => MealType.values.byName(e as String)).toSet();
}
