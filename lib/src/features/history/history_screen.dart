import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../common/models/meal_analysis.dart';
import 'weekly_summary.dart';
import '../analysis/meal_analysis_notifier.dart';
import 'widgets/weekly_chart.dart';
import 'widgets/analysis_detail_sheet.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _refreshKey = GlobalKey<RefreshIndicatorState>();
  List<MealAnalysis> _items = [];

  Future<void> _refreshAnalyses() async {
    ref.invalidate(previousAnalysesProvider);
    final analyses = await ref.read(previousAnalysesProvider.future);
    setState(() {
      _items = analyses;
    });
  }

  Future<void> _deleteAnalysisById(int id, int removeIndex) async {
    // Optimistic UI removal already performed
    try {
      await ref.read(mealAnalysisProvider.notifier).deleteAnalysis(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Analysis deleted'), duration: Duration(seconds: 2)),
      );
    } catch (e) {
      // On failure we cannot restore easily original position after multiple deletes; re-fetch list
      await _refreshAnalyses();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting analysis: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _refreshAnalyses();
  }

  @override
  Widget build(BuildContext context) {
    final weeklySummary = ref.watch(weeklySummaryProvider);
    final analyses = ref.watch(previousAnalysesProvider);

    // Update local state when provider data changes
    if (analyses.hasValue && _items != analyses.value) {
      _items = analyses.value!;
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          key: _refreshKey,
          onRefresh: _refreshAnalyses,
          child: CustomScrollView(
            slivers: [
              // Weekly summary header
              SliverToBoxAdapter(
                child: Card(
                  color: Colors.white,
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: weeklySummary.when(
                      data: (summary) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Weekly Summary',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Average: ${summary.avgCaloriesPerDay.toStringAsFixed(0)} cal/day',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 200,
                            child: WeeklyChart(summary: summary),
                          ),
                        ],
                      ),
                      loading: () => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      error: (error, _) => Center(
                        child: Text('Error loading summary: $error'),
                      ),
                    ),
                  ),
                ),
              ),
        
              // List of meal analyses
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final analysis = _items[index];
                    return Dismissible(
                      key: ValueKey(analysis.id ?? analysis.analyzedAt.millisecondsSinceEpoch),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(
                          Icons.delete,
                          color: Colors.white,
                        ),
                      ),
                      confirmDismiss: (_) async {
                        return await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete Analysis?'),
                                content: const Text('This action cannot be undone.'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
                                  TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('DELETE')),
                                ],
                              ),
                            ) ?? false;
                      },
                      onDismissed: (_) {
                        final id = analysis.id; // capture before removal
                        setState(() {
                          _items.removeAt(index);
                        });
                        if (id != null) {
                          _deleteAnalysisById(id, index);
                        }
                      },
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.restaurant),
                        ),
                        title: Text(analysis.name),
                        subtitle: Text('${analysis.nutrition.calories.toStringAsFixed(0)} calories'),
                        trailing: Text(_formatDate(analysis.analyzedAt)),
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) => AnalysisDetailSheet(analysis: analysis),
                          );
                        },
                      ),
                    );
                  },
                  childCount: _items.length,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateToCheck = DateTime(date.year, date.month, date.day);

    if (dateToCheck == today) {
      return 'Today ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (dateToCheck == yesterday) {
      return 'Yesterday ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    }
    return '${date.day}/${date.month} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
