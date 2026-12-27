import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/theme/palette.dart';
import '../../data/models/enums.dart';
import '../../data/models/subject.dart';
import '../../data/services/database_service.dart';
import '../../domain/models/class_block.dart';
import '../../domain/providers/app_providers.dart';
import 'status_lottie.dart';

Future<void> showAttendanceSheet({
  required BuildContext context,
  required ClassBlock block,
  required String subjectName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (sheetContext) {
      return _AttendanceSheet(block: block, subjectName: subjectName);
    },
  );
}

class _AttendanceSheet extends ConsumerWidget {
  final ClassBlock block;
  final String subjectName;

  const _AttendanceSheet({
    required this.block,
    required this.subjectName,
  });

  Color _colorFor(AttendanceStatus status, BunkrPalette palette) {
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

  String _assetFor(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return 'assets/lottie/present.json';
      case AttendanceStatus.absent:
        return 'assets/lottie/absent.json';
      case AttendanceStatus.bunk:
        return 'assets/lottie/bunk.json';
      case AttendanceStatus.cancel:
      case AttendanceStatus.holiday:
        return 'assets/lottie/cancel.json';
    }
  }

  Future<void> _submit(
    BuildContext context,
    WidgetRef ref,
    AttendanceStatus status,
  ) async {
    HapticFeedback.selectionClick();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (status == AttendanceStatus.holiday) {
      await DatabaseService.instance.markHolidayForDay(block.day, block.date);
    } else {
      await DatabaseService.instance.markAttendance(
        block.subjectId,
        status,
        date: block.date,
        periodNumber: block.startPeriod,
      );
    }
    ref.read(dataVersionProvider.notifier).state++;

    if (context.mounted) {
      navigator.pop();
    }

    if (context.mounted) {
      if (status == AttendanceStatus.cancel) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Class cancelled. No attendance change.'),
          ),
        );
      } else if (status == AttendanceStatus.holiday) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Holiday marked. All classes today cancelled.'),
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text('${status.label} marked for $subjectName'),
          ),
        );
      }
    }
  }

  Future<void> _openChangeClass(BuildContext context, WidgetRef ref) async {
    HapticFeedback.selectionClick();
    final subjects = ref.read(subjectsProvider);
    if (subjects.isEmpty) {
      return;
    }

    final palette = context.palette;
    var selectedId = block.subjectId;
    if (selectedId.isEmpty ||
        !subjects.any((subject) => subject.id == selectedId)) {
      selectedId = subjects.first.id;
    }

    final chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setLocal) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(30)),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      palette.surface,
                      palette.backgroundBottom,
                    ],
                  ),
                  border: Border(
                    top: BorderSide(color: palette.glassBorder),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Center(
                          child: Container(
                            width: 44,
                            height: 5,
                            decoration: BoxDecoration(
                              color: palette.glassBorder,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Change class',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Attendance will count toward the new subject.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 18),
                        DropdownButtonFormField<String>(
                          value: selectedId,
                          isExpanded: true,
                          dropdownColor: palette.surface,
                          decoration: InputDecoration(
                            labelText: 'Subject',
                            labelStyle:
                                TextStyle(color: palette.textSecondary),
                            filled: true,
                            fillColor: palette.glassFill,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide:
                                  BorderSide(color: palette.glassBorder),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide:
                                  BorderSide(color: palette.glassBorder),
                            ),
                          ),
                          items: subjects.map((Subject subject) {
                            return DropdownMenuItem<String>(
                              value: subject.id,
                              child: Text(
                                subject.name,
                                style: TextStyle(color: palette.textPrimary),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setLocal(() => selectedId = value);
                            }
                          },
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.of(sheetContext).pop(selectedId);
                          },
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Save'),
                          style: FilledButton.styleFrom(
                            backgroundColor: palette.accent,
                            foregroundColor: palette.backgroundTop,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (chosen == null || !context.mounted) {
      return;
    }

    await DatabaseService.instance.changeClassForBlock(
      date: block.date,
      day: block.day,
      block: block,
      newSubjectId: chosen,
    );
    ref.read(dataVersionProvider.notifier).state++;

    if (context.mounted) {
      Navigator.of(context).pop();
      String name = 'selected subject';
      for (final subject in subjects) {
        if (subject.id == chosen) {
          name = subject.name;
          break;
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Class changed to $name')),
      );
    }
  }

  Widget _statusPair(
    BuildContext context,
    WidgetRef ref,
    BunkrPalette palette,
    AttendanceStatus left,
    AttendanceStatus right,
  ) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _StatusButton(
            status: left,
            label: left.label,
            color: _colorFor(left, palette),
            asset: _assetFor(left),
            onTap: () => _submit(context, ref, left),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatusButton(
            status: right,
            label: right.label,
            color: _colorFor(right, palette),
            asset: _assetFor(right),
            onTap: () => _submit(context, ref, right),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              palette.surface,
              palette.backgroundBottom,
            ],
          ),
          border: Border(
            top: BorderSide(color: palette.glassBorder),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: palette.glassBorder,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Mark attendance',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subjectName,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.accent,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${block.periodLabel}  •  ${AppConstants.blockRange(block.startPeriod, block.endPeriod)}  •  ${block.roomNo}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 20),
                _statusPair(
                  context,
                  ref,
                  palette,
                  AttendanceStatus.present,
                  AttendanceStatus.bunk,
                ),
                const SizedBox(height: 12),
                _statusPair(
                  context,
                  ref,
                  palette,
                  AttendanceStatus.absent,
                  AttendanceStatus.cancel,
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _StatusButton(
                        status: AttendanceStatus.holiday,
                        label: AttendanceStatus.holiday.label,
                        color: _colorFor(AttendanceStatus.holiday, palette),
                        asset: _assetFor(AttendanceStatus.holiday),
                        onTap: () => _submit(
                          context,
                          ref,
                          AttendanceStatus.holiday,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionButton(
                        label: 'Change Class',
                        color: palette.accent,
                        icon: Icons.swap_horiz_rounded,
                        onTap: () => _openChangeClass(context, ref),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Holiday cancels every class today. Cancel only affects this class.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().slideY(begin: 0.2, curve: Curves.easeOutCubic).fadeIn();
  }
}

class _StatusButton extends StatelessWidget {
  final AttendanceStatus status;
  final String label;
  final Color color;
  final String asset;
  final VoidCallback onTap;

  const _StatusButton({
    required this.status,
    required this.label,
    required this.color,
    required this.asset,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: color.withOpacity(0.12),
            border: Border.all(color: color.withOpacity(0.45)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                StatusLottie(asset: asset, color: color, size: 52),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .scale(begin: const Offset(0.92, 0.92), curve: Curves.easeOutBack);
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: color.withOpacity(0.12),
            border: Border.all(color: color.withOpacity(0.45)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, color: color, size: 40),
                const SizedBox(height: 12),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .scale(begin: const Offset(0.92, 0.92), curve: Curves.easeOutBack);
  }
}
