import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/workout_provider.dart';
import '../models/workout_plan.dart';
import '../models/exercise.dart';
import '../models/workout_session.dart';
import '../database/database_helper.dart';
import 'exercise_detail_screen.dart';
import '../widgets/rest_timer.dart';

class WorkoutSessionScreen extends StatefulWidget {
  const WorkoutSessionScreen({super.key});

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  WorkoutSession? _currentSession;
  DateTime? _sessionStartTime;
  int _currentDayIndex = 0;
  int _currentExerciseIndex = 0;
  bool _isResting = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutProvider>(
      builder: (context, provider, child) {
        if (provider.activePlan == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.fitness_center, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'No Active Workout Plan',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Generate a plan from the home screen',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        final plan = provider.activePlan!;
        final today = DateTime.now();
        final dayOfWeek = today.weekday;
        
        // Determine which day to show (simplified - cycles through days)
        final dayIndex = _currentDayIndex % plan.days.length;
        final currentDay = plan.days[dayIndex];

        if (_currentSession == null) {
          return _buildWorkoutStartScreen(plan, currentDay, provider);
        }

        return _buildActiveWorkoutScreen(currentDay, provider);
      },
    );
  }

  Widget _buildWorkoutStartScreen(WorkoutPlan plan, WorkoutDay day, WorkoutProvider provider) {
    return Scaffold(
      appBar: AppBar(
        title: Text(day.dayName),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Today\'s Workout: ${day.dayName}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${day.exercises.length} exercises',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            
            // Exercise List
            ...day.exercises.asMap().entries.map((entry) {
              final index = entry.key;
              final exercisePlan = entry.value;
              final exercise = provider.getExerciseByName(exercisePlan.exerciseName);
              
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text('${index + 1}'),
                  ),
                  title: Text(exercisePlan.exerciseName),
                  subtitle: Text(
                    '${exercisePlan.sets} sets × ${exercisePlan.reps} reps',
                  ),
                  trailing: exercise != null
                      ? IconButton(
                          icon: const Icon(Icons.info_outline),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ExerciseDetailScreen(exercise: exercise),
                              ),
                            );
                          },
                        )
                      : null,
                ),
              );
            }),
            
            const SizedBox(height: 24),
            
            ElevatedButton(
              onPressed: () {
                _startWorkout(plan);
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Start Workout'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveWorkoutScreen(WorkoutDay day, WorkoutProvider provider) {
    if (_currentExerciseIndex >= day.exercises.length) {
      return _buildWorkoutCompleteScreen(provider);
    }

    final exercisePlan = day.exercises[_currentExerciseIndex];
    final exercise = provider.getExerciseByName(exercisePlan.exerciseName);
    final exerciseSession = _currentSession!.exercises.firstWhere(
      (e) => e.exerciseName == exercisePlan.exerciseName,
      orElse: () => ExerciseSession(
        exerciseName: exercisePlan.exerciseName,
        sets: List.generate(
          exercisePlan.sets,
          (i) => SetResult(setNumber: i + 1, reps: exercisePlan.reps, completed: false),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('${day.dayName} - Exercise ${_currentExerciseIndex + 1}/${day.exercises.length}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              _showEndWorkoutDialog(provider);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Exercise Info
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    exercisePlan.exerciseName,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  if (exercise != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Target: ${exercise.targetMuscle}',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ExerciseDetailScreen(exercise: exercise),
                          ),
                        );
                      },
                      icon: const Icon(Icons.info_outline),
                      label: const Text('View Instructions'),
                    ),
                  ],
                  
                  const SizedBox(height: 24),
                  
                  // Sets
                  Text(
                    'Sets',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  ...exerciseSession.sets.asMap().entries.map((entry) {
                    final setIndex = entry.key;
                    final set = entry.value;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      color: set.completed 
                          ? Colors.green.withOpacity(0.2)
                          : Theme.of(context).cardColor,
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text('${set.setNumber}'),
                          backgroundColor: set.completed 
                              ? Colors.green
                              : Theme.of(context).colorScheme.primary,
                        ),
                        title: Text('${set.reps} reps'),
                        trailing: Checkbox(
                          value: set.completed,
                          onChanged: (value) {
                            setState(() {
                              final updatedSets = List<SetResult>.from(exerciseSession.sets);
                              updatedSets[setIndex] = SetResult(
                                setNumber: set.setNumber,
                                reps: set.reps,
                                weight: set.weight,
                                completed: value ?? false,
                              );
                              
                              final updatedExercises = List<ExerciseSession>.from(_currentSession!.exercises);
                              final exerciseIndex = updatedExercises.indexWhere(
                                (e) => e.exerciseName == exercisePlan.exerciseName,
                              );
                              
                              if (exerciseIndex >= 0) {
                                updatedExercises[exerciseIndex] = ExerciseSession(
                                  exerciseName: exercisePlan.exerciseName,
                                  sets: updatedSets,
                                );
                              }
                              
                              _currentSession = WorkoutSession(
                                id: _currentSession!.id,
                                planId: _currentSession!.planId,
                                date: _currentSession!.date,
                                exercises: updatedExercises,
                                durationSeconds: _currentSession!.durationSeconds,
                                completed: _currentSession!.completed,
                              );
                            });
                          },
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          
          // Bottom Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                if (_isResting)
                  RestTimerWidget(
                    restSeconds: exercisePlan.restSeconds,
                    onRestComplete: () {
                      setState(() {
                        _isResting = false;
                      });
                    },
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _isResting = true;
                            });
                          },
                          icon: const Icon(Icons.timer),
                          label: const Text('Rest Timer'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            _nextExercise(day);
                          },
                          child: const Text('Next Exercise'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      _skipExercise(day);
                    },
                    child: const Text('Skip Exercise'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutCompleteScreen(WorkoutProvider provider) {
    final duration = _sessionStartTime != null
        ? DateTime.now().difference(_sessionStartTime!)
        : const Duration(seconds: 0);

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 80, color: Colors.green),
              const SizedBox(height: 24),
              Text(
                'Workout Complete!',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 16),
              Text(
                'Duration: ${duration.inMinutes} minutes',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  _finishWorkout(provider);
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  child: Text('Finish'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startWorkout(WorkoutPlan plan) {
    setState(() {
      _sessionStartTime = DateTime.now();
      _currentDayIndex = 0;
      _currentExerciseIndex = 0;
      
      final day = plan.days[_currentDayIndex % plan.days.length];
      _currentSession = WorkoutSession(
        planId: plan.id!,
        exercises: day.exercises.map((exercisePlan) {
          return ExerciseSession(
            exerciseName: exercisePlan.exerciseName,
            sets: List.generate(
              exercisePlan.sets,
              (i) => SetResult(setNumber: i + 1, reps: exercisePlan.reps, completed: false),
            ),
          );
        }).toList(),
      );
    });
  }

  void _nextExercise(WorkoutDay day) {
    setState(() {
      _currentExerciseIndex++;
      _isResting = false;
    });
  }

  void _skipExercise(WorkoutDay day) {
    setState(() {
      final exercisePlan = day.exercises[_currentExerciseIndex];
      final updatedExercises = List<ExerciseSession>.from(_currentSession!.exercises);
      final exerciseIndex = updatedExercises.indexWhere(
        (e) => e.exerciseName == exercisePlan.exerciseName,
      );
      
      if (exerciseIndex >= 0) {
        updatedExercises[exerciseIndex] = ExerciseSession(
          exerciseName: exercisePlan.exerciseName,
          sets: updatedExercises[exerciseIndex].sets,
          skipped: true,
        );
      }
      
      _currentSession = WorkoutSession(
        id: _currentSession!.id,
        planId: _currentSession!.planId,
        date: _currentSession!.date,
        exercises: updatedExercises,
        durationSeconds: _currentSession!.durationSeconds,
        completed: _currentSession!.completed,
      );
      
      _currentExerciseIndex++;
    });
  }

  void _finishWorkout(WorkoutProvider provider) async {
    if (_currentSession == null || _sessionStartTime == null) return;

    final duration = DateTime.now().difference(_sessionStartTime!);
    final completedSession = WorkoutSession(
      id: _currentSession!.id,
      planId: _currentSession!.planId,
      date: _currentSession!.date,
      exercises: _currentSession!.exercises,
      durationSeconds: duration.inSeconds,
      completed: true,
    );

    await DatabaseHelper.instance.insertWorkoutSession(completedSession);
    await DatabaseHelper.instance.markWorkoutCompleted(DateTime.now());

    // Save exercise history
    for (final exerciseSession in completedSession.exercises) {
      if (!exerciseSession.skipped && exerciseSession.sets.any((s) => s.completed)) {
        final sets = exerciseSession.sets.where((s) => s.completed).map((s) => s.setNumber).toList();
        final reps = exerciseSession.sets.where((s) => s.completed).map((s) => s.reps).toList();
        final weight = exerciseSession.sets.firstWhere((s) => s.completed, orElse: () => exerciseSession.sets.first).weight;
        
        await DatabaseHelper.instance.insertExerciseHistory(
          exerciseName: exerciseSession.exerciseName,
          date: completedSession.date,
          sets: sets,
          reps: reps,
          weight: weight,
        );
      }
    }

    setState(() {
      _currentSession = null;
      _sessionStartTime = null;
      _currentExerciseIndex = 0;
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Workout saved!'),
        ),
      );
    }
  }

  void _showEndWorkoutDialog(WorkoutProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Workout?'),
        content: const Text('Are you sure you want to end this workout? Progress will be saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _finishWorkout(provider);
            },
            child: const Text('End Workout'),
          ),
        ],
      ),
    );
  }
}

