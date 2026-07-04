import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'services/workout_provider.dart';
import 'database/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for user preferences
  await Hive.initFlutter();
  
  // Initialize SQLite database
  await DatabaseHelper.instance.database;
  
  runApp(const WorkoutTrainerApp());
}

class WorkoutTrainerApp extends StatelessWidget {
  const WorkoutTrainerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WorkoutProvider(),
      child: MaterialApp(
        title: 'Workout Trainer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          primaryColor: const Color(0xFF6366F1), // Indigo
          scaffoldBackgroundColor: const Color(0xFF0F172A), // Dark blue-gray
          cardColor: const Color(0xFF1E293B),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1E293B),
            elevation: 0,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B), // Amber/Orange
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56), // Large buttons
              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          textTheme: const TextTheme(
            headlineLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
            headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            bodyLarge: TextStyle(fontSize: 18, color: Colors.white70),
            bodyMedium: TextStyle(fontSize: 16, color: Colors.white70),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

