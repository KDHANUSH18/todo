import '../models/user_profile.dart';
import '../models/workout_plan.dart';
import '../models/exercise.dart';
import '../database/exercise_loader.dart';
import '../database/database_helper.dart';
import 'ai_logic.dart';

class WorkoutGenerator {
  final UserProfile userProfile;
  final List<Exercise> allExercises;

  WorkoutGenerator({
    required this.userProfile,
    required this.allExercises,
  });

  Future<WorkoutPlan> generatePlan() async {
    // Determine split type based on workout days per week
    final splitType = _determineSplitType(userProfile.workoutDaysPerWeek ?? 3);
    
    // Get AI adjustments
    final aiLogic = AILogic();
    final adjustments = await aiLogic.getWorkoutAdjustments(userProfile);
    
    // Filter exercises based on user profile
    final availableExercises = ExerciseLoader.filterExercises(
      allExercises: allExercises,
      equipment: userProfile.equipment,
      fitnessLevel: userProfile.fitnessLevel,
    );

    // Generate workout days
    final days = _generateWorkoutDays(
      splitType: splitType,
      exercises: availableExercises,
      goal: userProfile.goal ?? 'Muscle Gain',
      fitnessLevel: userProfile.fitnessLevel ?? 'Beginner',
      weekNumber: adjustments['weekNumber'] ?? 1,
      volumeMultiplier: adjustments['volumeMultiplier'] ?? 1.0,
    );

    return WorkoutPlan(
      planName: _generatePlanName(splitType),
      splitType: splitType,
      days: days,
      weekNumber: adjustments['weekNumber'] ?? 1,
    );
  }

  String _determineSplitType(int daysPerWeek) {
    if (daysPerWeek <= 3) {
      return 'Full Body';
    } else if (daysPerWeek == 4) {
      return 'Upper/Lower';
    } else {
      return 'Push/Pull/Legs';
    }
  }

  String _generatePlanName(String splitType) {
    final goal = userProfile.goal ?? 'Fitness';
    return '$goal - $splitType';
  }

  List<WorkoutDay> _generateWorkoutDays({
    required String splitType,
    required List<Exercise> exercises,
    required String goal,
    required String fitnessLevel,
    required int weekNumber,
    required double volumeMultiplier,
  }) {
    switch (splitType) {
      case 'Full Body':
        return _generateFullBodyDays(exercises, goal, fitnessLevel, weekNumber, volumeMultiplier);
      case 'Upper/Lower':
        return _generateUpperLowerDays(exercises, goal, fitnessLevel, weekNumber, volumeMultiplier);
      case 'Push/Pull/Legs':
        return _generatePPLDays(exercises, goal, fitnessLevel, weekNumber, volumeMultiplier);
      default:
        return _generateFullBodyDays(exercises, goal, fitnessLevel, weekNumber, volumeMultiplier);
    }
  }

  List<WorkoutDay> _generateFullBodyDays(
    List<Exercise> exercises,
    String goal,
    String fitnessLevel,
    int weekNumber,
    double volumeMultiplier,
  ) {
    final muscleGroups = ExerciseLoader.getMuscleGroupsForGoal(goal);
    final days = <WorkoutDay>[];
    
    // Generate 2-3 full body days
    final numDays = userProfile.workoutDaysPerWeek ?? 3;
    
    for (int i = 0; i < numDays; i++) {
      final dayExercises = <ExercisePlan>[];
      
      // Select one exercise per major muscle group
      for (final muscleGroup in muscleGroups.take(6)) { // Limit to 6 exercises per day
        final muscleExercises = exercises.where((e) => 
          e.targetMuscle == muscleGroup || e.secondaryMuscles.contains(muscleGroup)
        ).toList();
        
        if (muscleExercises.isNotEmpty) {
          final exercise = muscleExercises[i % muscleExercises.length]; // Rotate exercises
          final sets = _calculateSets(exercise, fitnessLevel, weekNumber, volumeMultiplier);
          final reps = _calculateReps(exercise, goal, fitnessLevel, weekNumber);
          
          dayExercises.add(ExercisePlan(
            exerciseName: exercise.name,
            sets: sets,
            reps: reps,
            restSeconds: exercise.restSeconds,
          ));
        }
      }
      
      days.add(WorkoutDay(
        dayName: 'Day ${i + 1}',
        exercises: dayExercises,
      ));
    }
    
    return days;
  }

