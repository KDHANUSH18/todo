class Exercise {
  final String name;
  final String targetMuscle;
  final List<String> secondaryMuscles;
  final String difficulty; // 'Beginner', 'Intermediate', 'Advanced'
  final List<String> instructions;
  final String equipment; // 'None', 'Dumbbells', 'Barbell', 'Resistance Bands', etc.
  final int defaultSets;
  final int defaultReps;
  final int restSeconds;
  final String? youtubeLink; // Optional YouTube URL
  final List<String> safetyTips;

  Exercise({
    required this.name,
    required this.targetMuscle,
    this.secondaryMuscles = const [],
    required this.difficulty,
    required this.instructions,
    required this.equipment,
    this.defaultSets = 3,
    this.defaultReps = 10,
    this.restSeconds = 60,
    this.youtubeLink,
    this.safetyTips = const [],
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      name: json['name'] as String,
      targetMuscle: json['targetMuscle'] as String,
      secondaryMuscles: json['secondaryMuscles'] != null
          ? List<String>.from(json['secondaryMuscles'])
          : [],
      difficulty: json['difficulty'] as String,
      instructions: json['instructions'] != null
          ? List<String>.from(json['instructions'])
          : [],
      equipment: json['equipment'] as String,
      defaultSets: json['defaultSets'] as int? ?? 3,
      defaultReps: json['defaultReps'] as int? ?? 10,
      restSeconds: json['restSeconds'] as int? ?? 60,
      youtubeLink: json['youtubeLink'] as String?,
      safetyTips: json['safetyTips'] != null
          ? List<String>.from(json['safetyTips'])
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'targetMuscle': targetMuscle,
      'secondaryMuscles': secondaryMuscles,
      'difficulty': difficulty,
      'instructions': instructions,
      'equipment': equipment,
      'defaultSets': defaultSets,
      'defaultReps': defaultReps,
      'restSeconds': restSeconds,
      'youtubeLink': youtubeLink,
      'safetyTips': safetyTips,
    };
  }
}

