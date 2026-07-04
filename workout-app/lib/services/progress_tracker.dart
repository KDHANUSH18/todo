import 'dart:convert';
import '../database/database_helper.dart';
import '../models/workout_session.dart';

class ProgressTracker {
  /// Get weight progress over time
  Future<List<Map<String, dynamic>>> getWeightProgress({int? limit}) async {
    final progress = await DatabaseHelper.instance.getProgressHistory(limit: limit);
    return progress.map((p) => {
      'date': DateTime.parse(p['date'] as String),
      'weight': p['weight'] as double?,
    }).toList();
  }
  
  /// Get strength progress for a specific exercise
  Future<List<Map<String, dynamic>>> getStrengthProgress(String exerciseName) async {
    final history = await DatabaseHelper.instance.getExerciseHistory(exerciseName);
    return history.map((h) => {
      'date': DateTime.parse(h['date'] as String),
      'sets': h['sets'] as String,
      'reps': h['reps'] as String,
      'weight': h['weight'] as double?,
    }).toList();
  }
  
  /// Get workout completion statistics
  Future<Map<String, dynamic>> getWorkoutStats() async {
    final sessions = await DatabaseHelper.instance.getWorkoutSessions();
    final completedSessions = sessions.where((s) => s.completed).toList();
    final streak = await DatabaseHelper.instance.getCurrentStreak();
    
    // Calculate total workout time
    final totalMinutes = completedSessions.fold<int>(
      0,
      (sum, session) => sum + (session.durationSeconds ~/ 60),
    );
    
    // Calculate average workout duration
    final avgDuration = completedSessions.isNotEmpty
        ? totalMinutes / completedSessions.length
        : 0;
    
    // Calculate completion rate (last 30 days)
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    final recentSessions = sessions.where((s) => s.date.isAfter(thirtyDaysAgo)).toList();
    final recentCompleted = recentSessions.where((s) => s.completed).length;
    final completionRate = recentSessions.isNotEmpty
        ? recentCompleted / recentSessions.length
        : 0.0;
    
    return {
      'totalWorkouts': completedSessions.length,
      'currentStreak': streak,
      'totalMinutes': totalMinutes,
      'avgDurationMinutes': avgDuration.round(),
      'completionRate': completionRate,
      'recentWorkouts': recentSessions.length,
    };
  }
  
  /// Get best performance for an exercise
  Future<Map<String, dynamic>?> getBestPerformance(String exerciseName) async {
    final history = await DatabaseHelper.instance.getExerciseHistory(exerciseName);
    if (history.isEmpty) return null;
    
    double? maxWeight;
    int maxReps = 0;
    DateTime? bestDate;
    
    for (final entry in history) {
      final weight = entry['weight'] as double?;
      final repsJson = entry['reps'] as String;
      final repsList = List<int>.from(jsonDecode(repsJson));
      final maxRepsForEntry = repsList.isNotEmpty ? repsList.reduce((a, b) => a > b ? a : b) : 0;
      
      if (weight != null && (maxWeight == null || weight > maxWeight)) {
        maxWeight = weight;
        bestDate = DateTime.parse(entry['date'] as String);
      }
      
      if (maxRepsForEntry > maxReps) {
        maxReps = maxRepsForEntry;
        if (bestDate == null) {
          bestDate = DateTime.parse(entry['date'] as String);
        }
      }
    }
    
    return {
      'exerciseName': exerciseName,
      'maxWeight': maxWeight,
      'maxReps': maxReps,
      'bestDate': bestDate,
    };
  }
}

