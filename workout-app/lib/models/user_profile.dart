class UserProfile {
  int? age;
  double? height; // in cm
  double? weight; // in kg
  String? gender; // 'Male', 'Female', 'Other'
  String? fitnessLevel; // 'Beginner', 'Intermediate', 'Advanced'
  String? goal; // 'Fat Loss', 'Muscle Gain', 'Strength', 'Endurance'
  int? workoutDaysPerWeek;
  List<String>? equipment; // ['None', 'Dumbbells', 'Barbell', 'Resistance Bands']
  bool isSetupComplete;

  UserProfile({
    this.age,
    this.height,
    this.weight,
    this.gender,
    this.fitnessLevel,
    this.goal,
    this.workoutDaysPerWeek,
    this.equipment,
    this.isSetupComplete = false,
  });

  // Helper methods
  double? get bmi {
    if (height == null || weight == null || height == 0) return null;
    return weight! / ((height! / 100) * (height! / 100));
  }

  bool get hasRequiredFields {
    return age != null &&
        height != null &&
        weight != null &&
        gender != null &&
        fitnessLevel != null &&
        goal != null &&
        workoutDaysPerWeek != null &&
        equipment != null &&
        equipment!.isNotEmpty;
  }

  Map<String, dynamic> toJson() {
    return {
      'age': age,
      'height': height,
      'weight': weight,
      'gender': gender,
      'fitnessLevel': fitnessLevel,
      'goal': goal,
      'workoutDaysPerWeek': workoutDaysPerWeek,
      'equipment': equipment,
      'isSetupComplete': isSetupComplete,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      age: json['age'],
      height: json['height']?.toDouble(),
      weight: json['weight']?.toDouble(),
      gender: json['gender'],
      fitnessLevel: json['fitnessLevel'],
      goal: json['goal'],
      workoutDaysPerWeek: json['workoutDaysPerWeek'],
      equipment: json['equipment'] != null ? List<String>.from(json['equipment']) : null,
      isSetupComplete: json['isSetupComplete'] ?? false,
    );
  }
}

