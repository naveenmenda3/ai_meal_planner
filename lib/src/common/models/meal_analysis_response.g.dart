// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_analysis_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MealAnalysisResponse _$MealAnalysisResponseFromJson(
  Map<String, dynamic> json,
) => MealAnalysisResponse(
  title: json['title'] as String?,
  description: json['description'] as String?,
  nutritionalInfo: (json['nutritionalInfo'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, (e as num).toDouble()),
  ),
  ingredients: (json['ingredients'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  instructions: (json['instructions'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  calories: (json['calories'] as num?)?.toDouble(),
);

Map<String, dynamic> _$MealAnalysisResponseToJson(
  MealAnalysisResponse instance,
) => <String, dynamic>{
  'title': instance.title,
  'description': instance.description,
  'nutritionalInfo': instance.nutritionalInfo,
  'ingredients': instance.ingredients,
  'instructions': instance.instructions,
  'calories': instance.calories,
};
