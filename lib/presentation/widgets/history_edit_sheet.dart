import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants.dart';
import '../../core/theme/palette.dart';
import '../../data/models/attendance_log.dart';
import '../../data/models/enums.dart';
import '../../data/services/database_service.dart';
import '../../domain/providers/app_providers.dart';
import 'status_lottie.dart';

Future<void> showHistoryEditSheet({
  required BuildContext context,
  required AttendanceLog log,
  required String subjectName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (sheetContext) {
      return _HistoryEditSheet(log: log, subjectName: subjectName);
    },
  );
}

class _HistoryEditSheet extends ConsumerWidget {
  final AttendanceLog log;
  final String subjectName;

  const _HistoryEditSheet({
    required this.log,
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

  Future<void> _changeStatus(
    BuildContext context,
    WidgetRef ref,
    AttendanceStatus status,
  ) async {
    HapticFeedback.selectionClick();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    await DatabaseService.instance.updateLogStatus(log.id, status);
    ref.read(dataVersionProvider.notifier).state++;

    if (context.mounted) {
      navigator.pop();
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text('Changed to ${status.label} for $subjectName'),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final palette = context.palette;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: palette.surface,
          title: Text(
            'Delete record?',
            style: TextStyle(color: palette.textPrimary),
          ),
          content: Text(
            'This removes the $subjectName record for ${DateFormat('d MMM yyyy').format(log.date)} and fixes the totals.',
            style: TextStyle(color: palette.textSecondary),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: palette.danger,
                foregroundColor: palette.backgroundTop,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await DatabaseService.instance.deleteLog(log.id);
    ref.read(dataVersionProvider.notifier).state++;

    if (context.mounted) {
      navigator.pop();
    }
    messenger.showSnackBar(
      const SnackBar(content: Text('Attendance record deleted')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    const statuses = <AttendanceStatus>[
      AttendanceStatus.present,
      AttendanceStatus.absent,
      AttendanceStatus.bunk,
      AttendanceStatus.cancel,
    ];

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
                  'Edit attendance',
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
                  '${DateFormat('EEE, d MMM yyyy').format(log.date)}  •  Period ${log.periodNumber}  •  ${AppConstants.periodRange(log.periodNumber)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _EditStatusButton(
                        label: statuses[0].label,
                        color: _colorFor(statuses[0], palette),
                        asset: _assetFor(statuses[0]),
                        selected: log.status == statuses[0],
                        onTap: () => _changeStatus(context, ref, statuses[0]),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _EditStatusButton(
                        label: statuses[1].label,
                        color: _colorFor(statuses[1], palette),
                        asset: _assetFor(statuses[1]),
                        selected: log.status == statuses[1],
                        onTap: () => _changeStatus(context, ref, statuses[1]),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _EditStatusButton(
                        label: statuses[2].label,
                        color: _colorFor(statuses[2], palette),
                        asset: _assetFor(statuses[2]),
                        selected: log.status == statuses[2],
                        onTap: () => _changeStatus(context, ref, statuses[2]),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _EditStatusButton(
                        label: statuses[3].label,
                        color: _colorFor(statuses[3], palette),
                        asset: _assetFor(statuses[3]),
                        selected: log.status == statuses[3],
                        onTap: () => _changeStatus(context, ref, statuses[3]),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: () => _delete(context, ref),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: palette.danger,
                  ),
                  label: Text(
                    'Delete this record',
                    style: TextStyle(color: palette.danger),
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

class _EditStatusButton extends StatelessWidget {
  final String label;
  final Color color;
  final String asset;
  final bool selected;
  final VoidCallback onTap;

  const _EditStatusButton({
    required this.label,
    required this.color,
    required this.asset,
    required this.selected,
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
            color: color.withOpacity(selected ? 0.22 : 0.10),
            border: Border.all(
              color: color.withOpacity(selected ? 1.0 : 0.40),
              width: selected ? 2 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                StatusLottie(asset: asset, color: color, size: 52),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (selected) ...<Widget>[
                      Icon(Icons.check_circle_rounded, size: 14, color: color),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
