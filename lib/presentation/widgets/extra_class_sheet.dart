import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/theme/palette.dart';
import '../../data/models/enums.dart';
import '../../data/models/subject.dart';
import '../../data/services/database_service.dart';
import '../../domain/providers/app_providers.dart';

Future<void> showExtraClassSheet({
  required BuildContext context,
  required DayOfWeek day,
  required DateTime date,
  required List<int> periods,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (sheetContext) {
      return _ExtraClassSheet(day: day, date: date, periods: periods);
    },
  );
}

class _ExtraClassSheet extends ConsumerStatefulWidget {
  final DayOfWeek day;
  final DateTime date;
  final List<int> periods;

  const _ExtraClassSheet({
    required this.day,
    required this.date,
    required this.periods,
  });

  @override
  ConsumerState<_ExtraClassSheet> createState() => _ExtraClassSheetState();
}

class _ExtraClassSheetState extends ConsumerState<_ExtraClassSheet> {
  late String _subjectId;
  late int _period;

  @override
  void initState() {
    super.initState();
    final subjects = DatabaseService.instance.getAllSubjects();
    _subjectId = subjects.isNotEmpty ? subjects.first.id : '';
    _period = widget.periods.isNotEmpty ? widget.periods.first : 0;
  }

  Future<void> _save() async {
    if (_subjectId.isEmpty) {
      return;
    }
    HapticFeedback.selectionClick();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    await DatabaseService.instance.addExtraClass(
      date: widget.date,
      day: widget.day,
      periodNumber: _period,
      subjectId: _subjectId,
    );
    ref.read(dataVersionProvider.notifier).state++;

    if (mounted) {
      navigator.pop();
      final name = DatabaseService.instance.getSubject(_subjectId)?.name;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Extra class added: ${name ?? 'Subject'} • ${AppConstants.periodRange(_period)}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final subjects = ref.watch(subjectsProvider);
    final lockPeriod = widget.periods.length == 1;
    final effectiveSubjectId = subjects.any((s) => s.id == _subjectId)
        ? _subjectId
        : (subjects.isNotEmpty ? subjects.first.id : null);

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
                  'Add extra class',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.day == DayOfWeek.sunday
                      ? 'Sunday slot — pick subject and time'
                      : 'Free 9:00–10:00 slot — pick a subject',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  value: effectiveSubjectId,
                  isExpanded: true,
                  dropdownColor: palette.surface,
                  decoration: InputDecoration(
                    labelText: 'Subject name',
                    labelStyle: TextStyle(color: palette.textSecondary),
                    filled: true,
                    fillColor: palette.glassFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: palette.glassBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: palette.glassBorder),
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
                      setState(() => _subjectId = value);
                    }
                  },
                ),
                const SizedBox(height: 14),
                if (lockPeriod)
                  InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Time',
                      labelStyle: TextStyle(color: palette.textSecondary),
                      filled: true,
                      fillColor: palette.glassFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: palette.glassBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: palette.glassBorder),
                      ),
                    ),
                    child: Text(
                      AppConstants.periodRange(_period),
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  DropdownButtonFormField<int>(
                    value: widget.periods.contains(_period) ? _period : null,
                    isExpanded: true,
                    dropdownColor: palette.surface,
                    decoration: InputDecoration(
                      labelText: 'Time',
                      labelStyle: TextStyle(color: palette.textSecondary),
                      filled: true,
                      fillColor: palette.glassFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: palette.glassBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: palette.glassBorder),
                      ),
                    ),
                    items: widget.periods.map((period) {
                      return DropdownMenuItem<int>(
                        value: period,
                        child: Text(
                          'P$period  •  ${AppConstants.periodRange(period)}',
                          style: TextStyle(color: palette.textPrimary),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _period = value);
                      }
                    },
                  ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: effectiveSubjectId == null
                      ? null
                      : () {
                          _subjectId = effectiveSubjectId;
                          _save();
                        },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add class'),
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
    ).animate().slideY(begin: 0.2, curve: Curves.easeOutCubic).fadeIn();
  }
}
