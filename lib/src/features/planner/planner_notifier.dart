import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../../common/services/gemini_api_client.dart';
import '../../common/services/local_db.dart';
import '../../common/models/meal_plan_response.dart';
import 'models/meal_plan_preferences.dart';

class PlannerState {
  final AsyncValue<MealPlanResponse> currentPlan;
  final List<MealPlanResponse> generatedPlans;
  final MealPlanPreferences? preferences;

  const PlannerState({
    this.currentPlan = const AsyncValue.data(MealPlanResponse()),
    this.generatedPlans = const [],
    this.preferences,
  });

  PlannerState copyWith({
    AsyncValue<MealPlanResponse>? currentPlan,
    List<MealPlanResponse>? generatedPlans,
    MealPlanPreferences? preferences,
  }) {
    return PlannerState(
      currentPlan: currentPlan ?? this.currentPlan,
      generatedPlans: generatedPlans ?? this.generatedPlans,
      preferences: preferences ?? this.preferences,
    );
  }
}

class PlannerNotifier extends StateNotifier<PlannerState> {
  final GeminiApiClient _apiClient;
  final LocalDbService _dbService;

  PlannerNotifier(this._apiClient, this._dbService) : super(const PlannerState());

  // Update preferences without generating a new plan
  void updatePreferences(MealPlanPreferences preferences) {
    state = state.copyWith(preferences: preferences);
  }

  Future<void> generatePlan(MealPlanPreferences preferences) async {
    state = state.copyWith(
      currentPlan: const AsyncValue.loading(),
      preferences: preferences,
    );

    try {
      final response = await _apiClient.generateMealPlan(
        preferences: preferences.toJson(),
      );

      // Save to history
      state = state.copyWith(
        currentPlan: AsyncValue.data(response),
        generatedPlans: [...state.generatedPlans, response],
      );

      // Save to local DB
      await _savePlanToDb(response, preferences);
    } catch (error, stackTrace) {
      state = state.copyWith(
        currentPlan: AsyncValue.error(error, stackTrace),
      );
    }
  }

  Future<void> _savePlanToDb(
    MealPlanResponse plan,
    MealPlanPreferences preferences,
  ) async {
    try {
      await _dbService.insertMealPlan(plan, preferences);
    } catch (e) {
      // Log error but don't fail the operation
      debugPrint('Error saving meal plan to database: $e');
    }
  }

  Future<void> acceptPlan() async {
    final currentPlan = state.currentPlan.value;
    if (currentPlan != null) {
      try {
        // TODO: Get plan ID from response or state
        await _dbService.markPlanAsAccepted(currentPlan.id ?? 0);
      } catch (e) {
        debugPrint('Error marking plan as accepted: $e');
      }
    }
  }

  Future<void> loadSavedPlans() async {
    try {
      final plans = await _dbService.getAllMealPlans();
      state = state.copyWith(generatedPlans: plans);
    } catch (e) {
      debugPrint('Error loading saved plans: $e');
      // Keep existing state on error
    }
  }
}

final plannerProvider =
    StateNotifierProvider<PlannerNotifier, PlannerState>((ref) {
  return PlannerNotifier(
    GeminiApiClient(),
    LocalDbService(),
  );
});

/// Provider for the default meal plan preferences
final defaultPreferencesProvider = Provider<MealPlanPreferences>((ref) {
  return MealPlanPreferences(
    dietaryPreference: DietaryPreference.all,
    allergies: const [],
    calorieTarget: 2000,
    macroRatios: const MacroRatios(
      proteinRatio: 0.3,
      carbsRatio: 0.5,
      fatRatio: 0.2,
    ),
    includedMeals: {
      MealType.breakfast,
      MealType.lunch,
      MealType.dinner,
    },
  );
});
