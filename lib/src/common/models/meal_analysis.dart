import 'package:json_annotation/json_annotation.dart';
import 'nutrition_summary.dart';

part 'meal_analysis.g.dart';

@JsonSerializable()
class MealAnalysis {
  final int? id; // database id
  final String name;
  final String description;
  final NutritionSummary nutrition;
  final List<String> ingredients;
  final DateTime analyzedAt;

  const MealAnalysis({
    this.id,
    required this.name,
    required this.description,
    required this.nutrition,
    required this.ingredients,
    required this.analyzedAt,
  });

  MealAnalysis copyWith({
    int? id,
    String? name,
    String? description,
    NutritionSummary? nutrition,
    List<String>? ingredients,
    DateTime? analyzedAt,
  }) =>
      MealAnalysis(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        nutrition: nutrition ?? this.nutrition,
        ingredients: ingredients ?? this.ingredients,
        analyzedAt: analyzedAt ?? this.analyzedAt,
      );

  factory MealAnalysis.fromJson(Map<String, dynamic> json) =>
      _$MealAnalysisFromJson(json);

  Map<String, dynamic> toJson() => _$MealAnalysisToJson(this);
}
