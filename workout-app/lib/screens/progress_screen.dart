import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../services/progress_tracker.dart';
import '../widgets/progress_chart.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final _tracker = ProgressTracker();
  Map<String, dynamic>? _stats;
  List<Map<String, dynamic>>? _weightProgress;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final stats = await _tracker.getWorkoutStats();
    final weightProgress = await _tracker.getWeightProgress(limit: 30);
    
    setState(() {
      _stats = stats;
      _weightProgress = weightProgress;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddWeightDialog(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadProgress,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Stats Cards
              if (_stats != null) ...[
                _buildStatsGrid(_stats!),
                const SizedBox(height: 24),
              ],
              
              // Weight Progress Chart
              if (_weightProgress != null && _weightProgress!.isNotEmpty) ...[
                Text(
                  'Weight Progress',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 200,
                  child: WeightProgressChart(data: _weightProgress!),
                ),
                const SizedBox(height: 24),
              ],
              
              // Workout History
              Text(
                'Recent Workouts',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              FutureBuilder<List>(
                future: DatabaseHelper.instance.getWorkoutSessions(limit: 10),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  
                  final sessions = snapshot.data!;
                  if (sessions.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'No workouts yet',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                      ),
                    );
                  }
                  
                  return Column(
                    children: sessions.map((session) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Icon(
                            session.completed ? Icons.check_circle : Icons.cancel,
                            color: session.completed ? Colors.green : Colors.grey,
                          ),
                          title: Text(
                            '${session.date.day}/${session.date.month}/${session.date.year}',
                          ),
                          subtitle: Text(
                            '${session.durationSeconds ~/ 60} minutes • ${session.exercises.length} exercises',
                          ),
                          trailing: session.completed
                              ? const Icon(Icons.check, color: Colors.green)
                              : null,
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsGrid(Map<String, dynamic> stats) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _StatCard(
          icon: Icons.fitness_center,
          label: 'Total Workouts',
          value: '${stats['totalWorkouts']}',
          color: Colors.blue,
        ),
        _StatCard(
          icon: Icons.local_fire_department,
          label: 'Current Streak',
          value: '${stats['currentStreak']}',
          color: Colors.orange,
        ),
        _StatCard(
          icon: Icons.timer,
          label: 'Total Time',
          value: '${stats['totalMinutes']} min',
          color: Colors.green,
        ),
        _StatCard(
          icon: Icons.trending_up,
          label: 'Completion Rate',
          value: '${(stats['completionRate'] * 100).toStringAsFixed(0)}%',
          color: Colors.purple,
        ),
      ],
    );
  }

  Future<void> _showAddWeightDialog() async {
    final weightController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Weight'),
        content: TextField(
          controller: weightController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Weight (kg)',
            hintText: 'e.g., 70.5',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final weight = double.tryParse(weightController.text);
              if (weight != null && weight > 0) {
                await DatabaseHelper.instance.insertProgress(
                  date: DateTime.now(),
                  weight: weight,
                );
                if (context.mounted) {
                  Navigator.pop(context);
                  _loadProgress();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Weight added')),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

