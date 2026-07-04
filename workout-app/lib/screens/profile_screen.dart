import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile.dart';
import '../services/workout_provider.dart';

class ProfileScreen extends StatefulWidget {
  final bool isFirstTime;
  
  const ProfileScreen({super.key, this.isFirstTime = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  
  String? _gender;
  String? _fitnessLevel;
  String? _goal;
  int? _workoutDaysPerWeek;
  List<String> _equipment = [];

  @override
  void initState() {
    super.initState();
    _loadExistingProfile();
  }

  Future<void> _loadExistingProfile() async {
    final provider = Provider.of<WorkoutProvider>(context, listen: false);
    if (provider.userProfile != null) {
      final profile = provider.userProfile!;
      _ageController.text = profile.age?.toString() ?? '';
      _heightController.text = profile.height?.toString() ?? '';
      _weightController.text = profile.weight?.toString() ?? '';
      _gender = profile.gender;
      _fitnessLevel = profile.fitnessLevel;
      _goal = profile.goal;
      _workoutDaysPerWeek = profile.workoutDaysPerWeek;
      _equipment = List.from(profile.equipment ?? []);
      setState(() {});
    }
  }

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.isFirstTime) ...[
                Text(
                  'Welcome! Let\'s set up your profile',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'This helps us create the perfect workout plan for you',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
              ],
              
              // Age
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  hintText: 'Enter your age',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your age';
                  }
                  final age = int.tryParse(value);
                  if (age == null || age < 13 || age > 100) {
                    return 'Please enter a valid age';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // Height
              TextFormField(
                controller: _heightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Height (cm)',
                  hintText: 'e.g., 175',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your height';
                  }
                  final height = double.tryParse(value);
                  if (height == null || height < 100 || height > 250) {
                    return 'Please enter a valid height (100-250 cm)';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // Weight
              TextFormField(
                controller: _weightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Weight (kg)',
                  hintText: 'e.g., 70',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your weight';
                  }
                  final weight = double.tryParse(value);
                  if (weight == null || weight < 30 || weight > 300) {
                    return 'Please enter a valid weight (30-300 kg)';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 24),
              
              // Gender
              Text(
                'Gender',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['Male', 'Female', 'Other'].map((gender) {
                  return ChoiceChip(
                    label: Text(gender),
                    selected: _gender == gender,
                    onSelected: (selected) {
                      setState(() {
                        _gender = selected ? gender : null;
                      });
                    },
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 24),
              
              // Fitness Level
              Text(
                'Fitness Level',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['Beginner', 'Intermediate', 'Advanced'].map((level) {
                  return ChoiceChip(
                    label: Text(level),
                    selected: _fitnessLevel == level,
                    onSelected: (selected) {
                      setState(() {
                        _fitnessLevel = selected ? level : null;
                      });
                    },
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 24),
              
              // Goal
              Text(
                'Goal',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Fat Loss', 'Muscle Gain', 'Strength', 'Endurance'].map((goal) {
                  return ChoiceChip(
                    label: Text(goal),
                    selected: _goal == goal,
                    onSelected: (selected) {
                      setState(() {
                        _goal = selected ? goal : null;
                      });
                    },
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 24),
              
              // Workout Days Per Week
              Text(
                'Workout Days Per Week',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [2, 3, 4, 5, 6].map((days) {
                  return ChoiceChip(
                    label: Text('$days days'),
                    selected: _workoutDaysPerWeek == days,
                    onSelected: (selected) {
                      setState(() {
                        _workoutDaysPerWeek = selected ? days : null;
                      });
                    },
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 24),
              
              // Equipment
              Text(
                'Available Equipment',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['None', 'Dumbbells', 'Barbell', 'Resistance Bands'].map((eq) {
                  return FilterChip(
                    label: Text(eq),
                    selected: _equipment.contains(eq),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _equipment.add(eq);
                        } else {
                          _equipment.remove(eq);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 32),
              
              // Save Button
              ElevatedButton(
                onPressed: _saveProfile,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Save Profile'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_gender == null || 
        _fitnessLevel == null || 
        _goal == null || 
        _workoutDaysPerWeek == null ||
        _equipment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields'),
        ),
      );
      return;
    }

    final profile = UserProfile(
      age: int.parse(_ageController.text),
      height: double.parse(_heightController.text),
      weight: double.parse(_weightController.text),
      gender: _gender,
      fitnessLevel: _fitnessLevel,
      goal: _goal,
      workoutDaysPerWeek: _workoutDaysPerWeek,
      equipment: _equipment,
      isSetupComplete: true,
    );

    final provider = Provider.of<WorkoutProvider>(context, listen: false);
    await provider.saveUserProfile(profile);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile saved successfully!'),
        ),
      );
      
      if (widget.isFirstTime) {
        // Generate workout plan automatically
        try {
          await provider.generateWorkoutPlan();
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error generating plan: ${e.toString()}'),
              ),
            );
          }
        }
      }
    }
  }
}