  List<WorkoutDay> _generateUpperLowerDays(
    List<Exercise> exercises,
    String goal,
    String fitnessLevel,
    int weekNumber,
    double volumeMultiplier,
  ) {
    final upperMuscles = ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps'];
    final lowerMuscles = ['Legs', 'Glutes', 'Calves', 'Core'];
    
    final upperExercises = <ExercisePlan>[];
    final lowerExercises = <ExercisePlan>[];
    
    // Upper body exercises
    for (final muscle in upperMuscles.take(5)) {
      final muscleExercises = exercises.where((e) => 
        e.targetMuscle == muscle || e.secondaryMuscles.contains(muscle)
      ).toList();
      
      if (muscleExercises.isNotEmpty) {
        final exercise = muscleExercises[0];
        upperExercises.add(ExercisePlan(
          exerciseName: exercise.name,
          sets: _calculateSets(exercise, fitnessLevel, weekNumber, volumeMultiplier),
          reps: _calculateReps(exercise, goal, fitnessLevel, weekNumber),
          restSeconds: exercise.restSeconds,
        ));
      }
    }
    
    // Lower body exercises
    for (final muscle in lowerMuscles.take(5)) {
      final muscleExercises = exercises.where((e) => 
        e.targetMuscle == muscle || e.secondaryMuscles.contains(muscle)
      ).toList();
      
      if (muscleExercises.isNotEmpty) {
        final exercise = muscleExercises[0];
        lowerExercises.add(ExercisePlan(
          exerciseName: exercise.name,
          sets: _calculateSets(exercise, fitnessLevel, weekNumber, volumeMultiplier),
          reps: _calculateReps(exercise, goal, fitnessLevel, weekNumber),
          restSeconds: exercise.restSeconds,
        ));
      }
    }
    
    return [
      WorkoutDay(dayName: 'Upper', exercises: upperExercises),
      WorkoutDay(dayName: 'Lower', exercises: lowerExercises),
      WorkoutDay(dayName: 'Upper', exercises: upperExercises),
      WorkoutDay(dayName: 'Lower', exercises: lowerExercises),
    ];
  }

