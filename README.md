# Bunkr

**Offline-first attendance tracker for 6th Sem AIDS Section B.**

Mark classes in seconds, stay above 75%, and never lose your data — everything lives on your phone.

---

## Why Bunkr?

College attendance is stressful when you are guessing. Bunkr turns your weekly timetable into a living tracker: swipe to mark, get instant math for how many classes you can bunk (or must attend), and keep a full history you can edit later.

No accounts. No cloud. No internet required.

---

## Features

### Today's schedule
- See today's classes grouped into clean blocks (2-hour labs stay together)
- Swipe **right** → Present · Swipe **left** → Bunk
- Tap a class for the full action sheet

### Attendance actions
| Action | What it does | Affects %? |
|--------|----------------|------------|
| **Present** | You attended | Yes (+1 total, +1 attended) |
| **Bunk** | You skipped (tracked separately) | Yes (+1 total) |
| **Absent** | Missed / not marked present | Yes (+1 total) |
| **Cancel** | *This* class didn't happen | No |
| **Holiday** | *Entire day* cancelled | No |
| **Change Class** | Swap subject for this slot today only | Counts toward the new subject |

### Extra classes
- Add an extra class on **Sunday**
- Fill empty **9:00–10:00** slots (Wed / Thu / Fri)
- Pick subject + time — it joins the schedule and the math

### Stats & warnings
- Live percentage with a dynamic accent color  
  - Green **>85%** · Yellow **75–85%** · Red **<75%**
- Dashboard warnings when any subject dips below 75%
- “Classes needed” and “can bunk” calculators for 75% and 60%

### History
- Browse past marks by day
- Edit status or delete a record — totals recalculate safely

### Timetable
- Full Mon–Sat master schedule
- Day-only subject overrides without breaking the master plan

---

## Tech stack

| Layer | Choice |
|-------|--------|
| Framework | Flutter (Dart) |
| Local DB | Hive (manual TypeAdapters — no code gen) |
| State | Riverpod |
| Motion | flutter_animate + Lottie |
| Routing | go_router |

---

## Business rules (locked in)

1. **Weight = 1** — every class (1-hour or 2-hour lab) counts as one unit  
2. Electives use generic names only: `MDM`, `PE-2`, `PE-3`  
3. Theory and labs are separate subjects (`CV` ≠ `Lab: CV`)  
4. **Cancel** = one class · **Holiday** = whole day  
5. Slot overrides / change-class never rewrite the master timetable  

### Math engine

```
percentage     = (attended / total) × 100
need for 75%   = (3 × total) − (4 × attended)     # ≤ 0 → already safe
can bunk @75%  = floor(((4 × attended) − (3 × total)) / 3)
```

Same formulas for 60% with multipliers `2` and `3`.

---

## Project layout

```
lib/
  core/           # theme, constants, math
  data/           # Hive models, adapters, DB service, seed timetable
  domain/         # Riverpod providers, class blocks
  presentation/   # screens, sheets, glass UI, Lottie
```

---

## Getting started

```bash
flutter pub get
flutter run
```

Debug APK (local):

```bash
flutter build apk --debug
```

CI also builds a debug APK on pushes to `main` — download it from the Actions artifact `bunkr-debug-apk`.

---

## Subjects seeded for AIDS B

MDM · PE-2 · Lab: PE-2 · PE-3 · Lab: PE-3 · NLP · Lab: NLP · CV · Lab: CV · DTRM · Lab: CC · PROJECT · LIBRARY · SPORTS

---

## License

Personal / academic use for the AIDS Section B timetable. Built with care so you can bunk smarter — not harder.
