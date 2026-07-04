# Personal Workout Trainer App 🏋️

A completely FREE, offline-first mobile app that acts as your personal trainer.

## 🎯 Tech Stack (100% FREE)

- **Frontend**: Flutter (Dart)
- **Database**: SQLite (sqflite package) + Hive (for preferences)
- **Charts**: fl_chart (free)
- **State Management**: Provider (free)
- **No APIs**: Everything runs locally
- **No Cloud**: Fully offline

## 📱 Features

1. ✅ User Profile (Age, Height, Weight, Goals, Equipment)
2. ✅ Smart Workout Plan Generator
3. ✅ Exercise Database (Local JSON)
4. ✅ Workout Session Mode with Timer
5. ✅ Progress Tracking with Charts
6. ✅ Rule-based AI Logic
7. ✅ Dark Mode UI
8. ✅ Fully Offline

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (free): https://flutter.dev/docs/get-started/install
- Android Studio (free) OR VS Code with Flutter extension
- Android device or emulator

### Installation

1. **Install Flutter** (if not installed):
   ```bash
   # Download from: https://flutter.dev/docs/get-started/install
   # Verify installation:
   flutter doctor
   ```

2. **Navigate to project**:
   ```bash
   cd workout-app
   ```

3. **Get dependencies**:
   ```bash
   flutter pub get
   ```

4. **Run the app**:
   ```bash
   flutter run
   ```

### Build APK (FREE - No Google Play Account Needed)

```bash
# Debug APK (for testing)
flutter build apk --debug

# Release APK (optimized)
flutter build apk --release

# APK will be in: build/app/outputs/flutter-apk/app-release.apk
```

## 📂 Project Structure

```
workout-app/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/                   # Data models
│   │   ├── user_profile.dart
│   │   ├── exercise.dart
│   │   ├── workout_plan.dart
│   │   └── workout_session.dart
│   ├── database/                 # Database layer
│   │   ├── database_helper.dart  # SQLite
│   │   └── exercise_loader.dart  # JSON loader
│   ├── services/                 # Business logic
│   │   ├── workout_generator.dart
│   │   ├── progress_tracker.dart
│   │   └── ai_logic.dart
│   ├── screens/                   # UI screens
│   │   ├── home_screen.dart
│   │   ├── profile_screen.dart
│   │   ├── workout_session_screen.dart
│   │   ├── progress_screen.dart
│   │   └── exercise_detail_screen.dart
│   └── widgets/                  # Reusable widgets
│       ├── rest_timer.dart
│       └── progress_chart.dart
├── assets/
│   └── exercises.json            # Exercise database
└── pubspec.yaml                  # Dependencies
```

## 🗄️ Database Schema

### User Profile (Hive Box)
- age: int
- height: double (cm)
- weight: double (kg)
- gender: String
- fitnessLevel: String
- goal: String
- workoutDaysPerWeek: int
- equipment: List<String>

### Workout Plans (SQLite)
- id: INTEGER PRIMARY KEY
- planName: TEXT
- splitType: TEXT
- exercises: TEXT (JSON)
- createdAt: TEXT
- isActive: INTEGER

### Workout Sessions (SQLite)
- id: INTEGER PRIMARY KEY
- planId: INTEGER
- date: TEXT
- exercises: TEXT (JSON)
- duration: INTEGER (seconds)
- completed: INTEGER (0/1)

### Progress (SQLite)
- id: INTEGER PRIMARY KEY
- date: TEXT
- weight: REAL
- bodyMeasurements: TEXT (JSON)
- notes: TEXT

### Exercise History (SQLite)
- id: INTEGER PRIMARY KEY
- exerciseName: TEXT
- date: TEXT
- sets: TEXT (JSON)
- reps: TEXT (JSON)
- weight: REAL

## 🧠 Workout Generation Logic

1. **Determine Split Type**:
   - 2-3 days/week → Full Body
   - 4 days/week → Upper/Lower
   - 5-6 days/week → Push/Pull/Legs

2. **Filter Exercises**:
   - By equipment available
   - By fitness level
   - By goal (muscle groups)

3. **Progressive Overload**:
   - Week 1-2: Base sets/reps
   - Week 3-4: +1 rep or +5% weight
   - Week 5-6: +1 set
   - Week 7: Deload week (-20% volume)

4. **AI Adaptation**:
   - Missed workouts → Reduce volume
   - Completed all → Increase difficulty
   - Auto deload every 8 weeks

## 🎨 UI/UX Design

- **Theme**: Dark mode by default
- **Buttons**: Large, gym-friendly (min 48dp height)
- **Colors**: 
  - Primary: Deep Blue/Purple
  - Accent: Orange/Red (for action buttons)
  - Background: Dark gray/black
- **Typography**: Large, readable fonts
- **Navigation**: Bottom navigation bar

## 📊 Future Improvements (Still Free)

1. Exercise form videos (local assets or YouTube links)
2. Rest timer sounds/vibrations
3. Export data to CSV
4. More split types (Bro Split, etc.)
5. Custom exercise creation
6. Workout templates library
7. Social sharing (local images)

## 📝 License

Personal use only - Not for commercial distribution.

