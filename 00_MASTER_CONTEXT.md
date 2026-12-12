# 00_MASTER_CONTEXT.md - The Bible of the App

## 1. Project Overview
You are building a lightweight, offline-first, highly animated Android Attendance Tracker app for a 6th Semester AIDS Section B student. The app must be beautiful, use motion graphics, and strictly follow the business rules below.

## 2. Strict Tech Stack (DO NOT DEVIATE)
- **Framework:** Flutter (Dart)
- **Database:** Hive (Local, NoSQL). **CRITICAL:** Do NOT use `build_runner` or `hive_generator`. Write manual `TypeAdapter` classes for all models to prevent terminal build errors.
- **State Management:** `flutter_riverpod`
- **Animations:** `flutter_animate` (for UI transitions) and `lottie` (for status change icons).
- **Routing:** `go_router`

## 3. Core Business Rules (MUST FOLLOW EXACTLY)
1. **Weightage = 1:** Every single class (whether 1-hour theory or 2-hour lab) counts as exactly `1` unit. No complex weight calculations.
2. **Generic Naming:** Do NOT use specific elective names. Use ONLY these exact strings in the DB and UI:
   - `"MDM"` (for MDM 4)
   - `"PE-2"` (for Professional Elective 2)
   - `"PE-3"` (for Professional Elective 3)
3. **Strict Separation:** Theory and Labs are completely different subjects. "CV" and "Lab: CV" are two separate entries in the database with separate attendance counters.
4. **The 4 Attendance Statuses:**
   - `Present`: Total + 1, Attended + 1
   - `Absent`: Total + 1, Attended + 0 (Counts against percentage)
   - `Bunk`: Total + 1, Attended + 0 (Functionally same as absent, but tracked separately for user stats)
   - `Cancel`: Total + 0, Attended + 0 (Class didn't happen. Zero impact on math).
5. **Slot Override:** The user must be able to change the subject for a specific day/period without altering the master timetable (e.g., if a teacher was absent and another subject took the slot).

## 4. The Math Engine (75% & 60% Calculators)
Implement these exact formulas. Do not invent your own math.
- **Current Percentage:** `(Attended / Total) * 100`
- **Classes needed to attend to reach 75%:** 
  `X = (3 * Total) - (4 * Attended)` 
  *(If X <= 0, they already have >75%)*
- **Classes they can BUNK and stay above 75%:** 
  `Y = floor((4 * Attended) - (3 * Total)) / 3`
  *(If Y < 0, they cannot bunk any)*
- *Note: The exact same formulas apply for the 60% warning threshold, just replace 0.75 with 0.60 (which changes the multipliers to 2 and 3).*

## 5. UI/UX & Motion Graphics Directives
- **Theme:** Glassmorphism. Use semi-transparent cards with blurred backgrounds.
- **Dynamic Colors:** The overall app accent color changes based on attendance: Green (>85%), Yellow (75-85%), Red (<75%).
- **Animations:** Use `flutter_animate` for card entrances (`.animate().fade().slideY()`). Use Lottie JSON animations for the 4 status buttons (e.g., a satisfying checkmark for Present, a rain cloud for Absent).
- **Interactions:** Swipe right on a class card to mark Present, swipe left to mark Bunk.

## 6. File Structure Expectations
- `lib/core/` (Themes, constants, math utils)
- `lib/data/` (Hive models, manual TypeAdapters, database service)
- `lib/domain/` (Riverpod providers, state notifiers)
- `lib/presentation/` (Screens, widgets, Lottie assets)
