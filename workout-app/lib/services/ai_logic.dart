import '../models/user_profile.dart';
import '../database/database_helper.dart';

class AILogic {
  /// Get workout adjustments based on user's workout history
  Future<Map<String, dynamic>> getWorkoutAdjustments(UserProfile profile) async {
    final sessions = await DatabaseHelper.instance.getWorkoutSessions(limit: 30);
    final streak = await DatabaseHelper.instance.getCurrentStreak();
    
    // Calculate completion rate (last 2 weeks)
    final twoWeeksAgo = DateTime.now().subtract(const Duration(days: 14));
    final recentSessions = sessions.where((s) => s.date.isAfter(twoWeeksAgo)).toList();
    final expectedWorkouts = profile.workoutDaysPerWeek ?? 3;
    final expectedInTwoWeeks = expectedWorkouts * 2;
    final completionRate = expectedInTwoWeeks > 0 
        ? recentSessions.length / expectedInTwoWeeks 
        : 0.0;
    
    // Determine week number (simplified - could be stored in user profile)
    final weekNumber = _calculateWeekNumber(sessions);
    
    // Volume multiplier based on completion rate
    double volumeMultiplier = 1.0;
    
    if (completionRate < 0.5) {
      // User missing workouts - reduce volume
      volumeMultiplier = 0.8;
    } else if (completionRate >= 0.9 && streak >= 7) {
      // User completing all workouts consistently - increase difficulty
      volumeMultiplier = 1.15;
    } else if (completionRate >= 0.7) {
      // Good completion rate - maintain
      volumeMultiplier = 1.0;
    } else {
      // Moderate completion - slight reduction
      volumeMultiplier = 0.9;
    }
    
    // Auto deload every 8 weeks
    if (weekNumber % 8 == 0) {
      volumeMultiplier = 0.8;
    }
    
    return {
      'weekNumber': weekNumber,
      'volumeMultiplier': volumeMultiplier,
      'completionRate': completionRate,
      'streak': streak,
      'shouldDeload': weekNumber % 8 == 0,
    };
  }
  
  int _calculateWeekNumber(List sessions) {
    if (sessions.isEmpty) return 1;
    
    // Get the first workout date
    final firstWorkout = sessions.last.date;
    final weeksSinceStart = DateTime.now().difference(firstWorkout).inDays ~/ 7;
    return (weeksSinceStart + 1).clamp(1, 100);
  }
  
  /// Suggest rest days based on workout history
  Future<List<String>> suggestRestDays(UserProfile profile) async {
    final sessions = await DatabaseHelper.instance.getWorkoutSessions(limit: 14);
    final workoutDays = sessions.map((s) => s.date.weekday).toSet();
    
    // Find days that haven't been worked out recently
    final allDays = [1, 2, 3, 4, 5, 6, 7]; // Monday to Sunday
    final restDays = allDays.where((day) => !workoutDays.contains(day)).toList();
    
    if (restDays.isEmpty) {
      // If working out every day, suggest weekends
      return ['Saturday', 'Sunday'];
    }
    
    final dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return restDays.map((day) => dayNames[day - 1]).toList();
  }
  
  /// Check if user should take a rest day
  Future<bool> shouldTakeRestDay(UserProfile profile) async {
    final sessions = await DatabaseHelper.instance.getWorkoutSessions(limit: 7);
    final recentWorkouts = sessions.where((s) => 
      s.date.isAfter(DateTime.now().subtract(const Duration(days: 1)))
    ).length;
    
    // If worked out 3+ days in a row, suggest rest
    if (recentWorkouts >= 3) {
      return true;
    }
    
    // If worked out yesterday, check if rest is needed based on plan
    if (sessions.isNotEmpty && 
        sessions.first.date.day == DateTime.now().subtract(const Duration(days: 1)).day) {
      // For full body, rest after 1 day
      // For splits, can work out consecutive days
      return profile.workoutDaysPerWeek != null && profile.workoutDaysPerWeek! <= 3;
    }
    
    return false;
  }
}

