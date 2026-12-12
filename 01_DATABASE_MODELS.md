# 01_DATABASE_MODELS.md - Database Schema & Logic

## 1. Database Setup Rules
- Use the `hive` and `hive_flutter` packages.
- **CRITICAL:** Do NOT use code generation (`build_runner` or `hive_generator`). You must write the `TypeAdapter` classes manually for every model. This is to ensure the code compiles instantly without terminal errors.
- Initialize Hive in `main.dart` before `runApp()`.

## 2. Enums
Define these enums strictly:

```dart
enum AttendanceStatus { present, absent, bunk, cancel }

enum SubjectType { theory, lab, project, library, sports }

enum DayOfWeek { monday, tuesday, wednesday, thursday, friday }
```

## 3. Hive Models & Manual Adapters
Create the following models. For EACH model, you must write a corresponding `TypeAdapter` with `read()` and `write()` methods. Do not use `@HiveType` annotations.

### A. Subject Model
Tracks the overall attendance for a specific subject.
```dart
class Subject {
  final String id; // UUID
  final String name; // e.g., "CV", "Lab: CV", "PE-2", "MDM", "PE-3"
  final SubjectType type;
  final int totalClasses;
  final int attendedClasses;
  final int bunkedClasses; // Specifically tracked for user stats
  
  Subject({
    required this.id,
    required this.name,
    required this.type,
    this.totalClasses = 0,
    this.attendedClasses = 0,
    this.bunkedClasses = 0,
  });

  // TODO: Implement copyWith method
}
// TODO: Write manual TypeAdapter<Subject> with read() and write()
```

### B. Timetable Slot Model
Defines the master weekly schedule.
```dart
class TimetableSlot {
  final String id;
  final DayOfWeek day;
  final int periodNumber; // 0 to 7 (3 is always recess)
  final String subjectId; // Links to Subject.id
  final String roomNo;
  final bool isRecess;
  
  TimetableSlot({
    required this.id,
    required this.day,
    required this.periodNumber,
    required this.subjectId,
    required this.roomNo,
    this.isRecess = false,
  });

  // TODO: Implement copyWith method
}
// TODO: Write manual TypeAdapter<TimetableSlot> with read() and write()
```

### C. Attendance Log Model
Tracks the history of every marked class.
```dart
class AttendanceLog {
  final String id;
  final DateTime date; // Only care about the Date part, ignore time
  final String subjectId;
  final AttendanceStatus status;
  
  AttendanceLog({
    required this.id,
    required this.date,
    required this.subjectId,
    required this.status,
  });
}
// TODO: Write manual TypeAdapter<AttendanceLog> with read() and write()
```

### D. Daily Override Model
Allows the user to change a class for a specific day without breaking the master timetable.
```dart
class DailyOverride {
  final String id;
  final DateTime date;
  final int periodNumber;
  final String originalSubjectId;
  final String newSubjectId;
  
  DailyOverride({
    required this.id,
    required this.date,
    required this.periodNumber,
    required this.originalSubjectId,
    required this.newSubjectId,
  });
}
// TODO: Write manual TypeAdapter<DailyOverride> with read() and write()
```

## 4. Hive Box Names
Register these boxes in `main.dart`:
- `subjects_box` (Stores `Subject` objects)
- `timetable_box` (Stores `TimetableSlot` objects)
- `logs_box` (Stores `AttendanceLog` objects)
- `overrides_box` (Stores `DailyOverride` objects)

## 5. Database Service Class (`DatabaseService`)
Create a singleton class `DatabaseService` with the following methods:

- `Future<void> initialize()`: Opens all 4 boxes and registers the manual TypeAdapters.
- `void seedTimetable()`: Checks if `timetable_box` is empty. If yes, populates it with the 6th Sem AIDS B master schedule (Data will be provided in a separate file). Also populates `subjects_box` with the unique subjects.
- `Future<void> markAttendance(String subjectId, AttendanceStatus status)`: 
  - Updates `subjects_box`: 
    - If `present`: total + 1, attended + 1.
    - If `absent` or `bunk`: total + 1. (If bunk, also increment bunkedClasses).
    - If `cancel`: DO NOT update `subjects_box` at all.
  - Adds a new `AttendanceLog` to `logs_box` (unless status is cancel, then maybe skip logging or log as cancelled).
- `List<TimetableSlot> getTodayClasses(DayOfWeek today)`: Fetches today's timetable, checks `overrides_box` for any changes for today's date, and returns the final list of classes for today.
- `Map<String, dynamic> calculateStats(String subjectId)`: Returns current percentage, classes needed for 75%, and classes that can be bunked based on the math engine rules.
