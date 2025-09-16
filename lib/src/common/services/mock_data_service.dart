import 'dart:math';
import '../models/meal_analysis_response.dart';
import '../models/meal_plan_response.dart';
import '../models/nutrition_summary.dart';

/// Service that provides mock responses for development and testing
class MockDataService {
  static final Random _random = Random();
  static const _minDelay = 500;
  static const _maxDelay = 2000;

  static final MealAnalysisResponse sampleMealAnalysis = MealAnalysisResponse(
    description: "Grilled Chicken Salad with Avocado and Mixed Greens",
    nutritionalInfo: {
      'calories': 450.0,
      'protein': 35.0,
      'carbs': 15.0,
      'fat': 28.0,
      'fiber': 8.0,
    },
    ingredients: [
      'Grilled chicken breast',
      'Mixed greens',
      'Avocado',
      'Cherry tomatoes',
      'Red onion',
      'Cucumber',
      'Olive oil',
      'Balsamic vinegar',
      'Sea salt',
      'Black pepper',
      'Fresh herbs'
    ],
    instructions: [  // Changed from preparationSteps to match the model
      'Grill the chicken until cooked through',
      'Chop vegetables and mix greens',
      'Slice avocado',
      'Combine ingredients in a bowl',
      'Dress with olive oil and vinegar',
      'Season to taste'
    ],
  );

  static final MealPlanResponse sampleMealPlan = MealPlanResponse(
    meals: [
      DailyMeals(
        day: 'Monday',
        meals: [
          Meal(
            name: 'Greek Yogurt Breakfast Bowl',
            type: 'Breakfast',
            recipe: '''
1. Layer Greek yogurt in a bowl
2. Top with mixed berries and granola
3. Drizzle with honey
4. Optional: add chia seeds for extra nutrition''',
            calories: 300,
            nutrition: NutritionSummary(
              calories: 300,
              protein: 20,
              carbs: 30,
              fat: 10,
              fiber: 5,
            ),
            ingredients: [
              'Greek yogurt',
              'Mixed berries',
              'Honey',
              'Granola',
              'Chia seeds'
            ],
          ),
          Meal(
            name: 'Quinoa Buddha Bowl',
            type: 'Lunch',
            recipe: '''
1. Cook quinoa according to package instructions
2. Roast sweet potato and chickpeas with spices
3. Sauté kale with garlic
4. Make tahini dressing
5. Assemble bowl with quinoa base
6. Top with roasted vegetables and drizzle with dressing''',
            calories: 550,
            nutrition: NutritionSummary(
              calories: 550,
              protein: 25,
              carbs: 65,
              fat: 22,
              fiber: 12,
            ),
            ingredients: [
              'Quinoa',
              'Chickpeas',
              'Sweet potato',
              'Kale',
              'Garlic',
              'Tahini',
              'Lemon juice',
              'Olive oil',
              'Cumin',
              'Paprika'
            ],
          ),
          Meal(
            name: 'Baked Salmon with Roasted Vegetables',
            type: 'Dinner',
            recipe: '''
1. Preheat oven to 400°F (200°C)
2. Season salmon with herbs and lemon
3. Cook brown rice
4. Toss broccoli with olive oil and seasonings
5. Bake salmon and roast vegetables
6. Serve with lemon wedges''',
            calories: 650,
            nutrition: NutritionSummary(
              calories: 650,
              protein: 45,
              carbs: 25,
              fat: 35,
              fiber: 8,
            ),
            ingredients: [
              'Wild salmon fillet',
              'Broccoli',
              'Brown rice',
              'Lemon',
              'Olive oil',
              'Garlic',
              'Fresh herbs',
              'Sea salt',
              'Black pepper'
            ],
          ),
        ],
      ),
      DailyMeals(
        day: 'Tuesday',
        meals: [
          Meal(
            name: 'Overnight Oats with Almonds',
            type: 'Breakfast',
            recipe: '''
1. Mix oats with milk and yogurt
2. Add chia seeds and honey
3. Refrigerate overnight
4. Top with sliced almonds and fruit''',
            calories: 400,
            nutrition: NutritionSummary(
              calories: 400,
              protein: 15,
              carbs: 55,
              fat: 14,
              fiber: 9,
            ),
            ingredients: [
              'Rolled oats',
              'Almond milk',
              'Greek yogurt',
              'Chia seeds',
              'Honey',
              'Almonds',
              'Fresh fruit'
            ],
          ),
        ],
      ),
    ],
    weeklyNutrition: NutritionSummary(
      calories: 12600,
      protein: 630,
      carbs: 840,
      fat: 469,
      fiber: 182,
    ),
    generatedAt: DateTime.now(),
  );

  /// Get a mock meal analysis response with simulated delay and possible error
  static Future<MealAnalysisResponse> getMockMealAnalysis() async {
    await _simulateNetworkDelay();
    _maybeThrowError();  // Add error simulation
    return sampleMealAnalysis;
  }

  /// Get a mock meal plan response with simulated delay and possible error
  static Future<MealPlanResponse> getMockMealPlan() async {
    await _simulateNetworkDelay();
    _maybeThrowError();  // Add error simulation
    return sampleMealPlan;
  }

  /// Simulate a network delay between min and max milliseconds
  static Future<void> _simulateNetworkDelay() async {
    final delay = _minDelay + _random.nextInt(_maxDelay - _minDelay);
    await Future.delayed(Duration(milliseconds: delay));
  }

  /// Sometimes simulate a network error for testing error handling
  static void _maybeThrowError() {
    if (_random.nextDouble() < 0.1) { // 10% chance of error
      throw Exception('Simulated network error');
    }
  }
}
