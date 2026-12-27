import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants.dart';
import '../../core/math_engine.dart';
import '../../core/theme/palette.dart';
import '../../data/models/enums.dart';
import '../../data/models/subject.dart';
import '../../data/services/database_service.dart';
import '../../domain/models/class_block.dart';
import '../../domain/providers/app_providers.dart';
import '../widgets/attendance_sheet.dart';
import '../widgets/extra_class_sheet.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _mark(
    WidgetRef ref,
    String subjectId,
    AttendanceStatus status,
    int period,
  ) async {
    HapticFeedback.lightImpact();
    await DatabaseService.instance.markAttendance(
      subjectId,
      status,
      periodNumber: period,
    );
    ref.read(dataVersionProvider.notifier).state++;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final blocks = ref.watch(todayBlocksProvider);
    final subjects = ref.watch(subjectsProvider);
    final day = ref.watch(todayDayProvider);
    final now = DateTime.now();

    final subjectMap = <String, Subject>{
      for (final subject in subjects) subject.id: subject,
    };

    return GlassBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
          children: <Widget>[
            _Header(now: now),
            const SizedBox(height: 18),
            _WarningsSection(subjects: subjects)
                .animate()
                .fadeIn(duration: 500.ms)
                .slideY(begin: 0.12, curve: Curves.easeOutCubic),
            const SizedBox(height: 24),
            Row(
              children: <Widget>[
                Icon(
                  Icons.calendar_today_rounded,
                  size: 18,
                  color: palette.accent,
                ),
                const SizedBox(width: 8),
                Text(
                  "Today's Schedule",
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  day?.label ?? 'Weekend',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (day == null)
              _EmptyCard(
                icon: Icons.weekend_rounded,
                message: 'No classes today. Enjoy the weekend!',
              )
            else ...<Widget>[
              if (blocks.isEmpty)
                _EmptyCard(
                  icon: day == DayOfWeek.sunday
                      ? Icons.weekend_rounded
                      : Icons.free_breakfast_rounded,
                  message: day == DayOfWeek.sunday
                      ? 'Sunday is free — add an extra class if needed.'
                      : 'No classes scheduled for today.',
                )
              else
                ...blocks.asMap().entries.map(
                  (entry) {
                    final index = entry.key;
                    final block = entry.value;
                    final subject = subjectMap[block.subjectId];
                    final status = DatabaseService.instance.getStatusForBlock(
                      block.date,
                      block.startPeriod,
                      block.endPeriod,
                    );

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Dismissible(
                        key: ValueKey<String>(
                          '${block.id}-${now.year}-${now.month}-${now.day}',
                        ),
                        direction: status == null
                            ? DismissDirection.horizontal
                            : DismissDirection.none,
                        background: _SwipeBackground(
                          color: palette.present,
                          icon: Icons.check_rounded,
                          alignment: Alignment.centerLeft,
                        ),
                        secondaryBackground: _SwipeBackground(
                          color: palette.bunk,
                          icon: Icons.beach_access_rounded,
                          alignment: Alignment.centerRight,
                        ),
                        confirmDismiss: (direction) async {
                          if (status != null) {
                            return false;
                          }
                          final resolved = direction ==
                                  DismissDirection.startToEnd
                              ? AttendanceStatus.present
                              : AttendanceStatus.bunk;
                          await _mark(
                            ref,
                            block.subjectId,
                            resolved,
                            block.startPeriod,
                          );
                          return false;
                        },
                        child: _ClassTile(
                          block: block,
                          subject: subject,
                          status: status,
                          onTap: () {
                            if (status != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${status.label} already marked for this class.',
                                  ),
                                ),
                              );
                              return;
                            }
                            showAttendanceSheet(
                              context: context,
                              block: block,
                              subjectName: subject?.name ?? 'Class',
                            );
                          },
                        ),
                      )
                          .animate(delay: (index * 60).ms)
                          .fadeIn(duration: 420.ms)
                          .slideX(begin: 0.08, curve: Curves.easeOutCubic),
                    );
                  },
                ),
              Builder(
                builder: (context) {
                  final extraPeriods =
                      DatabaseService.instance.availableExtraPeriods(
                    day,
                    now,
                  );
                  if (extraPeriods.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  final label = day == DayOfWeek.sunday
                      ? 'Add extra class on Sunday'
                      : 'Add extra class (9:00–10:00)';
                  return Padding(
                    padding: EdgeInsets.only(top: blocks.isEmpty ? 12 : 4),
                    child: GlassCard(
                      onTap: () {
                        showExtraClassSheet(
                          context: context,
                          day: day,
                          date: DatabaseService.dateOnly(now),
                          periods: extraPeriods,
                        );
                      },
                      padding: const EdgeInsets.all(16),
                      borderRadius: 20,
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: palette.accent.withOpacity(0.14),
                              border: Border.all(
                                color: palette.accent.withOpacity(0.35),
                              ),
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              color: palette.accent,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: palette.textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Counts toward subject attendance',
                                  style: TextStyle(
                                    color: palette.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: palette.textSecondary,
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 420.ms)
                        .slideY(begin: 0.08, curve: Curves.easeOutCubic),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final DateTime now;

  const _Header({required this.now});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Bunkr',
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('EEEE, d MMMM').format(now),
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 46,
          height: 46,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: <Color>[
                palette.accent.withOpacity(0.35),
                palette.accent.withOpacity(0.10),
              ],
            ),
            border: Border.all(color: palette.glassBorder),
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/app_logo.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    );
  }
}

class _WarningsSection extends StatelessWidget {
  final List<Subject> subjects;

  const _WarningsSection({required this.subjects});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final now = DateTime.now();

    final warnings = <Map<String, dynamic>>[];
    for (final subject in subjects) {
      final total = subject.totalClasses;
      if (total <= 0) continue;
      final percentage = AttendanceMath.percentage(
        subject.attendedClasses,
        total,
      );
      if (percentage < 75) {
        final needed = AttendanceMath.neededToReach(
          subject.attendedClasses,
          total,
        );
        warnings.add(<String, dynamic>{
          'subject': subject,
          'percentage': percentage,
          'needed': needed,
        });
      }
    }

    warnings.sort((a, b) {
      final pa = (a['percentage'] as double);
      final pb = (b['percentage'] as double);
      return pa.compareTo(pb);
    });

    if (warnings.isEmpty) {
      return GlassCard(
        padding: const EdgeInsets.all(20),
        glowColor: palette.safe,
        child: Row(
          children: <Widget>[
            Icon(
              Icons.check_circle_rounded,
              color: palette.safe,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'All clear',
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'No subject is below 75% as of ${DateFormat('d MMM').format(now)}.',
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return GlassCard(
      padding: const EdgeInsets.all(20),
      glowColor: palette.danger,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.warning_rounded,
                color: palette.danger,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Below 75% — attend to recover',
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${warnings.length}',
                style: TextStyle(
                  color: palette.danger,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...warnings.asMap().entries.map((entry) {
            final warning = entry.value;
            final subject = warning['subject'] as Subject;
            final percentage = warning['percentage'] as double;
            final needed = warning['needed'] as int;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                borderRadius: 16,
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: palette.danger.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: palette.danger.withOpacity(0.4),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${percentage.toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: palette.danger,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            subject.name,
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${subject.attendedClasses} / ${subject.totalClasses} attended',
                            style: TextStyle(
                              color: palette.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Attend $needed more',
                      style: TextStyle(
                        color: palette.danger,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ClassTile extends StatelessWidget {
  final ClassBlock block;
  final Subject? subject;
  final AttendanceStatus? status;
  final VoidCallback onTap;

  const _ClassTile({
    required this.block,
    required this.subject,
    required this.status,
    required this.onTap,
  });

  Color _statusColor(AttendanceStatus value, BunkrPalette palette) {
    switch (value) {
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

  IconData _typeIcon(SubjectType? type) {
    switch (type) {
      case SubjectType.lab:
        return Icons.science_rounded;
      case SubjectType.project:
        return Icons.rocket_launch_rounded;
      case SubjectType.library:
        return Icons.local_library_rounded;
      case SubjectType.sports:
        return Icons.sports_soccer_rounded;
      case SubjectType.theory:
      case null:
        return Icons.menu_book_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      child: Row(
        children: <Widget>[
          Container(
            width: 66,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: palette.accent.withOpacity(0.14),
              border: Border.all(color: palette.accent.withOpacity(0.35)),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  block.periodLabel,
                  style: TextStyle(
                    color: palette.accent,
                    fontSize: block.isMultiPeriod ? 12 : 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  block.isMultiPeriod
                      ? '${block.periodCount} hrs'
                      : AppConstants.periodStart(block.startPeriod),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      _typeIcon(subject?.type),
                      size: 14,
                      color: palette.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        subject?.name ?? 'Free',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '${block.roomNo.isEmpty ? 'Room TBA' : block.roomNo}  •  ${subject?.type.label ?? 'Free'}',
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
          if (status != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _statusColor(status!, palette).withOpacity(0.16),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: _statusColor(status!, palette).withOpacity(0.5),
                ),
              ),
              child: Text(
                status!.label,
                style: TextStyle(
                  color: _statusColor(status!, palette),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          else
            Icon(
              Icons.chevron_right_rounded,
              color: palette.textSecondary,
            ),
        ],
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  final Color color;
  final IconData icon;
  final Alignment alignment;

  const _SwipeBackground({
    required this.color,
    required this.icon,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    final isLeft = alignment == Alignment.centerLeft;
    return Container(
      padding: EdgeInsets.only(
        left: isLeft ? 24 : 0,
        right: isLeft ? 0 : 24,
      ),
      alignment: alignment,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: isLeft ? Alignment.centerLeft : Alignment.centerRight,
          end: isLeft ? Alignment.centerRight : Alignment.centerLeft,
          colors: <Color>[
            color.withOpacity(0.55),
            color.withOpacity(0.05),
          ],
        ),
      ),
      child: Icon(icon, color: context.palette.textPrimary, size: 26),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyCard({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GlassCard(
      child: Row(
        children: <Widget>[
          Icon(icon, color: palette.textSecondary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
