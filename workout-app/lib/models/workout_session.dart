class WorkoutSession {
  final int? id;
  final int planId;
  final DateTime date;
  final List<ExerciseSession> exercises;
  final int durationSeconds;
  final bool completed;

  WorkoutSession({
    this.id,
    required this.planId,
    DateTime? date,
    required this.exercises,
    this.durationSeconds = 0,
    this.completed = false,
  }) : date = date ?? DateTime.now();

  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    return WorkoutSession(
      id: json['id'] as int?,
      planId: json['planId'] as int,
      date: json['date'] != null
          ? DateTime.parse(json['date'] as String)
          : DateTime.now(),
      exercises: (json['exercises'] as List<dynamic>?)
              ?.map((e) => ExerciseSession.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      durationSeconds: json['durationSeconds'] as int? ?? 0,
      completed: (json['completed'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'planId': planId,
      'date': date.toIso8601String(),
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'durationSeconds': durationSeconds,
      'completed': completed ? 1 : 0,
    };
  }
}

class ExerciseSession {
  final String exerciseName;
  final List<SetResult> sets;
  final bool skipped;

  ExerciseSession({
    required this.exerciseName,
    required this.sets,
    this.skipped = false,
  });

  factory ExerciseSession.fromJson(Map<String, dynamic> json) {
    return ExerciseSession(
      exerciseName: json['exerciseName'] as String,
      sets: (json['sets'] as List<dynamic>?)
              ?.map((s) => SetResult.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
      skipped: (json['skipped'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exerciseName': exerciseName,
      'sets': sets.map((s) => s.toJson()).toList(),
      'skipped': skipped,
    };
  }
}

class SetResult {
  final int setNumber;
  final int reps;
  final double? weight;
  final bool completed;

  SetResult({
    required this.setNumber,
    required this.reps,
    this.weight,
    this.completed = false,
  });

  factory SetResult.fromJson(Map<String, dynamic> json) {
    return SetResult(
      setNumber: json['setNumber'] as int,
      reps: json['reps'] as int,
      weight: json['weight']?.toDouble(),
      completed: (json['completed'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'setNumber': setNumber,
      'reps': reps,
      'weight': weight,
      'completed': completed,
    };
  }
}

