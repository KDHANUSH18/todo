import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import '../models/workout_plan.dart';
import '../models/workout_session.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('workout_trainer.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Workout Plans table
    await db.execute('''
      CREATE TABLE workout_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        planName TEXT NOT NULL,
        splitType TEXT NOT NULL,
        exercises TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        weekNumber INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Workout Sessions table
    await db.execute('''
      CREATE TABLE workout_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        planId INTEGER NOT NULL,
        date TEXT NOT NULL,
        exercises TEXT NOT NULL,
        durationSeconds INTEGER NOT NULL DEFAULT 0,
        completed INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (planId) REFERENCES workout_plans (id)
      )
    ''');

    // Progress table (weight tracking, measurements)
    await db.execute('''
      CREATE TABLE progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        weight REAL,
        bodyMeasurements TEXT,
        notes TEXT
      )
    ''');

    // Exercise History table (for strength tracking)
    await db.execute('''
      CREATE TABLE exercise_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exerciseName TEXT NOT NULL,
        date TEXT NOT NULL,
        sets TEXT NOT NULL,
        reps TEXT NOT NULL,
        weight REAL
      )
    ''');

    // Workout Streaks table
    await db.execute('''
      CREATE TABLE workout_streaks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL UNIQUE,
        completed INTEGER NOT NULL DEFAULT 1
      )
    ''');
  }

  // Workout Plans CRUD
  Future<int> insertWorkoutPlan(WorkoutPlan plan) async {
    final db = await database;
    return await db.insert(
      'workout_plans',
      {
        'planName': plan.planName,
        'splitType': plan.splitType,
        'exercises': jsonEncode(plan.toJson()['days']),
        'createdAt': plan.createdAt.toIso8601String(),
        'isActive': plan.isActive ? 1 : 0,
        'weekNumber': plan.weekNumber,
      },
    );
  }

  Future<List<WorkoutPlan>> getAllWorkoutPlans() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('workout_plans', orderBy: 'createdAt DESC');

    return List.generate(maps.length, (i) {
      final daysJson = jsonDecode(maps[i]['exercises'] as String) as List<dynamic>;
      final days = daysJson.map((d) => WorkoutDay.fromJson(d as Map<String, dynamic>)).toList();
      
      return WorkoutPlan(
        id: maps[i]['id'] as int,
        planName: maps[i]['planName'] as String,
        splitType: maps[i]['splitType'] as String,
        days: days,
        createdAt: DateTime.parse(maps[i]['createdAt'] as String),
        isActive: (maps[i]['isActive'] as int) == 1,
        weekNumber: maps[i]['weekNumber'] as int,
      );
    });
  }

  Future<WorkoutPlan?> getActiveWorkoutPlan() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'workout_plans',
      where: 'isActive = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (maps.isEmpty) return null;

    final map = maps.first;
    final daysJson = jsonDecode(map['exercises'] as String) as List<dynamic>;
    final days = daysJson.map((d) => WorkoutDay.fromJson(d as Map<String, dynamic>)).toList();

    return WorkoutPlan(
      id: map['id'] as int,
      planName: map['planName'] as String,
      splitType: map['splitType'] as String,
      days: days,
      createdAt: DateTime.parse(map['createdAt'] as String),
      isActive: true,
      weekNumber: map['weekNumber'] as int,
    );
  }

  Future<int> updateWorkoutPlan(WorkoutPlan plan) async {
    final db = await database;
    return await db.update(
      'workout_plans',
      {
        'planName': plan.planName,
        'splitType': plan.splitType,
        'exercises': jsonEncode(plan.toJson()['days']),
        'weekNumber': plan.weekNumber,
      },
      where: 'id = ?',
      whereArgs: [plan.id],
    );
  }

  Future<int> deactivateAllPlans() async {
    final db = await database;
    return await db.update('workout_plans', {'isActive': 0});
  }

  // Workout Sessions CRUD
  Future<int> insertWorkoutSession(WorkoutSession session) async {
    final db = await database;
    return await db.insert(
      'workout_sessions',
      {
        'planId': session.planId,
        'date': session.date.toIso8601String(),
        'exercises': jsonEncode(session.exercises.map((e) => e.toJson()).toList()),
        'durationSeconds': session.durationSeconds,
        'completed': session.completed ? 1 : 0,
      },
    );
  }

  Future<List<WorkoutSession>> getWorkoutSessions({int? limit}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'workout_sessions',
      orderBy: 'date DESC',
      limit: limit,
    );

    return List.generate(maps.length, (i) {
      final exercisesJson = jsonDecode(maps[i]['exercises'] as String) as List<dynamic>;
      final exercises = exercisesJson
          .map((e) => ExerciseSession.fromJson(e as Map<String, dynamic>))
          .toList();

      return WorkoutSession(
        id: maps[i]['id'] as int,
        planId: maps[i]['planId'] as int,
        date: DateTime.parse(maps[i]['date'] as String),
        exercises: exercises,
        durationSeconds: maps[i]['durationSeconds'] as int,
        completed: (maps[i]['completed'] as int) == 1,
      );
    });
  }

  // Progress CRUD
  Future<int> insertProgress({
    required DateTime date,
    double? weight,
    Map<String, double>? bodyMeasurements,
    String? notes,
  }) async {
    final db = await database;
    return await db.insert(
      'progress',
      {
        'date': date.toIso8601String(),
        'weight': weight,
        'bodyMeasurements': bodyMeasurements != null ? jsonEncode(bodyMeasurements) : null,
        'notes': notes,
      },
    );
  }

  Future<List<Map<String, dynamic>>> getProgressHistory({int? limit}) async {
    final db = await database;
    return await db.query(
      'progress',
      orderBy: 'date DESC',
      limit: limit,
    );
  }

  // Exercise History CRUD
  Future<int> insertExerciseHistory({
    required String exerciseName,
    required DateTime date,
    required List<int> sets,
    required List<int> reps,
    double? weight,
  }) async {
    final db = await database;
    return await db.insert(
      'exercise_history',
      {
        'exerciseName': exerciseName,
        'date': date.toIso8601String(),
        'sets': jsonEncode(sets),
        'reps': jsonEncode(reps),
        'weight': weight,
      },
    );
  }

  Future<List<Map<String, dynamic>>> getExerciseHistory(String exerciseName) async {
    final db = await database;
    return await db.query(
      'exercise_history',
      where: 'exerciseName = ?',
      whereArgs: [exerciseName],
      orderBy: 'date DESC',
    );
  }

  // Streak tracking
  Future<int> markWorkoutCompleted(DateTime date) async {
    final db = await database;
    return await db.insert(
      'workout_streaks',
      {
        'date': date.toIso8601String().split('T')[0], // Store only date part
        'completed': 1,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> getCurrentStreak() async {
    final db = await database;
    final today = DateTime.now();
    int streak = 0;
    DateTime checkDate = DateTime(today.year, today.month, today.day);

    while (true) {
      final dateStr = checkDate.toIso8601String().split('T')[0];
      final result = await db.query(
        'workout_streaks',
        where: 'date = ?',
        whereArgs: [dateStr],
      );

      if (result.isEmpty) {
        // If today has no workout, check if yesterday had one
        if (checkDate.day == today.day) {
          // Today - check yesterday
          checkDate = checkDate.subtract(const Duration(days: 1));
          continue;
        } else {
          break; // Streak broken
        }
      }

      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    return streak;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

