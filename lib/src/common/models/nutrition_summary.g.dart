// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NutritionSummary _$NutritionSummaryFromJson(Map<String, dynamic> json) =>
    NutritionSummary(
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      fiber: (json['fiber'] as num).toDouble(),
    );

Map<String, dynamic> _$NutritionSummaryToJson(NutritionSummary instance) =>
    <String, dynamic>{
      'calories': instance.calories,
      'protein': instance.protein,
      'carbs': instance.carbs,
      'fat': instance.fat,
      'fiber': instance.fiber,
    };
