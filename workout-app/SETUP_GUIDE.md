# Complete Setup Guide for Workout Trainer App

## 🎯 Tech Stack (100% FREE)

- **Frontend**: Flutter (Dart)
- **Database**: SQLite (sqflite) + Hive (for preferences)
- **Charts**: fl_chart (free)
- **State Management**: Provider (free)
- **No APIs**: Everything runs locally
- **No Cloud**: Fully offline

## 📋 Prerequisites

### 1. Install Flutter SDK (FREE)

1. **Download Flutter**:
   - Visit: https://flutter.dev/docs/get-started/install
   - Choose your operating system (Windows/Mac/Linux)
   - Download the Flutter SDK zip file

2. **Extract and Setup**:
   - Extract to a location like `C:\src\flutter` (Windows) or `~/development/flutter` (Mac/Linux)
   - Add Flutter to your PATH:
     - **Windows**: Add `C:\src\flutter\bin` to your system PATH
     - **Mac/Linux**: Add `~/development/flutter/bin` to your PATH

3. **Verify Installation**:
   ```bash
   flutter doctor
   ```
   - This will check your setup and show what's missing
   - Install any missing dependencies it suggests

### 2. Install Android Studio (FREE)

1. **Download Android Studio**:
   - Visit: https://developer.android.com/studio
   - Download and install

2. **Setup Android SDK**:
   - Open Android Studio
   - Go to **Tools → SDK Manager**
   - Install Android SDK (API 33 or higher recommended)
   - Install Android SDK Platform-Tools

3. **Setup Android Emulator** (Optional - for testing):
   - Go to **Tools → Device Manager**
   - Click **Create Device**
   - Choose a phone (e.g., Pixel 5)
   - Download a system image (API 33 recommended)
   - Click **Finish**

### 3. Install VS Code (Optional but Recommended)

1. **Download VS Code**: https://code.visualstudio.com/
2. **Install Flutter Extension**:
   - Open VS Code
   - Go to Extensions (Ctrl+Shift+X)
   - Search for "Flutter"
   - Install the Flutter extension by Dart Code

## 🚀 Project Setup

### Step 1: Navigate to Project

```bash
cd "workout-app"
```

### Step 2: Get Dependencies

```bash
flutter pub get
```

This downloads all required packages (sqflite, hive, provider, fl_chart, etc.)

### Step 3: Check for Issues

```bash
flutter doctor
```

Make sure everything shows green checkmarks.

## 📱 Running the App

### Option 1: Run on Android Emulator

1. **Start Emulator**:
   - Open Android Studio
   - Go to **Tools → Device Manager**
   - Click the play button next to your emulator

2. **Run App**:
   ```bash
   flutter run
   ```

### Option 2: Run on Physical Android Device

1. **Enable Developer Mode**:
   - Go to **Settings → About Phone**
   - Tap **Build Number** 7 times
   - Go back to **Settings**
   - Find **Developer Options**
   - Enable **USB Debugging**

2. **Connect Phone**:
   - Connect phone via USB
   - Allow USB debugging when prompted

3. **Run App**:
   ```bash
   flutter run
   ```

### Option 3: Run on iOS (Mac Only)

1. **Install Xcode** (from App Store - FREE)
2. **Run**:
   ```bash
   flutter run
   ```

## 🔨 Building APK (FREE - No Google Play Account Needed)

### Build Debug APK (for testing)

```bash
flutter build apk --debug
```

**Location**: `build/app/outputs/flutter-apk/app-debug.apk`

### Build Release APK (optimized, smaller size)

```bash
flutter build apk --release
```

**Location**: `build/app/outputs/flutter-apk/app-release.apk`

### Install APK on Your Phone

1. Transfer the APK file to your phone (via USB, email, or cloud)
2. On your phone, go to **Settings → Security**
3. Enable **Install from Unknown Sources**
4. Open the APK file and tap **Install**

## 📂 Project Structure Explained

```
workout-app/
├── lib/
│   ├── main.dart                 # App entry point - starts the app
│   ├── models/                   # Data structures
│   │   ├── user_profile.dart    # User info (age, weight, goals)
│   │   ├── exercise.dart        # Exercise data structure
│   │   ├── workout_plan.dart    # Workout plan structure
│   │   └── workout_session.dart # Active workout session
│   ├── database/                 # Data storage
│   │   ├── database_helper.dart # SQLite database operations
│   │   └── exercise_loader.dart # Loads exercises from JSON
│   ├── services/                # Business logic
│   │   ├── workout_provider.dart    # State management
│   │   ├── workout_generator.dart  # Creates workout plans
│   │   ├── progress_tracker.dart   # Tracks progress
│   │   └── ai_logic.dart           # Rule-based adjustments
│   ├── screens/                   # UI screens
│   │   ├── home_screen.dart         # Main dashboard
│   │   ├── profile_screen.dart      # User profile setup
│   │   ├── workout_session_screen.dart # Active workout
│   │   ├── progress_screen.dart     # Progress tracking
│   │   └── exercise_detail_screen.dart # Exercise info
│   └── widgets/                    # Reusable UI components
│       ├── rest_timer.dart          # Rest timer widget
│       └── progress_chart.dart      # Progress charts
├── assets/
│   └── exercises.json              # Exercise database (30+ exercises)
└── pubspec.yaml                    # Dependencies and config
```

