import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/exercise.dart';

class ExerciseLoader {
  static List<Exercise>? _exercises;

  static Future<List<Exercise>> loadExercises() async {
    if (_exercises != null) return _exercises!;

    try {
      final String jsonString = await rootBundle.loadString('assets/exercises.json');
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      _exercises = jsonList.map((json) => Exercise.fromJson(json as Map<String, dynamic>)).toList();
      return _exercises!;
    } catch (e) {
      print('Error loading exercises: $e');
      return [];
    }
  }

  static List<Exercise> filterExercises({
    required List<Exercise> allExercises,
    List<String>? equipment,
    String? fitnessLevel,
    String? targetMuscle,
    String? goal,
  }) {
    List<Exercise> filtered = List.from(allExercises);

    // Filter by equipment
    if (equipment != null && equipment.isNotEmpty) {
      filtered = filtered.where((exercise) {
        // If user has no equipment, only show bodyweight exercises
        if (equipment.contains('None')) {
          return exercise.equipment == 'None';
        }
        // Otherwise, show exercises that match available equipment
        return equipment.contains(exercise.equipment) || exercise.equipment == 'None';
      }).toList();
    }

    // Filter by fitness level
    if (fitnessLevel != null) {
      filtered = filtered.where((exercise) {
        if (fitnessLevel == 'Beginner') {
          return exercise.difficulty == 'Beginner';
        } else if (fitnessLevel == 'Intermediate') {
          return exercise.difficulty != 'Advanced';
        }
        // Advanced can do all
        return true;
      }).toList();
    }

    // Filter by target muscle (for goal-based selection)
    if (targetMuscle != null) {
      filtered = filtered.where((exercise) {
        return exercise.targetMuscle == targetMuscle ||
            exercise.secondaryMuscles.contains(targetMuscle);
      }).toList();
    }

    return filtered;
  }

  static List<String> getMuscleGroupsForGoal(String goal) {
    switch (goal) {
      case 'Muscle Gain':
        return [
          'Chest',
          'Back',
          'Shoulders',
          'Biceps',
          'Triceps',
          'Legs',
          'Glutes',
          'Core',
        ];
      case 'Strength':
        return [
          'Chest',
          'Back',
          'Legs',
          'Shoulders',
        ];
      case 'Fat Loss':
        return [
          'Full Body',
          'Legs',
          'Core',
        ];
      case 'Endurance':
        return [
          'Full Body',
          'Legs',
          'Core',
        ];
      default:
        return ['Full Body'];
    }
  }
}

