import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants.dart';
import '../../core/theme/palette.dart';
import '../../data/models/attendance_log.dart';
import '../../data/models/enums.dart';
import '../../data/models/subject.dart';
import '../../domain/providers/app_providers.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_card.dart';
import '../widgets/history_edit_sheet.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Color _statusColor(AttendanceStatus status, BunkrPalette palette) {
    switch (status) {
      case AttendanceStatus.present:
        return palette.present;
      case AttendanceStatus.absent:
        return palette.absent;
      case AttendanceStatus.bunk:
        return palette.bunk;
      case AttendanceStatus.cancel:
        return palette.cancel;
      case AttendanceStatus.holiday:
        return palette.holiday;
    }
  }

  String _dateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) {
      return 'Today';
    }
    if (diff == 1) {
      return 'Yesterday';
    }
    return DateFormat('EEEE, d MMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final logs = ref.watch(attendanceLogsProvider);
    final subjects = ref.watch(subjectsProvider);

    final subjectMap = <String, Subject>{
      for (final subject in subjects) subject.id: subject,
    };

    final groups = <DateTime, List<AttendanceLog>>{};
    for (final log in logs) {
      final key = DateTime(log.date.year, log.date.month, log.date.day);
      groups.putIfAbsent(key, () => <AttendanceLog>[]).add(log);
    }
    final dates = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    return GlassBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
          children: <Widget>[
            Text(
              'History',
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap any previous class to change its status or delete it.',
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),
            if (logs.isEmpty)
              GlassCard(
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.history_rounded,
                      color: palette.textSecondary,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No attendance history yet. Mark your first class from the Dashboard.',
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...dates.map((date) {
                final dayLogs = groups[date]!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: palette.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _dateLabel(date),
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${dayLogs.length} ${dayLogs.length == 1 ? 'class' : 'classes'}',
                            style: TextStyle(
                              color: palette.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...dayLogs.asMap().entries.map((entry) {
                        final log = entry.value;
                        final subject = subjectMap[log.subjectId];
                        final color = _statusColor(log.status, palette);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            padding: const EdgeInsets.all(14),
                            borderRadius: 18,
                            glowColor: color,
                            onTap: () => showHistoryEditSheet(
                              context: context,
                              log: log,
                              subjectName: subject?.name ?? 'Class',
                            ),
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 58,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: color.withOpacity(0.14),
                                    border: Border.all(
                                      color: color.withOpacity(0.35),
                                    ),
                                  ),
                                  child: Column(
                                    children: <Widget>[
                                      Text(
                                        'P${log.periodNumber}',
                                        style: TextStyle(
                                          color: color,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        AppConstants.periodStart(
                                          log.periodNumber,
                                        ),
                                        style: TextStyle(
                                          color: palette.textSecondary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        subject?.name ?? 'Unknown subject',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: palette.textPrimary,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${subject?.type.label ?? 'Class'}  •  ${AppConstants.periodRange(log.periodNumber)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: palette.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.16),
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(
                                      color: color.withOpacity(0.5),
                                    ),
                                  ),
                                  child: Text(
                                    log.status.label,
                                    style: TextStyle(
                                      color: color,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                            .animate(delay: (entry.key * 40).ms)
                            .fadeIn(duration: 300.ms)
                            .slideX(begin: 0.04);
                      }),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
