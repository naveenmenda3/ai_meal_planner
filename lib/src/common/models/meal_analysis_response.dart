import 'package:json_annotation/json_annotation.dart';
import 'dart:convert';

part 'meal_analysis_response.g.dart';

@JsonSerializable()
class MealAnalysisResponse {
  final String? title; // parsed meal title
  final String? description; // optional longer description
  final Map<String, double>? nutritionalInfo; // keys: calories, protein, carbs, fat, fiber
  final List<String>? ingredients;
  final List<String>? instructions;
  final double? calories; // convenience

  MealAnalysisResponse({
    this.title,
    this.description,
    this.nutritionalInfo,
    this.ingredients,
    this.instructions,
    this.calories,
  });

  factory MealAnalysisResponse.fromJson(Map<String, dynamic> json) =>
      _$MealAnalysisResponseFromJson(json);
  Map<String, dynamic> toJson() => _$MealAnalysisResponseToJson(this);

  /// Parse a Gemini plain text response into structured data.
  /// Heuristics to robustly extract: title, nutrition numbers, ingredients, instructions.
  static MealAnalysisResponse fromGeminiText(String raw) {
    // Normalize line endings and strip code fences / markdown formatting.
    var text = raw
        .replaceAll('```', ' ')
        .replaceAll('**', '')
        .replaceAll('__', '')
        .replaceAll('\r', '');

    // Collapse multiple blank lines
    text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n');

    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    String? title;
    final nutrition = <String, double>{};
    final ingredients = <String>[];
    final instructions = <String>[];

    bool inIngredients = false;
    bool inInstructions = false;

    // Case-insensitive nutrient keywords lists
    final nutrientKeys = <String, List<String>>{
      'calories': ['calories', 'kcal'],
      'protein': ['protein'],
      'carbs': ['carbs', 'carbohydrate', 'carbohydrates'],
      'fat': ['fat', 'fats'],
      'fiber': ['fiber', 'fibre'],
    };

    // Helper to detect and parse a nutrient line. Supports ranges (e.g., 300-400, 25-35g)
    double? _extractValue(String line, List<String> variants) {
      final lower = line.toLowerCase();
      if (!variants.any((v) => lower.contains(v))) return null;
      // Capture first number or an average of a range
      final rangeRegex = RegExp(r'(\d+(?:\.\d+)?)(?:\s*[-–]\s*(\d+(?:\.\d+)?))?');
      final match = rangeRegex.firstMatch(lower);
      if (match == null) return null;
      final v1 = double.tryParse(match.group(1)!);
      final v2 = match.group(2) != null ? double.tryParse(match.group(2)!) : null;
      if (v1 == null) return null;
      if (v2 != null) return ((v1 + v2) / 2.0); // average the range
      return v1;
    }

    // Identify title: first plausible line before ingredients header
    for (final line in lines) {
      final lower = line.toLowerCase();
      if (lower.startsWith('ingredients') || lower.startsWith('ingredient:')) break;
      final hasNutrientWord = nutrientKeys.values.any((list) => list.any((v) => lower.contains(v)));
      if (!hasNutrientWord &&
          !lower.startsWith('nutrition') &&
          !lower.contains('nutrition facts') &&
          !lower.startsWith('calories') &&
          line.length <= 80 &&
          RegExp(r'[a-zA-Z]').hasMatch(line)) {
        title = line.replaceAll(RegExp(r'^(meal name:|title:)\s*', caseSensitive: false), '').trim();
        break;
      }
    }

    // Parse nutrition across lines (keep first captured value per nutrient)
    for (final line in lines) {
      for (final entry in nutrientKeys.entries) {
        if (nutrition.containsKey(entry.key)) continue; // keep first
        final value = _extractValue(line, entry.value);
        if (value != null && value > 0) {
          nutrition[entry.key] = value;
        }
      }
    }

    // Ingredient / instruction parsing
    for (final line in lines) {
      final lower = line.toLowerCase();
      if (lower.startsWith('ingredients')) {
        inIngredients = true; inInstructions = false; continue; }
      if (lower.startsWith('instructions') || lower.startsWith('steps') || lower.startsWith('directions')) {
        inInstructions = true; inIngredients = false; continue; }

      final bullet = RegExp(r'^(?:[-*•]|\d+\.|\d+\))\s*(.+)$');
      final bulletMatch = bullet.firstMatch(line);

      bool _isNutrientLine(String content) {
        final lc = content.toLowerCase();
        return nutrientKeys.values.any((variants) => variants.any((v) => lc.contains(v))) && RegExp(r'\d').hasMatch(lc);
      }

      if (inIngredients && bulletMatch != null) {
        final item = bulletMatch.group(1)!.trim();
        if (!_isNutrientLine(item)) ingredients.add(_cleanIngredient(item));
        continue;
      }
      if (inInstructions && bulletMatch != null) {
        instructions.add(bulletMatch.group(1)!.trim());
        continue;
      }

      // Loose ingredient capture: short lines in ingredient section without bullets
      if (inIngredients && !lower.startsWith('instruction')) {
        if (!lower.startsWith('ingredient') &&
            line.split(' ').length <= 6 &&
            RegExp(r'[a-zA-Z]').hasMatch(line) &&
            !_isNutrientLine(line)) {
          ingredients.add(_cleanIngredient(line));
        }
      }
    }

    // Deduce calories if missing but macros present
    if (!nutrition.containsKey('calories')) {
      final p = nutrition['protein'] ?? 0;
      final c = nutrition['carbs'] ?? 0;
      final f = nutrition['fat'] ?? 0;
      final estimate = (p * 4) + (c * 4) + (f * 9);
      if (estimate > 0) nutrition['calories'] = double.parse(estimate.toStringAsFixed(0));
    }

    // Build description excluding certain lines
    final buffer = StringBuffer();
    for (final line in lines) {
      final lower = line.toLowerCase();
      final isTitleLine = title != null && line == title;
      final isSectionHeader = lower.startsWith('ingredients') || lower.startsWith('instructions') || lower.startsWith('steps') || lower.startsWith('directions');
      final isNutrient = nutrientKeys.values.any((list) => list.any((v) => lower.contains(v))) && RegExp(r'\d').hasMatch(lower);
      if (isTitleLine || isSectionHeader || isNutrient) continue;
      if (lower.startsWith('note:') || lower.startsWith('disclaimer')) continue;
      if (line.length < 3) continue;
      buffer.writeln(line);
    }

    final description = buffer.toString().trim().isEmpty ? null : buffer.toString().trim();

    return MealAnalysisResponse(
      title: title,
      description: description,
      nutritionalInfo: nutrition.isEmpty ? null : nutrition,
      ingredients: ingredients.isEmpty ? null : ingredients,
      instructions: instructions.isEmpty ? null : instructions,
      calories: nutrition['calories'],
    );
  }

