import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants.dart';
import '../../core/theme/palette.dart';
import '../../data/models/enums.dart';
import '../../data/models/subject.dart';
import '../../domain/models/history_entry.dart';
import '../../domain/providers/app_providers.dart';
import '../widgets/attendance_sheet.dart';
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
    final timeline = ref.watch(historyTimelineProvider);
    final subjects = ref.watch(subjectsProvider);

    final subjectMap = <String, Subject>{
      for (final subject in subjects) subject.id: subject,
    };

    final unmarkedTotal = timeline.fold<int>(
      0,
      (sum, day) => sum + day.unmarkedCount,
    );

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
              'All classes since ${DateFormat('d MMM yyyy').format(AppConstants.semesterStart)}. Tap unmarked ones to fill them in.',
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 12,
              ),
            ),
            if (unmarkedTotal > 0) ...<Widget>[
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.all(14),
                glowColor: palette.warning,
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.edit_calendar_rounded,
                      color: palette.warning,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '$unmarkedTotal unmarked ${unmarkedTotal == 1 ? 'class' : 'classes'} — tap to backfill from your old records.',
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            if (timeline.isEmpty)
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
                        'No scheduled classes in this date range yet.',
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
              ...timeline.map((HistoryDay day) {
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
                          Expanded(
                            child: Text(
                              _dateLabel(day.date),
                              style: TextStyle(
                                color: palette.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            day.unmarkedCount > 0
                                ? '${day.markedCount}/${day.entries.length} marked'
                                : '${day.entries.length} ${day.entries.length == 1 ? 'class' : 'classes'}',
                            style: TextStyle(
                              color: day.unmarkedCount > 0
                                  ? palette.warning
                                  : palette.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...day.entries.asMap().entries.map((entry) {
                        final index = entry.key;
                        final item = entry.value;
                        final subject = subjectMap[item.block.subjectId];
                        final log = item.log;
                        final color = log != null
                            ? _statusColor(log.status, palette)
                            : palette.textSecondary;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            padding: const EdgeInsets.all(14),
                            borderRadius: 18,
                            glowColor: log != null ? color : null,
                            onTap: () {
                              if (log != null) {
                                showHistoryEditSheet(
                                  context: context,
                                  log: log,
                                  subjectName: subject?.name ?? 'Class',
                                );
                              } else {
                                showAttendanceSheet(
                                  context: context,
                                  block: item.block,
                                  subjectName: subject?.name ?? 'Class',
                                );
                              }
                            },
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
                                        item.block.periodLabel,
                                        style: TextStyle(
                                          color: color,
                                          fontSize:
                                              item.block.isMultiPeriod ? 12 : 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.block.isMultiPeriod
                                            ? '${item.block.periodCount} hrs'
                                            : AppConstants.periodStart(
                                                item.block.startPeriod,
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
                                        '${subject?.type.label ?? 'Class'}  •  ${AppConstants.blockRange(item.block.startPeriod, item.block.endPeriod)}',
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
                                    log != null
                                        ? log.status.label
                                        : 'Not marked',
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
                            .animate(delay: (index * 40).ms)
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
