class WorkoutPlan {
  final int? id;
  final String planName;
  final String splitType; // 'Full Body', 'Upper/Lower', 'Push/Pull/Legs'
  final List<WorkoutDay> days;
  final DateTime createdAt;
  final bool isActive;
  final int weekNumber; // For progressive overload

  WorkoutPlan({
    this.id,
    required this.planName,
    required this.splitType,
    required this.days,
    DateTime? createdAt,
    this.isActive = true,
    this.weekNumber = 1,
  }) : createdAt = createdAt ?? DateTime.now();

  factory WorkoutPlan.fromJson(Map<String, dynamic> json) {
    return WorkoutPlan(
      id: json['id'] as int?,
      planName: json['planName'] as String,
      splitType: json['splitType'] as String,
      days: (json['days'] as List<dynamic>?)
              ?.map((d) => WorkoutDay.fromJson(d as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      isActive: (json['isActive'] as int? ?? 1) == 1,
      weekNumber: json['weekNumber'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'planName': planName,
      'splitType': splitType,
      'days': days.map((d) => d.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive ? 1 : 0,
      'weekNumber': weekNumber,
    };
  }
}

class WorkoutDay {
  final String dayName; // 'Day 1', 'Push', 'Upper', etc.
  final List<ExercisePlan> exercises;

  WorkoutDay({
    required this.dayName,
    required this.exercises,
  });

  factory WorkoutDay.fromJson(Map<String, dynamic> json) {
    return WorkoutDay(
      dayName: json['dayName'] as String,
      exercises: (json['exercises'] as List<dynamic>?)
              ?.map((e) => ExercisePlan.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dayName': dayName,
      'exercises': exercises.map((e) => e.toJson()).toList(),
    };
  }
}

class ExercisePlan {
  final String exerciseName;
  final int sets;
  final int reps;
  final double? weight; // Optional weight in kg
  final int restSeconds;
  final bool isCompleted;

  ExercisePlan({
    required this.exerciseName,
    required this.sets,
    required this.reps,
    this.weight,
    required this.restSeconds,
    this.isCompleted = false,
  });

  factory ExercisePlan.fromJson(Map<String, dynamic> json) {
    return ExercisePlan(
      exerciseName: json['exerciseName'] as String,
      sets: json['sets'] as int,
      reps: json['reps'] as int,
      weight: json['weight']?.toDouble(),
      restSeconds: json['restSeconds'] as int,
      isCompleted: (json['isCompleted'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exerciseName': exerciseName,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'restSeconds': restSeconds,
      'isCompleted': isCompleted,
    };
  }

  ExercisePlan copyWith({
    String? exerciseName,
    int? sets,
    int? reps,
    double? weight,
    int? restSeconds,
    bool? isCompleted,
  }) {
    return ExercisePlan(
      exerciseName: exerciseName ?? this.exerciseName,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      restSeconds: restSeconds ?? this.restSeconds,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

