import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile.dart';
import '../models/workout_plan.dart';
import '../models/exercise.dart';
import '../database/database_helper.dart';
import '../database/exercise_loader.dart';
import 'workout_generator.dart';

class WorkoutProvider extends ChangeNotifier {
  UserProfile? _userProfile;
  WorkoutPlan? _activePlan;
  List<Exercise> _allExercises = [];
  bool _isLoading = false;

  UserProfile? get userProfile => _userProfile;
  WorkoutPlan? get activePlan => _activePlan;
  List<Exercise> get allExercises => _allExercises;
  bool get isLoading => _isLoading;
  bool get isProfileComplete => _userProfile?.hasRequiredFields ?? false;

  WorkoutProvider() {
    _loadUserProfile();
    _loadExercises();
    _loadActivePlan();
  }

  Future<void> _loadUserProfile() async {
    try {
      final box = await Hive.openBox('userProfile');
      if (box.get('profile') != null) {
        _userProfile = UserProfile.fromJson(Map<String, dynamic>.from(box.get('profile')));
        notifyListeners();
      }
    } catch (e) {
      print('Error loading user profile: $e');
    }
  }

  Future<void> _loadExercises() async {
    _allExercises = await ExerciseLoader.loadExercises();
    notifyListeners();
  }

  Future<void> _loadActivePlan() async {
    _activePlan = await DatabaseHelper.instance.getActiveWorkoutPlan();
    notifyListeners();
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    try {
      final box = await Hive.openBox('userProfile');
      await box.put('profile', profile.toJson());
      _userProfile = profile;
      notifyListeners();
    } catch (e) {
      print('Error saving user profile: $e');
    }
  }

  Future<void> generateWorkoutPlan() async {
    if (_userProfile == null || !_userProfile!.hasRequiredFields) {
      throw Exception('User profile is incomplete');
    }

    _isLoading = true;
    notifyListeners();

    try {
      // Deactivate all existing plans
      await DatabaseHelper.instance.deactivateAllPlans();

      // Generate new plan
      final generator = WorkoutGenerator(
        userProfile: _userProfile!,
        allExercises: _allExercises,
      );

      final newPlan = await generator.generatePlan();
      
      // Save to database
      final planId = await DatabaseHelper.instance.insertWorkoutPlan(newPlan);
      _activePlan = newPlan.copyWith(id: planId);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateActivePlan(WorkoutPlan plan) async {
    await DatabaseHelper.instance.updateWorkoutPlan(plan);
    _activePlan = plan;
    notifyListeners();
  }

  Exercise? getExerciseByName(String name) {
    try {
      return _allExercises.firstWhere((e) => e.name == name);
    } catch (e) {
      return null;
    }
  }
}

