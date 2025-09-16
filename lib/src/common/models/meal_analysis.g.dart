// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_analysis.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MealAnalysis _$MealAnalysisFromJson(Map<String, dynamic> json) => MealAnalysis(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String,
  description: json['description'] as String,
  nutrition: NutritionSummary.fromJson(
    json['nutrition'] as Map<String, dynamic>,
  ),
  ingredients: (json['ingredients'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  analyzedAt: DateTime.parse(json['analyzedAt'] as String),
);

Map<String, dynamic> _$MealAnalysisToJson(MealAnalysis instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'nutrition': instance.nutrition,
      'ingredients': instance.ingredients,
      'analyzedAt': instance.analyzedAt.toIso8601String(),
    };
