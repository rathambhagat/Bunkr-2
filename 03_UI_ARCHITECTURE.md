# 03_UI_ARCHITECTURE.md - UI/UX & Motion Graphics

## 1. Design System & Theme
- **Core Aesthetic:** Glassmorphism. Use `BackdropFilter` with `ImageFilter.blur` for cards. 
- **Background:** A deep, rich gradient (e.g., Dark Navy to Deep Purple) that makes the glass cards pop.
- **Dynamic Accent Color:** The primary accent color of the app must change based on the user's overall attendance:
  - `> 85%`: Emerald Green (Safe)
  - `75% - 85%`: Amber/Yellow (Warning)
  - `< 75%`: Crimson Red (Danger)

## 2. Screen Architecture & Navigation
Use `go_router` for navigation. The app has 3 main screens:

### Screen 1: Dashboard (Home)
- **Top Section:** A large, beautiful glass card showing "Overall Attendance". Inside, a circular progress indicator with the dynamic accent color. Below it, text showing "You can bunk X more classes".
- **Middle Section:** "Today's Schedule". A horizontal or vertical list of today's classes.
  - *Motion Graphic:* Each class card should animate in using `flutter_animate` (e.g., `.animate(onPlay: (controller) => controller.repeat()).fade().slideX(begin: 0.1).scale()`).
  - *Swipe Actions:* Use `Dismissible`. Swipe Right = Present (Green background), Swipe Left = Bunk (Red background).
- **Bottom Navigation:** 3 tabs (Dashboard, Full Timetable, Stats).

### Screen 2: Full Timetable (Weekly View)
- A clean, grid-based or list-based view of the entire week.
- **Override Feature:** Tapping on any class slot opens a bottom sheet. The bottom sheet has a dropdown to "Change Subject for this day only". This writes to the `overrides_box` without touching the master `timetable_box`.

### Screen 3: Subject Stats & Bunk Calculator
- A list of all subjects.
- Tapping a subject opens a detailed page.
- **The Math Engine UI:** 
  - Show a gauge chart for current percentage.
  - Show two distinct cards:
    1. "Classes to attend for 75%: [X]" (Green text)
    2. "Classes you can bunk: [Y]" (Red text, or "0" if none).

## 3. The Attendance Marking UI (Crucial)
When a user taps on a class (instead of swiping), open a beautiful Bottom Sheet to mark attendance.
- It must have **4 large, tappable buttons** with Lottie animations:
  1. **Present:** Shows a Lottie animation of a satisfying green checkmark popping in.
  2. **Absent:** Shows a Lottie animation of a red cross or a sad face.
  3. **Bunk:** Shows a Lottie animation of a beach chair or a sleeping face.
  4. **Cancel:** Shows a Lottie animation of a ghost or a "poof" cloud (meaning the class vanished).
- *Rule:* Tapping "Cancel" immediately closes the sheet and does NOT update the database totals.

## 4. Required Packages for UI
Ensure these are in `pubspec.yaml`:
- `flutter_animate`: For all list entrances, hovers, and transitions.
- `lottie`: For the 4 attendance status buttons.
- `glassmorphism`: Or just use native `BackdropFilter` (Native is preferred for performance).
- `fl_chart`: For the circular progress and gauge charts in the Stats screen.
- `go_router`: For navigation.

## 5. Strict UI Rules
- **NO HARDCODED COLORS:** All colors must be pulled from the `Theme.of(context)` or the dynamic color provider.
- **NO CLIPPING ISSUES:** Ensure glassmorphic cards have proper margins and `clipBehavior: Clip.antiAlias` so the blur doesn't bleed outside the rounded corners.
- **HAPTIC FEEDBACK:** Use `HapticFeedback.lightImpact()` when swiping to mark attendance, and `HapticFeedback.selectionClick()` when tapping buttons.
