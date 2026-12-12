# 04_GLUE_AND_ROUTING.md - State Management & Navigation

## 1. Instructions for the AI Agent
Use this file to generate the Riverpod providers and `go_router` setup. This acts as the "glue" between the Hive database and the Flutter UI.

## 2. Riverpod Providers (`lib/domain/providers/`)
Create a file `lib/domain/providers/app_providers.dart`. Use `flutter_riverpod`.

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/database_service.dart';
import '../../data/models.dart';

// Provider for the DatabaseService singleton
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService.instance;
});

// Provider to watch today's classes (auto-updates if DB changes)
final todayClassesProvider = Provider<List<TimetableSlot>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.getTodayClasses();
});

// Provider to watch overall attendance percentage
final overallAttendanceProvider = Provider<double>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.getOverallPercentage();
});

// Provider to get a specific subject's stats by ID
final subjectStatsProvider = Provider.family<Map<String, dynamic>, String>((ref, subjectId) {
  final db = ref.watch(databaseServiceProvider);
  final subject = db.getSubject(subjectId);
  if (subject == null) return {};
  
  return {
    'name': subject.name,
    'percentage': subject.percentage,
    'neededFor75': subject.classesNeededFor75(),
    'canBunk': subject.canBunkFor75(),
    'total': subject.totalClasses,
    'attended': subject.attendedClasses,
    'bunked': subject.bunkedClasses,
  };
});
```

## 3. GoRouter Setup (`lib/core/app_router.dart`)
Create a file `lib/core/app_router.dart`. Define 3 main routes:

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../presentation/screens/home_screen.dart';
import '../presentation/screens/timetable_screen.dart';
import '../presentation/screens/stats_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // 1. Dashboard (Home)
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    // 2. Full Weekly Timetable (with Override capability)
    GoRoute(
      path: '/timetable',
      builder: (context, state) => const TimetableScreen(),
    ),
    // 3. Subject Stats & Bunk Calculator
    GoRoute(
      path: '/stats',
      builder: (context, state) => const StatsScreen(),
    ),
  ],
);
```
*Note: Update `main.dart` to use `routerConfig: appRouter.config()` instead of `home: HomeScreen()`.*

## 4. UI Integration Rules
- Use `ref.watch(todayClassesProvider)` inside the `HomeScreen` to get the list of classes.
- When a user taps "Present", "Absent", "Bunk", or "Cancel", call `ref.read(databaseServiceProvider).markAttendance(subjectId, status)`.
- Because we use Riverpod, the UI will **automatically rebuild** and update the percentage badges instantly without needing `setState`.
```

***


