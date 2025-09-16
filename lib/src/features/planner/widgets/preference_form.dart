import 'package:flutter/material.dart';
import '../models/meal_plan_preferences.dart';

class PreferenceForm extends StatefulWidget {
  final MealPlanPreferences initialPreferences;
  final void Function(MealPlanPreferences) onPreferencesSubmitted;

  const PreferenceForm({
    super.key,
    required this.initialPreferences,
    required this.onPreferencesSubmitted, required void Function(MealPlanPreferences newPreferences) onPreferencesChanged,
  });

  @override
  State<PreferenceForm> createState() => _PreferenceFormState();
}

class _PreferenceFormState extends State<PreferenceForm> {
  late MealPlanPreferences _preferences;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _preferences = widget.initialPreferences;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      child: ListView(
        children: [
          Text(
            'Meal Plan Preferences',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),

          // Dietary preference
          Text('Dietary Preference', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<DietaryPreference>(
            segments: DietaryPreference.values.map((pref) {
              return ButtonSegment<DietaryPreference>(
                value: pref,
                label: Text(pref.displayName),
              );
            }).toList(),
            selected: {_preferences.dietaryPreference},
            onSelectionChanged: (selected) {
              setState(() {
                _preferences = _preferences.copyWith(
                  dietaryPreference: selected.first,
                );
              });
            },
          ),
          const SizedBox(height: 24),

          // Calorie target
          Text('Daily Calorie Target', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: _preferences.calorieTarget.toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    suffix: Text('calories'),
                    hintText: '2000',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a calorie target';
                    }
                    final calories = int.tryParse(value);
                    if (calories == null || calories < 500 || calories > 10000) {
                      return 'Enter a valid calorie target (500-10000)';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    if (value != null) {
                      setState(() {
                        _preferences = _preferences.copyWith(
                          calorieTarget: int.parse(value),
                        );
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Macro ratios
          Text('Macro Nutrient Ratios', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue:
                      (_preferences.macroRatios.proteinRatio * 100).toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Protein',
                    suffixText: '%',
                  ),
                  validator: _validatePercentage,
                  onSaved: (value) {
                    if (value != null) {
                      final ratio = double.parse(value) / 100;
                      setState(() {
                        _preferences = _preferences.copyWith(
                          macroRatios: _preferences.macroRatios
                              .copyWith(proteinRatio: ratio),
                        );
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  initialValue:
                      (_preferences.macroRatios.carbsRatio * 100).toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Carbs',
                    suffixText: '%',
                  ),
                  validator: _validatePercentage,
                  onSaved: (value) {
                    if (value != null) {
                      final ratio = double.parse(value) / 100;
                      setState(() {
                        _preferences = _preferences.copyWith(
                          macroRatios:
                              _preferences.macroRatios.copyWith(carbsRatio: ratio),
                        );
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  initialValue:
                      (_preferences.macroRatios.fatRatio * 100).toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Fat',
                    suffixText: '%',
                  ),
                  validator: _validatePercentage,
                  onSaved: (value) {
                    if (value != null) {
                      final ratio = double.parse(value) / 100;
                      setState(() {
                        _preferences = _preferences.copyWith(
                          macroRatios:
                              _preferences.macroRatios.copyWith(fatRatio: ratio),
                        );
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Meal types
          Text('Include Meals', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MealType.values.map((type) {
              return FilterChip(
                label: Text(type.displayName),
                selected: _preferences.includedMeals.contains(type),
                onSelected: (selected) {
                  setState(() {
                    final meals = Set<MealType>.from(_preferences.includedMeals);
                    if (selected) {
                      meals.add(type);
                    } else {
                      meals.remove(type);
                    }
                    _preferences = _preferences.copyWith(includedMeals: meals);
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 32),

          // Submit button
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.restaurant_menu),
            label: const Text('Generate Meal Plan'),
          ),
        ],
      ),
    );
  }

  String? _validatePercentage(String? value) {
    if (value == null || value.isEmpty) {
      return 'Required';
    }
    final number = double.tryParse(value);
    if (number == null || number < 0 || number > 100) {
      return 'Enter 0-100';
    }
    return null;
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();

      // Validate at least one meal is selected
      if (_preferences.includedMeals.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select at least one meal type'),
          ),
        );
        return;
      }

      // Validate macro ratios sum to approximately 100%
      final totalRatio = _preferences.macroRatios.proteinRatio +
          _preferences.macroRatios.carbsRatio +
          _preferences.macroRatios.fatRatio;
      if ((totalRatio - 1.0).abs() > 0.01) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Macro ratios must sum to 100%'),
          ),
        );
        return;
      }

      widget.onPreferencesSubmitted(_preferences);
    }
  }
}
