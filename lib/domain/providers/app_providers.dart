import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/math_engine.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/attendance_log.dart';
import '../../data/models/daily_override.dart';
import '../../data/models/enums.dart';
import '../../data/models/subject.dart';
import '../../data/models/timetable_slot.dart';
import '../../data/services/database_service.dart';
import '../models/class_block.dart';
import '../models/history_entry.dart';

final Provider<DatabaseService> databaseServiceProvider =
    Provider<DatabaseService>((ref) => DatabaseService.instance);

final StateProvider<int> dataVersionProvider =
    StateProvider<int>((ref) => 0);

final Provider<List<Subject>> subjectsProvider = Provider<List<Subject>>((ref) {
  ref.watch(dataVersionProvider);
  return DatabaseService.instance.getAllSubjects();
});

final Provider<List<TimetableSlot>> timetableProvider =
    Provider<List<TimetableSlot>>((ref) {
  ref.watch(dataVersionProvider);
  return DatabaseService.instance.getAllSlots();
});

final Provider<List<DailyOverride>> overridesProvider =
    Provider<List<DailyOverride>>((ref) {
  ref.watch(dataVersionProvider);
  return DatabaseService.instance.getAllOverrides();
});

final Provider<List<AttendanceLog>> attendanceLogsProvider =
    Provider<List<AttendanceLog>>((ref) {
  ref.watch(dataVersionProvider);
  final logs = DatabaseService.instance.getAllLogs();
  logs.sort((a, b) {
    final byDate = b.date.compareTo(a.date);
    if (byDate != 0) {
      return byDate;
    }
    return b.periodNumber.compareTo(a.periodNumber);
  });
  return logs;
});

/// All timetable classes from semester start through today (marked + unmarked).
final Provider<List<HistoryDay>> historyTimelineProvider =
    Provider<List<HistoryDay>>((ref) {
  ref.watch(dataVersionProvider);
  return DatabaseService.instance.getHistoryTimeline();
});

final subjectByIdProvider = Provider.family<Subject?, String>((ref, id) {
  final subjects = ref.watch(subjectsProvider);
  for (final subject in subjects) {
    if (subject.id == id) {
      return subject;
    }
  }
  return null;
});

final Provider<DayOfWeek?> todayDayProvider = Provider<DayOfWeek?>((ref) {
  final weekday = DateTime.now().weekday;
  if (weekday >= DateTime.monday && weekday <= DateTime.sunday) {
    return DayOfWeek.values[weekday - 1];
  }
  return null;
});

final Provider<List<TimetableSlot>> todayClassesProvider =
    Provider<List<TimetableSlot>>((ref) {
  ref.watch(dataVersionProvider);
  final day = ref.watch(todayDayProvider);
  if (day == null) {
    return const <TimetableSlot>[];
  }
  return DatabaseService.instance.getTodayClasses(day);
});

final Provider<List<ClassBlock>> todayBlocksProvider =
    Provider<List<ClassBlock>>((ref) {
  ref.watch(dataVersionProvider);
  final day = ref.watch(todayDayProvider);
  if (day == null) {
    return const <ClassBlock>[];
  }
  return DatabaseService.instance.getTodayBlocks(day);
});

final todayStatusProvider = Provider.family<AttendanceStatus?, int>((ref, period) {
  ref.watch(dataVersionProvider);
  return DatabaseService.instance.getStatusFor(DateTime.now(), period);
});

final subjectStatsProvider =
    Provider.family<Map<String, dynamic>, String>((ref, subjectId) {
  ref.watch(dataVersionProvider);
  return DatabaseService.instance.calculateStats(subjectId);
});

final Provider<Map<String, dynamic>> overallStatsProvider =
    Provider<Map<String, dynamic>>((ref) {
  final subjects = ref.watch(subjectsProvider);
  var total = 0;
  var attended = 0;
  var bunked = 0;
  for (final subject in subjects) {
    total += subject.totalClasses;
    attended += subject.attendedClasses;
    bunked += subject.bunkedClasses;
  }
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
});

final Provider<Color> accentColorProvider = Provider<Color>((ref) {
  final stats = ref.watch(overallStatsProvider);
  final percentage = (stats['percentage'] as double?) ?? 0;
  if (percentage > 85) {
    return AppColors.safe;
  }
  if (percentage >= 75) {
    return AppColors.warning;
  }
  return AppColors.danger;
});