## 🎮 How to Use the App

### First Time Setup

1. **Open the app** - You'll see the profile screen
2. **Fill in your details**:
   - Age
   - Height (in cm)
   - Weight (in kg)
   - Gender
   - Fitness Level (Beginner/Intermediate/Advanced)
   - Goal (Fat Loss/Muscle Gain/Strength/Endurance)
   - Workout Days Per Week (2-6 days)
   - Available Equipment (None/Dumbbells/Barbell/Resistance Bands)
3. **Tap "Save Profile"** - The app will automatically generate your workout plan

### Daily Use

1. **Home Tab**: View your streak, active plan, and quick stats
2. **Workout Tab**: 
   - See today's workout
   - Tap "Start Workout"
   - Complete sets by checking them off
   - Use rest timer between sets
   - Tap "Next Exercise" when done
   - Finish workout when complete
3. **Progress Tab**: 
   - View workout statistics
   - See weight progress chart
   - View workout history
   - Add weight measurements
4. **Profile Tab**: Edit your profile or generate a new plan

## 🧠 How Workout Generation Works

### Split Type Selection
- **2-3 days/week** → Full Body workouts
- **4 days/week** → Upper/Lower split
- **5-6 days/week** → Push/Pull/Legs split

### Exercise Selection
- Filters exercises based on:
  - Available equipment
  - Fitness level
  - Goal (targets specific muscle groups)

### Progressive Overload
- **Week 1-2**: Base sets/reps
- **Week 3-4**: +1 rep or +5% weight
- **Week 5-6**: +1 set
- **Week 7**: Deload week (-20% volume)
- **Week 8+**: Cycle repeats

### AI Adjustments (Rule-Based)
- **Missed workouts** → Reduces volume by 20%
- **Completed all workouts** → Increases difficulty by 15%
- **Auto deload** every 8 weeks
- **Streak tracking** for motivation

## 🐛 Troubleshooting

### Issue: "flutter: command not found"
**Solution**: Add Flutter to your PATH (see Prerequisites section)

### Issue: "No devices found"
**Solution**: 
- Make sure emulator is running OR
- Enable USB debugging on your phone
- Check connection: `flutter devices`

### Issue: "pub get failed"
**Solution**: 
- Check internet connection
- Run `flutter pub cache repair`
- Delete `pubspec.lock` and run `flutter pub get` again

### Issue: App crashes on startup
**Solution**:
- Check `flutter doctor` for issues
- Try `flutter clean` then `flutter pub get`
- Check Android SDK is installed

### Issue: Can't install APK
**Solution**:
- Enable "Install from Unknown Sources" in phone settings
- Make sure APK is not corrupted (re-download)

## 📊 Features Summary

✅ **User Profile**: Age, height, weight, goals, equipment
✅ **Smart Workout Plans**: Auto-generated based on your profile
✅ **30+ Exercises**: Bodyweight, dumbbells, barbell, resistance bands
✅ **Workout Session**: Track sets, reps, rest timer
✅ **Progress Tracking**: Weight, strength, streaks, charts
✅ **Rule-Based AI**: Adapts to your performance
✅ **Dark Mode**: Easy on the eyes
✅ **Fully Offline**: No internet required
✅ **100% Free**: No subscriptions, no ads

## 🔮 Future Improvements (Still Free)

1. More exercises (add to `exercises.json`)
2. Custom exercise creation
3. Workout templates library
4. Export data to CSV
5. Rest timer sounds/vibrations
6. Exercise form videos (local assets)
7. More split types (Bro Split, etc.)

## 📝 Notes

- **Data Storage**: All data is stored locally on your device
- **No Cloud**: Everything works offline
- **Privacy**: Your data never leaves your device
- **Free Forever**: No hidden costs or subscriptions

## 🆘 Need Help?

1. Check Flutter documentation: https://flutter.dev/docs
2. Check error messages in terminal
3. Run `flutter doctor` to diagnose issues
4. Check that all dependencies are installed

---

**Enjoy your free personal trainer app! 💪**

