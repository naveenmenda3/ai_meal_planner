import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'planner_notifier.dart';
import 'models/meal_plan_preferences.dart';
import 'widgets/preference_form.dart';
import 'widgets/meal_plan_view.dart';

class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  late MealPlanPreferences _preferences;

  @override
  void initState() {
    super.initState();
    // Load default preferences
    _preferences = ref.read(defaultPreferencesProvider);
  }

  void _updatePreferences(MealPlanPreferences newPreferences) {
    setState(() {
      _preferences = newPreferences;
    });
  }

  @override
  Widget build(BuildContext context) {
    final plannerState = ref.watch(plannerProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Preferences form
          SliverToBoxAdapter(
            child: Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Meal Plan Preferences',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    PreferenceForm(
                      initialPreferences: _preferences,
                      onPreferencesChanged: _updatePreferences,
                      onPreferencesSubmitted: (preferences) {
                        ref.read(plannerProvider.notifier).generatePlan(preferences);
                      },
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: plannerState.currentPlan.isLoading
                          ? null
                          : () => ref
                              .read(plannerProvider.notifier)
                              .generatePlan(_preferences),
                      icon: const Icon(Icons.restaurant_menu),
                      label: const Text('Generate Meal Plan'),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Generated plan or loading state
          SliverFillRemaining(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: plannerState.currentPlan.when(
                data: (plan) => plan != null
                    ? MealPlanView(
                        plan: plan,
                        onAccept: () =>
                            ref.read(plannerProvider.notifier).acceptPlan(),
                        onRegenerate: () => ref
                            .read(plannerProvider.notifier)
                            .generatePlan(_preferences),
                      )
                    : const Center(
                        child: Text(
                          'Configure your preferences and generate a meal plan',
                        ),
                      ),
                loading: () => const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Generating your personalized meal plan...'),
                    ],
                  ),
                ),
                error: (error, _) => Center(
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
                        'Error: ${error.toString()}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () => ref
                            .read(plannerProvider.notifier)
                            .generatePlan(_preferences),
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
