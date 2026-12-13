import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/theme/palette.dart';
import '../../data/models/enums.dart';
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

    if (status != AttendanceStatus.cancel) {
      await DatabaseService.instance.markAttendance(
        block.subjectId,
        status,
        periodNumber: block.startPeriod,
      );
      ref.read(dataVersionProvider.notifier).state++;
    }

    if (context.mounted) {
      navigator.pop();
    }

    if (status == AttendanceStatus.cancel) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Class cancelled. No attendance change.'),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final statuses = AttendanceStatus.values;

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
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _StatusButton(
                        status: statuses[0],
                        label: statuses[0].label,
                        color: _colorFor(statuses[0], palette),
                        asset: _assetFor(statuses[0]),
                        onTap: () => _submit(context, ref, statuses[0]),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatusButton(
                        status: statuses[1],
                        label: statuses[1].label,
                        color: _colorFor(statuses[1], palette),
                        asset: _assetFor(statuses[1]),
                        onTap: () => _submit(context, ref, statuses[1]),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _StatusButton(
                        status: statuses[2],
                        label: statuses[2].label,
                        color: _colorFor(statuses[2], palette),
                        asset: _assetFor(statuses[2]),
                        onTap: () => _submit(context, ref, statuses[2]),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatusButton(
                        status: statuses[3],
                        label: statuses[3].label,
                        color: _colorFor(statuses[3], palette),
                        asset: _assetFor(statuses[3]),
                        onTap: () => _submit(context, ref, statuses[3]),
                      ),
                    ),
                  ],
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
