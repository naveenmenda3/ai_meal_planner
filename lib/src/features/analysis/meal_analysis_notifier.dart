import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../common/models/meal_analysis.dart';
import '../../common/models/nutrition_summary.dart';
import '../../common/models/meal_analysis_response.dart';
import '../../common/services/gemini_api_client.dart';
import '../../common/services/gemini_api_exception.dart';
import '../../common/services/local_db.dart';

class MealAnalysisNotifier extends StateNotifier<AsyncValue<MealAnalysis?>> {
  final GeminiApiClient _apiClient;
  final LocalDbService _dbService;

  MealAnalysisNotifier(this._apiClient, this._dbService)
      : super(const AsyncValue<MealAnalysis?>.data(null));

  /// Analyzes a meal image using the Gemini Vision API and saves to local DB
  Future<void> analyzeMeal(File image) async {
    state = const AsyncValue.loading();

    try {
      final response = await _apiClient.analyzeMeal(image: image);

      // Extract nutrition with fallbacks
      final n = response.nutritionalInfo ?? {};
      double calories = n['calories'] ?? response.calories ?? 0.0;
      double protein = n['protein'] ?? 0.0;
      double carbs = n['carbs'] ?? 0.0;
      double fat = n['fat'] ?? 0.0;
      double fiber = n['fiber'] ?? 0.0;

      final allZero = [calories, protein, carbs, fat, fiber].every((v) => v == 0);
      if (allZero && response.description != null) {
        final descLower = response.description!.toLowerCase();
        double _match(String key) {
          final m = RegExp('$key[^0-9]*([0-9]+(?:\\.[0-9]+)?)').firstMatch(descLower);
          if (m != null) return double.tryParse(m.group(1)!) ?? 0.0;
          return 0.0;
        }
        protein = _match('protein');
        carbs = _match('carb');
        fat = _match('fat');
        fiber = _match('fiber');
        if (calories == 0) calories = _match('calories');
      }

      final name = response.title?.isNotEmpty == true
          ? response.title!.trim()
          : (response.description != null && response.description!.length <= 60
              ? response.description!
              : (response.ingredients != null && response.ingredients!.isNotEmpty
                  ? response.ingredients!.first
                  : 'Unknown Meal'));

      final baseAnalysis = MealAnalysis(
        name: name,
        description: response.description ?? response.title ?? name,
        nutrition: NutritionSummary(
          calories: calories,
          protein: protein,
          carbs: carbs,
          fat: fat,
          fiber: fiber,
        ),
        ingredients: response.ingredients ?? [],
        analyzedAt: DateTime.now(),
      );

      MealAnalysis finalAnalysis = baseAnalysis;
      try {
        final id = await _dbService.insertMealAnalysis(baseAnalysis);
        finalAnalysis = baseAnalysis.copyWith(id: id);
      } catch (dbError, dbStack) {
        // Log DB failure but continue with in-memory result
        // ignore: avoid_print
        print('[MealAnalysisNotifier] DB insert failed: $dbError');
        // ignore: avoid_print
        print(dbStack);
      }

      state = AsyncValue.data(finalAnalysis);
    } catch (error, stackTrace) {
      // Log original error for diagnostics
      // ignore: avoid_print
      print('[MealAnalysisNotifier] analyzeMeal error: $error');
      // ignore: avoid_print
      print(stackTrace);
      state = AsyncValue.error(
        error is GeminiApiException
            ? error
            : GeminiApiException(message: 'Failed to analyze meal'),
        stackTrace,
      );
    }
  }

  /// Clear the current analysis state
  void clearAnalysis() {
    state = const AsyncValue.data(null);
  }

  /// Load all previous analyses from local DB
  Future<List<MealAnalysis>> loadPreviousAnalyses() async {
    try {
      return await _dbService.getAllAnalyses();
    } catch (e) {
      throw GeminiApiException(
        message: 'Failed to load previous analyses',
      );
    }
  }

  /// Delete an analysis from local DB
  Future<void> deleteAnalysis(int id) async {
    try {
      await _dbService.deleteAnalysis(id);
    } catch (e) {
      throw GeminiApiException(
        message: 'Failed to delete analysis',
      );
    }
  }

  @override
  void dispose() {
    _dbService.close();
    super.dispose();
  }
}

/// Provider for the MealAnalysisNotifier
final mealAnalysisProvider =
    StateNotifierProvider<MealAnalysisNotifier, AsyncValue<MealAnalysis?>>((ref) {
  return MealAnalysisNotifier(
    GeminiApiClient(),
    LocalDbService(),
  );
});

/// Provider for accessing previous analyses
final previousAnalysesProvider = FutureProvider.autoDispose((ref) {
  final notifier = ref.watch(mealAnalysisProvider.notifier);
  return notifier.loadPreviousAnalyses();
});
