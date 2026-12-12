import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../core/math_engine.dart';
import '../models/adapters.dart';
import '../models/attendance_log.dart';
import '../models/daily_override.dart';
import '../models/enums.dart';
import '../models/subject.dart';
import '../models/timetable_slot.dart';
import 'timetable_seed.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  static const String subjectsBoxName = 'subjects_box';
  static const String timetableBoxName = 'timetable_box';
  static const String logsBoxName = 'logs_box';
  static const String overridesBoxName = 'overrides_box';

  static final Uuid _uuid = Uuid();

  late Box<Subject> _subjectsBox;
  late Box<TimetableSlot> _timetableBox;
  late Box<AttendanceLog> _logsBox;
  late Box<DailyOverride> _overridesBox;

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    _registerAdapters();
    _subjectsBox = await Hive.openBox<Subject>(subjectsBoxName);
    _timetableBox = await Hive.openBox<TimetableSlot>(timetableBoxName);
    _logsBox = await Hive.openBox<AttendanceLog>(logsBoxName);
    _overridesBox = await Hive.openBox<DailyOverride>(overridesBoxName);
    _initialized = true;
  }

  void _registerAdapters() {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(SubjectAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TimetableSlotAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(AttendanceLogAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(DailyOverrideAdapter());
    }
  }

  Future<void> seedTimetable() async {
    if (!_initialized) {
      await initialize();
    }
    if (_subjectsBox.isEmpty) {
      final subjectMap = <String, Subject>{
        for (final subject in TimetableSeed.subjects) subject.id: subject,
      };
      await _subjectsBox.putAll(subjectMap);
    }
    if (_timetableBox.isEmpty) {
      final slots = <String, TimetableSlot>{};
      for (final entry in TimetableSeed.schedule.entries) {
        for (final seed in entry.value) {
          if (seed.isRecess) {
            final slot = TimetableSlot(
              id: '${entry.key.name}_recess_${seed.period}',
              day: entry.key,
              periodNumber: seed.period,
              subjectId: '',
              roomNo: '',
              isRecess: true,
            );
            slots[slot.id] = slot;
          } else if (seed.subjectId != null) {
            final slot = TimetableSlot(
              id: '${entry.key.name}_${seed.period}',
              day: entry.key,
              periodNumber: seed.period,
              subjectId: seed.subjectId!,
              roomNo: seed.room,
            );
            slots[slot.id] = slot;
          }
        }
      }
      await _timetableBox.putAll(slots);
    }
  }

  List<Subject> getAllSubjects() {
    return _subjectsBox.values.toList();
  }

  Subject? getSubject(String id) {
    return _subjectsBox.get(id);
  }

  List<TimetableSlot> getAllSlots() {
    return _timetableBox.values.toList();
  }

  List<DailyOverride> getAllOverrides() {
    return _overridesBox.values.toList();
  }

  List<AttendanceLog> getAllLogs() {
    return _logsBox.values.toList();
  }

  Future<void> markAttendance(
    String subjectId,
    AttendanceStatus status, {
    DateTime? date,
    int? periodNumber,
  }) async {
    if (status == AttendanceStatus.cancel) {
      return;
    }
    final subject = _subjectsBox.get(subjectId);
    if (subject == null) {
      return;
    }

    var total = subject.totalClasses;
    var attended = subject.attendedClasses;
    var bunked = subject.bunkedClasses;

    switch (status) {
      case AttendanceStatus.present:
        total += 1;
        attended += 1;
        break;
      case AttendanceStatus.absent:
        total += 1;
        break;
      case AttendanceStatus.bunk:
        total += 1;
        bunked += 1;
        break;
      case AttendanceStatus.cancel:
        return;
    }

    final updated = subject.copyWith(
      totalClasses: total,
      attendedClasses: attended,
      bunkedClasses: bunked,
    );
    await _subjectsBox.put(subjectId, updated);

    final log = AttendanceLog(
      id: _uuid.v4(),
      date: dateOnly(date ?? DateTime.now()),
      subjectId: subjectId,
      status: status,
      periodNumber: periodNumber ?? -1,
    );
    await _logsBox.put(log.id, log);
  }

  List<TimetableSlot> getTodayClasses(DayOfWeek today) {
    final todayDate = dateOnly(DateTime.now());
    final overrides =
        _overridesBox.values.where((o) => isSameDate(o.date, todayDate));

    final result = <TimetableSlot>[];
    for (final slot in _timetableBox.values) {
      if (slot.day != today || slot.isRecess) {
        continue;
      }
      DailyOverride? override;
      for (final item in overrides) {
        if (item.periodNumber == slot.periodNumber) {
          override = item;
        }
      }
      if (override != null) {
        result.add(slot.copyWith(subjectId: override.newSubjectId));
      } else {
        result.add(slot);
      }
    }
    result.sort((a, b) => a.periodNumber.compareTo(b.periodNumber));
    return result;
  }

  AttendanceStatus? getStatusFor(DateTime date, int periodNumber) {
    final target = dateOnly(date);
    AttendanceStatus? status;
    for (final log in _logsBox.values) {
      if (log.periodNumber == periodNumber && isSameDate(log.date, target)) {
        status = log.status;
      }
    }
    return status;
  }

  DailyOverride? getOverrideFor(DateTime date, int periodNumber) {
    final target = dateOnly(date);
    DailyOverride? found;
    for (final override in _overridesBox.values) {
      if (override.periodNumber == periodNumber &&
          isSameDate(override.date, target)) {
        found = override;
      }
    }
    return found;
  }

  Future<void> setOverride({
    required DateTime date,
    required int periodNumber,
    required String originalSubjectId,
    required String newSubjectId,
  }) async {
    final target = dateOnly(date);
    final existing = getOverrideFor(target, periodNumber);

    if (newSubjectId == originalSubjectId || newSubjectId.isEmpty) {
      if (existing != null) {
        await _overridesBox.delete(existing.id);
      }
      return;
    }

    if (existing != null) {
      final updated = DailyOverride(
        id: existing.id,
        date: target,
        periodNumber: periodNumber,
        originalSubjectId: originalSubjectId,
        newSubjectId: newSubjectId,
      );
      await _overridesBox.put(updated.id, updated);
    } else {
      final override = DailyOverride(
        id: _uuid.v4(),
        date: target,
        periodNumber: periodNumber,
        originalSubjectId: originalSubjectId,
        newSubjectId: newSubjectId,
      );
      await _overridesBox.put(override.id, override);
    }
  }

  Future<void> clearOverride(DateTime date, int periodNumber) async {
    final existing = getOverrideFor(date, periodNumber);
    if (existing != null) {
      await _overridesBox.delete(existing.id);
    }
  }

  Map<String, dynamic> calculateStats(String subjectId) {
    final subject = _subjectsBox.get(subjectId);
    final total = subject?.totalClasses ?? 0;
    final attended = subject?.attendedClasses ?? 0;
    final bunked = subject?.bunkedClasses ?? 0;
    return <String, dynamic>{
      'percentage': AttendanceMath.percentage(attended, total),
      'total': total,
      'attended': attended,
      'bunked': bunked,
      'needed75': AttendanceMath.neededToReach(attended, total),
      'canBunk75': AttendanceMath.canBunk(attended, total),
      'needed60': AttendanceMath.neededToReach(attended, total, target: 0.60),
      'canBunk60': AttendanceMath.canBunk(attended, total, target: 0.60),
    };
  }

  static DateTime dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static bool isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static DateTime nextDateFor(DayOfWeek day, {DateTime? from}) {
    final base = dateOnly(from ?? DateTime.now());
    var diff = day.weekdayNumber - base.weekday;
    if (diff < 0) {
      diff += 7;
    }
    return base.add(Duration(days: diff));
  }
}
