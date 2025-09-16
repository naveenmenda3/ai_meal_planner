import 'package:flutter/material.dart';
import '../../../common/models/meal_analysis.dart';
import '../../../common/models/nutrition_summary.dart';
import '../../../common/widgets/widgets.dart';

class AnalysisResult extends StatelessWidget {
  final MealAnalysis analysis;
  final String heroTag;

  const AnalysisResult({
    super.key,
    required this.analysis,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return HeroResultCard(
      heroTag: heroTag,
      animate: true,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Meal name with slide animation
            TweenAnimationBuilder<double>(
              tween: Tween(begin: -50, end: 0),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(value, 0),
                  child: child,
                );
              },
              child: Text(
                analysis.name,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),

            const SizedBox(height: 20),

            // Nutrition summary (description removed per request)
            _StaggeredNutritionSummary(nutrition: analysis.nutrition),

            const SizedBox(height: 24),

            // Ingredients section
            Text(
              'Ingredients',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),

            // Ingredient chips with staggered animation
            _StaggeredIngredientList(ingredients: analysis.ingredients),
          ],
        ),
      ),
    );
  }
}

class _StaggeredNutritionSummary extends StatelessWidget {
  final NutritionSummary nutrition;
  const _StaggeredNutritionSummary({required this.nutrition});

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle(
      style: Theme.of(context).textTheme.bodyMedium!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nutrition Facts',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _AnimatedNutrientChip(
                index: 0,
                child: NutrientChip.protein(amount: nutrition.protein),
              ),
              _AnimatedNutrientChip(
                index: 1,
                child: NutrientChip.carbs(amount: nutrition.carbs),
              ),
              _AnimatedNutrientChip(
                index: 2,
                child: NutrientChip.fat(amount: nutrition.fat),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedNutrientChip extends StatelessWidget {
  final int index;
  final Widget child;
  const _AnimatedNutrientChip({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.6 + (0.4 * value),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _StaggeredIngredientList extends StatelessWidget {
  final List<String> ingredients;
  const _StaggeredIngredientList({required this.ingredients});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < ingredients.length; i++)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: 0.5 + (0.5 * value),
                child: Opacity(
                  opacity: value,
                  child: child,
                ),
              );
            },
            child: IngredientChip(ingredient: ingredients[i]),
          ),
      ],
    );
  }
}