  List<WorkoutDay> _generatePPLDays(
    List<Exercise> exercises,
    String goal,
    String fitnessLevel,
    int weekNumber,
    double volumeMultiplier,
  ) {
    final pushMuscles = ['Chest', 'Shoulders', 'Triceps'];
    final pullMuscles = ['Back', 'Biceps'];
    final legMuscles = ['Legs', 'Glutes', 'Calves'];
    
    final pushExercises = <ExercisePlan>[];
    final pullExercises = <ExercisePlan>[];
    final legExercises = <ExercisePlan>[];
    
    // Push exercises
    for (final muscle in pushMuscles) {
      final muscleExercises = exercises.where((e) => 
        e.targetMuscle == muscle || e.secondaryMuscles.contains(muscle)
      ).toList();
      
      if (muscleExercises.isNotEmpty) {
        final exercise = muscleExercises[0];
        pushExercises.add(ExercisePlan(
          exerciseName: exercise.name,
          sets: _calculateSets(exercise, fitnessLevel, weekNumber, volumeMultiplier),
          reps: _calculateReps(exercise, goal, fitnessLevel, weekNumber),
          restSeconds: exercise.restSeconds,
        ));
      }
    }
    
    // Pull exercises
    for (final muscle in pullMuscles) {
      final muscleExercises = exercises.where((e) => 
        e.targetMuscle == muscle || e.secondaryMuscles.contains(muscle)
      ).toList();
      
      if (muscleExercises.isNotEmpty) {
        final exercise = muscleExercises[0];
        pullExercises.add(ExercisePlan(
          exerciseName: exercise.name,
          sets: _calculateSets(exercise, fitnessLevel, weekNumber, volumeMultiplier),
          reps: _calculateReps(exercise, goal, fitnessLevel, weekNumber),
          restSeconds: exercise.restSeconds,
        ));
      }
    }
    
    // Leg exercises
    for (final muscle in legMuscles) {
      final muscleExercises = exercises.where((e) => 
        e.targetMuscle == muscle || e.secondaryMuscles.contains(muscle)
      ).toList();
      
      if (muscleExercises.isNotEmpty) {
        final exercise = muscleExercises[0];
        legExercises.add(ExercisePlan(
          exerciseName: exercise.name,
          sets: _calculateSets(exercise, fitnessLevel, weekNumber, volumeMultiplier),
          reps: _calculateReps(exercise, goal, fitnessLevel, weekNumber),
          restSeconds: exercise.restSeconds,
        ));
      }
    }
    
    // Generate days based on workout frequency
    final numDays = userProfile.workoutDaysPerWeek ?? 6;
    final days = <WorkoutDay>[];
    
    for (int i = 0; i < numDays; i++) {
      if (i % 3 == 0) {
        days.add(WorkoutDay(dayName: 'Push', exercises: pushExercises));
      } else if (i % 3 == 1) {
        days.add(WorkoutDay(dayName: 'Pull', exercises: pullExercises));
      } else {
        days.add(WorkoutDay(dayName: 'Legs', exercises: legExercises));
      }
    }
    
    return days;
  }

  int _calculateSets(Exercise exercise, String fitnessLevel, int weekNumber, double volumeMultiplier) {
    int baseSets = exercise.defaultSets;
    
    // Adjust based on fitness level
    if (fitnessLevel == 'Beginner') {
      baseSets = (baseSets * 0.8).round().clamp(2, 4);
    } else if (fitnessLevel == 'Advanced') {
      baseSets = (baseSets * 1.2).round().clamp(3, 6);
    }
    
    // Progressive overload: add sets in later weeks
    if (weekNumber >= 5 && weekNumber < 7) {
      baseSets += 1;
    }
    
    // Apply volume multiplier (from AI logic)
    baseSets = (baseSets * volumeMultiplier).round();
    
    // Deload week
    if (weekNumber == 7 || weekNumber % 8 == 0) {
      baseSets = (baseSets * 0.8).round().clamp(2, baseSets);
    }
    
    return baseSets.clamp(2, 6);
  }

  int _calculateReps(Exercise exercise, String goal, String fitnessLevel, int weekNumber) {
    int baseReps = exercise.defaultReps;
    
    // Adjust based on goal
    if (goal == 'Strength') {
      baseReps = (baseReps * 0.7).round().clamp(4, 8);
    } else if (goal == 'Endurance') {
      baseReps = (baseReps * 1.5).round().clamp(12, 20);
    } else if (goal == 'Fat Loss') {
      baseReps = (baseReps * 1.2).round().clamp(10, 15);
    }
    
    // Progressive overload: add reps in weeks 3-4
    if (weekNumber >= 3 && weekNumber < 5) {
      baseReps += 1;
    }
    
    // Adjust based on fitness level
    if (fitnessLevel == 'Beginner') {
      baseReps = (baseReps * 0.9).round();
    } else if (fitnessLevel == 'Advanced') {
      baseReps = (baseReps * 1.1).round();
    }
    
    return baseReps.clamp(4, 20);
  }
}

extension WorkoutPlanExtension on WorkoutPlan {
  WorkoutPlan copyWith({
    int? id,
    String? planName,
    String? splitType,
    List<WorkoutDay>? days,
    DateTime? createdAt,
    bool? isActive,
    int? weekNumber,
  }) {
    return WorkoutPlan(
      id: id ?? this.id,
      planName: planName ?? this.planName,
      splitType: splitType ?? this.splitType,
      days: days ?? this.days,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      weekNumber: weekNumber ?? this.weekNumber,
    );
  }
}

