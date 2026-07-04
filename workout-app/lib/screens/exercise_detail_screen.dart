import 'package:flutter/material.dart';
import '../models/exercise.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final Exercise exercise;

  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(exercise.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Exercise Info Card
            Card(
              color: Theme.of(context).cardColor,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Target Muscle',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              Text(
                                exercise.targetMuscle,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Difficulty',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Chip(
                              label: Text(exercise.difficulty),
                              backgroundColor: _getDifficultyColor(exercise.difficulty),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (exercise.secondaryMuscles.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Secondary Muscles',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Wrap(
                        spacing: 8,
                        children: exercise.secondaryMuscles.map((muscle) {
                          return Chip(
                            label: Text(muscle),
                            backgroundColor: Colors.grey.withOpacity(0.2),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _InfoItem(
                            icon: Icons.fitness_center,
                            label: 'Equipment',
                            value: exercise.equipment,
                          ),
                        ),
                        Expanded(
                          child: _InfoItem(
                            icon: Icons.timer,
                            label: 'Rest',
                            value: '${exercise.restSeconds}s',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Instructions
            Text(
              'Instructions',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            ...exercise.instructions.asMap().entries.map((entry) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                color: Theme.of(context).cardColor,
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text('${entry.key + 1}'),
                  ),
                  title: Text(entry.value),
                ),
              );
            }),
            
            if (exercise.safetyTips.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Safety Tips',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              ...exercise.safetyTips.map((tip) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: Colors.orange.withOpacity(0.1),
                  child: ListTile(
                    leading: const Icon(Icons.warning_amber, color: Colors.orange),
                    title: Text(tip),
                  ),
                );
              }),
            ],
            
            if (exercise.youtubeLink != null && exercise.youtubeLink!.isNotEmpty) ...[
              const SizedBox(height: 24),
              Card(
                color: Theme.of(context).cardColor,
                child: ListTile(
                  leading: const Icon(Icons.play_circle_outline, color: Colors.red),
                  title: const Text('Watch on YouTube'),
                  subtitle: Text(exercise.youtubeLink!),
                  onTap: () {
                    // In a real app, you'd use url_launcher package
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('YouTube link: ${exercise.youtubeLink}'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Beginner':
        return Colors.green.withOpacity(0.3);
      case 'Intermediate':
        return Colors.orange.withOpacity(0.3);
      case 'Advanced':
        return Colors.red.withOpacity(0.3);
      default:
        return Colors.grey.withOpacity(0.3);
    }
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    );
  }
}