  static MealAnalysisResponse fromFlexible(String raw) {
    // Try JSON first
    try {
      final jsonStart = raw.indexOf('{');
      final jsonEnd = raw.lastIndexOf('}');
      if (jsonStart != -1 && jsonEnd != -1 && jsonEnd > jsonStart) {
        final maybe = raw.substring(jsonStart, jsonEnd + 1);
        final decoded = _tryDecodeJson(maybe);
        if (decoded != null) {
          // Normalize keys
          final nutrition = <String,double>{};
          if (decoded['nutrition'] is Map) {
            (decoded['nutrition'] as Map).forEach((k,v){
              final key = k.toString().toLowerCase();
              final num? valNum = v is num ? v : num.tryParse(v.toString());
              if (valNum != null) nutrition[key] = valNum.toDouble();
            });
          }
          return MealAnalysisResponse(
            title: (decoded['title'] ?? decoded['name'])?.toString(),
            description: decoded['description']?.toString(),
            nutritionalInfo: nutrition.isEmpty? null : nutrition,
            ingredients: (decoded['ingredients'] as List?)?.map((e)=> e.toString()).toList(),
            calories: nutrition['calories'],
          );
        }
      }
    } catch(_) {}
    return fromGeminiText(raw);
  }

  static Map<String,dynamic>? _tryDecodeJson(String s){
    try { return jsonDecode(s) as Map<String,dynamic>; } catch(_) { return null; }
  }

  static String _cleanIngredient(String input) {
    return input
        .replaceAll(RegExp(r'^-\s*'), '')
        .replaceAll(RegExp(r'^•\s*'), '')
        .replaceAll(RegExp(r'^\d+\.|\d+\)\s*'), '')
        .trim();
  }
}
