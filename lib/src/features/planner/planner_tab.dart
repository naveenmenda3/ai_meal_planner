import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models/meal_plan_preferences.dart';
import 'planner_notifier.dart';
import 'widgets/meal_plan_view.dart';
import 'widgets/preference_form.dart';

class PlannerTab extends ConsumerWidget {
  const PlannerTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plannerState = ref.watch(plannerProvider);
    final defaultPrefs = ref.watch(defaultPreferencesProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: plannerState.currentPlan.when(
        data: (plan) => plannerState.preferences != null
            ? MealPlanView(
                plan: plan,
                onAccept: () {
                  ref.read(plannerProvider.notifier).acceptPlan();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Meal plan saved!')),
                  );
                },
                onRegenerate: () {
                  if (plannerState.preferences != null) {
                    ref
                        .read(plannerProvider.notifier)
                        .generatePlan(plannerState.preferences!);
                  }
                },
              )
            : PreferenceForm(
                initialPreferences: defaultPrefs,
                onPreferencesSubmitted: (preferences) {
                  ref.read(plannerProvider.notifier).generatePlan(preferences);
                },
                onPreferencesChanged: (preferences) {
                  ref.read(plannerProvider.notifier).updatePreferences(preferences);
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                error.toString(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  if (plannerState.preferences != null) {
                    ref
                        .read(plannerProvider.notifier)
                        .generatePlan(plannerState.preferences!);
                  }
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
