import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants.dart';
import '../../core/math_engine.dart';
import '../../domain/models/class_block.dart';
import '../../domain/models/history_entry.dart';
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

  int _totalContribution(AttendanceStatus status) {
    return status.affectsTotals ? 1 : 0;
  }

  int _attendedContribution(AttendanceStatus status) {
    return status == AttendanceStatus.present ? 1 : 0;
  }

  int _bunkContribution(AttendanceStatus status) {
    return status == AttendanceStatus.bunk ? 1 : 0;
  }

  Future<void> updateLogStatus(
    String logId,
    AttendanceStatus newStatus,
  ) async {
    final log = _logsBox.get(logId);
    if (log == null || log.status == newStatus) {
      return;
    }
    final subject = _subjectsBox.get(log.subjectId);
    if (subject != null) {
      final total = subject.totalClasses -
          _totalContribution(log.status) +
          _totalContribution(newStatus);
      final attended = subject.attendedClasses -
          _attendedContribution(log.status) +
          _attendedContribution(newStatus);
      final bunked = subject.bunkedClasses -
          _bunkContribution(log.status) +
          _bunkContribution(newStatus);

      await _subjectsBox.put(
        subject.id,
        subject.copyWith(
          totalClasses: total < 0 ? 0 : total,
          attendedClasses: attended < 0 ? 0 : attended,
          bunkedClasses: bunked < 0 ? 0 : bunked,
        ),
      );
    }
    await _logsBox.put(
      log.id,
      AttendanceLog(
        id: log.id,
        date: log.date,
        subjectId: log.subjectId,
        status: newStatus,
        periodNumber: log.periodNumber,
      ),
    );
  }

  Future<void> deleteLog(String logId) async {
    final log = _logsBox.get(logId);
    if (log == null) {
      return;
    }
    final subject = _subjectsBox.get(log.subjectId);
    if (subject != null) {
      final total = subject.totalClasses - _totalContribution(log.status);
      final attended =
          subject.attendedClasses - _attendedContribution(log.status);
      final bunked = subject.bunkedClasses - _bunkContribution(log.status);

      await _subjectsBox.put(
        subject.id,
        subject.copyWith(
          totalClasses: total < 0 ? 0 : total,
          attendedClasses: attended < 0 ? 0 : attended,
          bunkedClasses: bunked < 0 ? 0 : bunked,
        ),
      );
    }
    await _logsBox.delete(log.id);
  }

  Future<void> markAttendance(
    String subjectId,
    AttendanceStatus status, {
    DateTime? date,
    int? periodNumber,
  }) async {
    final subject = _subjectsBox.get(subjectId);
    if (subject == null) {
      return;
    }

    var total = subject.totalClasses;
    var attended = subject.attendedClasses;
    var bunked = subject.bunkedClasses;

    bool updateTotals = true;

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
      case AttendanceStatus.holiday:
        updateTotals = false;
        break;
    }

    if (updateTotals) {
      final updated = subject.copyWith(
        totalClasses: total,
        attendedClasses: attended,
        bunkedClasses: bunked,
      );
      await _subjectsBox.put(subjectId, updated);
    }

    final log = AttendanceLog(
      id: _uuid.v4(),
      date: dateOnly(date ?? DateTime.now()),
      subjectId: subjectId,
      status: status,
      periodNumber: periodNumber ?? -1,
    );
    await _logsBox.put(log.id, log);
  }

  List<TimetableSlot> _rawSlotsForDay(DayOfWeek day) {
    final result = <TimetableSlot>[
      for (final slot in _timetableBox.values)
        if (slot.day == day) slot,
    ]..sort((a, b) => a.periodNumber.compareTo(b.periodNumber));
    return result;
  }

  List<TimetableSlot> getSlotsForDay(DayOfWeek day, DateTime date) {
    final target = dateOnly(date);
    final overrides =
        _overridesBox.values.where((o) => isSameDate(o.date, target));

    final result = <TimetableSlot>[];
    for (final slot in _rawSlotsForDay(day)) {
      if (slot.isRecess) {
        result.add(slot);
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
    return result;
  }

  List<TimetableSlot> getTodayClasses(DayOfWeek today) {
    return getSlotsForDay(today, DateTime.now())
        .where((slot) => !slot.isRecess)
        .toList();
  }

  List<ClassBlock> getBlocksForDay(DayOfWeek day, DateTime date) {
    final target = dateOnly(date);
    final subjects = <String, Subject>{
      for (final subject in _subjectsBox.values) subject.id: subject,
    };
    final rawSlots = _rawSlotsForDay(day);
    final blocks = ClassBlockBuilder.build(
      slots: rawSlots,
      date: target,
      subjects: subjects,
    );
    final overrides = _overridesBox.values
        .where((override) => isSameDate(override.date, target))
        .toList();

    final result = blocks.map((block) {
      if (block.isRecess) {
        return block;
      }
      DailyOverride? override;
      for (final item in overrides) {
        if (item.periodNumber >= block.startPeriod &&
            item.periodNumber <= block.endPeriod) {
          override = item;
        }
      }
      return override == null
          ? block
          : block.copyWith(subjectId: override.newSubjectId);
    }).toList();

    final coveredPeriods = <int>{};
    for (final block in result) {
      for (var period = block.startPeriod;
          period <= block.endPeriod;
          period++) {
        coveredPeriods.add(period);
      }
    }
    for (final slot in rawSlots) {
      if (slot.isRecess) {
        coveredPeriods.add(slot.periodNumber);
      }
    }

    for (final override in overrides) {
      if (override.newSubjectId.isEmpty) {
        continue;
      }
      if (coveredPeriods.contains(override.periodNumber)) {
        continue;
      }
      result.add(
        ClassBlock(
          id: 'extra_${day.name}_${override.periodNumber}',
          day: day,
          startPeriod: override.periodNumber,
          endPeriod: override.periodNumber,
          subjectId: override.newSubjectId,
          roomNo: 'EXTRA',
          date: target,
        ),
      );
      coveredPeriods.add(override.periodNumber);
    }

    result.sort((a, b) => a.startPeriod.compareTo(b.startPeriod));
    return result;
  }

  /// True when the master timetable has no class at [period] for [day]
  /// (e.g. Wed/Thu/Fri period 0, or any Sunday period).
  bool isMasterPeriodEmpty(DayOfWeek day, int period) {
    final schedule = TimetableSeed.schedule[day];
    if (schedule == null) {
      return true;
    }
    for (final seed in schedule) {
      if (seed.period == period) {
        return seed.subjectId == null && !seed.isRecess;
      }
    }
    return true;
  }

  bool canAddExtraClass(DayOfWeek day, DateTime date, int period) {
    if (!isMasterPeriodEmpty(day, period)) {
      return false;
    }
    return getOverrideFor(date, period) == null;
  }

  /// Free 9–10 slots (period 0) plus every Sunday period.
  List<int> availableExtraPeriods(DayOfWeek day, DateTime date) {
    if (day == DayOfWeek.sunday) {
      return <int>[
        for (var period = 0; period < AppConstants.periodStarts.length; period++)
          if (canAddExtraClass(day, date, period)) period,
      ];
    }
    if (canAddExtraClass(day, date, 0)) {
      return const <int>[0];
    }
    return const <int>[];
  }

  String masterSubjectIdFor(DayOfWeek day, int period) {
    for (final slot in _rawSlotsForDay(day)) {
      if (slot.periodNumber == period && !slot.isRecess) {
        return slot.subjectId;
      }
    }
    return '';
  }

  AttendanceLog? getLogForBlock(
    DateTime date,
    int startPeriod,
    int endPeriod,
  ) {
    final target = dateOnly(date);
    AttendanceLog? found;
    for (final log in _logsBox.values) {
      if (isSameDate(log.date, target) &&
          log.periodNumber >= startPeriod &&
          log.periodNumber <= endPeriod) {
        found = log;
      }
    }
    return found;
  }

  /// Marks every class on [date] as holiday (no attendance impact).
  Future<void> markHolidayForDay(DayOfWeek day, DateTime date) async {
    final target = dateOnly(date);
    final blocks = getBlocksForDay(day, target)
        .where((block) => !block.isRecess && block.subjectId.isNotEmpty)
        .toList();

    for (final block in blocks) {
      final existing = getLogForBlock(
        target,
        block.startPeriod,
        block.endPeriod,
      );
      if (existing == null) {
        await markAttendance(
          block.subjectId,
          AttendanceStatus.holiday,
          date: target,
          periodNumber: block.startPeriod,
        );
      } else if (existing.status != AttendanceStatus.holiday) {
        await updateLogStatus(existing.id, AttendanceStatus.holiday);
      }
    }
  }

  Future<void> addExtraClass({
    required DateTime date,
    required DayOfWeek day,
    required int periodNumber,
    required String subjectId,
  }) async {
    if (subjectId.isEmpty ||
        !canAddExtraClass(day, date, periodNumber)) {
      return;
    }
    await setOverride(
      date: date,
      periodNumber: periodNumber,
      originalSubjectId: '',
      newSubjectId: subjectId,
    );
  }

  Future<void> changeClassForBlock({
    required DateTime date,
    required DayOfWeek day,
    required ClassBlock block,
    required String newSubjectId,
  }) async {
    for (var period = block.startPeriod; period <= block.endPeriod; period++) {
      final original = masterSubjectIdFor(day, period);
      await setOverride(
        date: date,
        periodNumber: period,
        originalSubjectId: original,
        newSubjectId: newSubjectId,
      );
    }
  }

  List<ClassBlock> getTodayBlocks(DayOfWeek today) {
    return getBlocksForDay(today, DateTime.now())
        .where((block) => !block.isRecess)
        .toList();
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

  AttendanceStatus? getStatusForBlock(
    DateTime date,
    int startPeriod,
    int endPeriod,
  ) {
    final target = dateOnly(date);
    AttendanceStatus? status;
    for (final log in _logsBox.values) {
      if (isSameDate(log.date, target) &&
          log.periodNumber >= startPeriod &&
          log.periodNumber <= endPeriod) {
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

  /// Every scheduled class from [from] through [to], newest first.
  /// Includes unmarked slots so past days can be backfilled.
  List<HistoryDay> getHistoryTimeline({
    DateTime? from,
    DateTime? to,
  }) {
    final start = dateOnly(from ?? AppConstants.semesterStart);
    final end = dateOnly(to ?? DateTime.now());
    if (end.isBefore(start)) {
      return const <HistoryDay>[];
    }

    final days = <HistoryDay>[];
    for (var cursor = end;
        !cursor.isBefore(start);
        cursor = cursor.subtract(const Duration(days: 1))) {
      final day = DayOfWeek.values[cursor.weekday - 1];
      final blocks = getBlocksForDay(day, cursor)
          .where((block) => !block.isRecess && block.subjectId.isNotEmpty)
          .toList();
      if (blocks.isEmpty) {
        continue;
      }

      final entries = <HistoryEntry>[
        for (final block in blocks)
          HistoryEntry(
            block: block,
            log: getLogForBlock(
              cursor,
              block.startPeriod,
              block.endPeriod,
            ),
          ),
      ];
      days.add(HistoryDay(date: cursor, entries: entries));
    }
    return days;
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
