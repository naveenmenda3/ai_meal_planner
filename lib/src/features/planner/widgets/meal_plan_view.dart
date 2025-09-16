import 'package:flutter/material.dart';
import '../../../common/models/meal_plan_response.dart';
import '../../../common/models/nutrition_summary.dart';
import '../../../common/widgets/nutrition_card.dart';

class MealPlanView extends StatelessWidget {
  final MealPlanResponse plan;
  final VoidCallback onAccept;
  final VoidCallback onRegenerate;

  const MealPlanView({
    super.key,
    required this.plan,
    required this.onAccept,
    required this.onRegenerate,
  });

  @override
  Widget build(BuildContext context) {
    final weeklySummary = plan.weeklyNutrition ?? _aggregateWeekly(plan.meals);
    final meals = plan.meals ?? const <DailyMeals>[];
    final hasMeals = meals.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Weekly nutrition summary
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weekly Summary',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                if (weeklySummary != null)
                  NutritionCard(nutrition: weeklySummary)
                else
                  const Text('No nutrition data available yet.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Daily meals
        Expanded(
          child: hasMeals
              ? ListView.builder(
                  itemCount: meals.length,
                  itemBuilder: (context, index) {
                    final dailyMeals = meals[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ExpansionTile(
                        title: Text(dailyMeals.day),
                        children: dailyMeals.meals.map((meal) {
                          return ListTile(
                            title: Text(meal.name),
                            subtitle: Text('${meal.type} - ${meal.calories.toStringAsFixed(0)} calories'),
                            trailing: IconButton(
                              icon: const Icon(Icons.info_outline),
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  builder: (context) => _MealDetailSheet(meal: meal),
                                );
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                )
              : const Center(child: Text('No meals parsed from response.')),
        ),

        // Action buttons
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onRegenerate,
                icon: const Icon(Icons.refresh),
                label: const Text('Regenerate'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: FilledButton.icon(
                onPressed: onAccept,
                icon: const Icon(Icons.check),
                label: const Text('Accept Plan'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  NutritionSummary? _aggregateWeekly(List<DailyMeals>? days) {
    if (days == null || days.isEmpty) return null;
    double c = 0, p = 0, carb = 0, f = 0, fib = 0;
    for (final d in days) {
      for (final m in d.meals) {
        c += m.nutrition.calories;
        p += m.nutrition.protein;
        carb += m.nutrition.carbs;
        f += m.nutrition.fat;
        fib += m.nutrition.fiber;
      }
    }
    if (c == 0 && p == 0 && carb == 0 && f == 0 && fib == 0) return null;
    return NutritionSummary(calories: c, protein: p, carbs: carb, fat: f, fiber: fib);
  }
}

class _MealDetailSheet extends StatelessWidget {
  final Meal meal;

  const _MealDetailSheet({required this.meal});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              meal.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              meal.type,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 16),
            // Nutrition info
            NutritionCard(
              nutrition: meal.nutrition,
              animate: false,
            ),
            const SizedBox(height: 16),
            // Ingredients
            Text(
              'Ingredients',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: meal.ingredients.map((ingredient) {
                return Chip(
                  label: Text(ingredient),
                  backgroundColor:
                      Theme.of(context).colorScheme.secondaryContainer,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            // Recipe
            Text(
              'Recipe',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(meal.recipe),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
