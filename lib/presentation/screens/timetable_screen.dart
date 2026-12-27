import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants.dart';
import '../../core/theme/palette.dart';
import '../../data/models/enums.dart';
import '../../data/models/subject.dart';
import '../../data/models/timetable_slot.dart';
import '../../data/services/database_service.dart';
import '../../domain/models/class_block.dart';
import '../../domain/providers/app_providers.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_card.dart';

class TimetableScreen extends ConsumerStatefulWidget {
  const TimetableScreen({super.key});

  @override
  ConsumerState<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends ConsumerState<TimetableScreen> {
  late DayOfWeek _selected;

  @override
  void initState() {
    super.initState();
    final weekday = DateTime.now().weekday;
    if (weekday >= DateTime.monday && weekday <= DateTime.friday) {
      _selected = DayOfWeek.values[weekday - 1];
    } else {
      _selected = DayOfWeek.monday;
    }
  }

  Future<void> _openOverride({
    required ClassBlock block,
    required DayOfWeek day,
    required List<Subject> subjects,
    required String currentSubjectId,
    required Map<int, String> originalSubjectIds,
  }) async {
    final palette = context.palette;
    final date = DatabaseService.nextDateFor(day);
    var selectedId = currentSubjectId;

    List<int> periods() => <int>[
          for (var period = block.startPeriod;
              period <= block.endPeriod;
              period++)
            period,
        ];

    await showModalBottomSheet<void>(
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
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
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
                          'Change subject',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${DateFormat('EEE, d MMM').format(date)}  •  ${block.periodLabel}${block.isMultiPeriod ? ' (${block.periodCount} hrs)' : ''} for ${DateFormat('EEEE').format(date)} only',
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
                          items: subjects.map((subject) {
                            return DropdownMenuItem<String>(
                              value: subject.id,
                              child: Text(
                                subject.name,
                                style: TextStyle(
                                  color: palette.textPrimary,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setLocal(() => selectedId = value);
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'This only changes ${DateFormat('EEEE').format(date)}. The master timetable stays intact.',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  for (final period in periods()) {
                                    await DatabaseService.instance.clearOverride(
                                      date,
                                      period,
                                    );
                                  }
                                  ref
                                      .read(dataVersionProvider.notifier)
                                      .state++;
                                  if (sheetContext.mounted) {
                                    Navigator.of(sheetContext).pop();
                                  }
                                },
                                icon: const Icon(Icons.restart_alt_rounded),
                                label: const Text('Reset'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: palette.textSecondary,
                                  side: BorderSide(color: palette.glassBorder),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () async {
                                  for (final period in periods()) {
                                    await DatabaseService.instance.setOverride(
                                      date: date,
                                      periodNumber: period,
                                      originalSubjectId:
                                          originalSubjectIds[period] ??
                                              block.subjectId,
                                      newSubjectId: selectedId,
                                    );
                                  }
                                  ref
                                      .read(dataVersionProvider.notifier)
                                      .state++;
                                  if (sheetContext.mounted) {
                                    Navigator.of(sheetContext).pop();
                                  }
                                },
                                icon: const Icon(Icons.check_rounded),
                                label: const Text('Save'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: palette.accent,
                                  foregroundColor: palette.backgroundTop,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                ),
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
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final slots = ref.watch(timetableProvider);
    final subjects = ref.watch(subjectsProvider);
    final overrides = ref.watch(overridesProvider);

    final subjectMap = <String, Subject>{
      for (final subject in subjects) subject.id: subject,
    };

    final day = _selected;
    final date = DatabaseService.nextDateFor(day);
    final daySlots = <TimetableSlot>[
      for (final slot in slots)
        if (slot.day == day) slot,
    ]..sort((a, b) => a.periodNumber.compareTo(b.periodNumber));

    final originalSubjectIds = <int, String>{
      for (final slot in daySlots) slot.periodNumber: slot.subjectId,
    };

    final dayBlocks = DatabaseService.instance.getBlocksForDay(day, date);

    return GlassBackground(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Timetable',
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap a class to override it for that day only',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: palette.accent.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: palette.accent.withOpacity(0.35),
                      ),
                    ),
                    child: Text(
                      DateFormat('d MMM').format(date),
                      style: TextStyle(
                        color: palette.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 74,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: DayOfWeek.values
                    .where((value) => value != DayOfWeek.sunday)
                    .length,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final value = DayOfWeek.values
                      .where((dayValue) => dayValue != DayOfWeek.sunday)
                      .elementAt(index);
                  final isSelected = value == day;
                  return GestureDetector(
                    onTap: () => setState(() => _selected = value),
                    child: Container(
                      width: 74,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: isSelected
                            ? palette.accent.withOpacity(0.18)
                            : palette.glassFill,
                        border: Border.all(
                          color: isSelected
                              ? palette.accent.withOpacity(0.6)
                              : palette.glassBorder,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            value.shortLabel,
                            style: TextStyle(
                              color: isSelected
                                  ? palette.accent
                                  : palette.textSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            value == day ? 'Today' : 'Day ${value.index + 1}',
                            style: TextStyle(
                              color: isSelected
                                  ? palette.accent
                                  : palette.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
                itemCount: dayBlocks.length,
                itemBuilder: (context, index) {
                  final block = dayBlocks[index];
                  if (block.isRecess) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        padding: const EdgeInsets.all(14),
                        borderRadius: 18,
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.local_cafe_rounded,
                              color: palette.recess,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Recess  •  ${AppConstants.blockRange(block.startPeriod, block.endPeriod)}',
                              style: TextStyle(
                                color: palette.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final changed = overrides.any(
                    (item) =>
                        DatabaseService.isSameDate(item.date, date) &&
                        item.periodNumber >= block.startPeriod &&
                        item.periodNumber <= block.endPeriod,
                  );
                  var effectiveId = block.subjectId;
                  for (final item in overrides) {
                    if (DatabaseService.isSameDate(item.date, date) &&
                        item.periodNumber >= block.startPeriod &&
                        item.periodNumber <= block.endPeriod) {
                      effectiveId = item.newSubjectId;
                    }
                  }
                  final subject = subjectMap[effectiveId];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      onTap: () {
                        _openOverride(
                          block: block,
                          day: day,
                          subjects: subjects,
                          currentSubjectId: effectiveId,
                          originalSubjectIds: originalSubjectIds,
                        );
                      },
                      padding: const EdgeInsets.all(14),
                      borderRadius: 18,
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 66,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: palette.accent.withOpacity(0.14),
                              border: Border.all(
                                color: palette.accent.withOpacity(0.35),
                              ),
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
                                      : AppConstants.periodStart(
                                          block.startPeriod,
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  subject?.name ?? 'Free',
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
                          if (changed)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: palette.bunk.withOpacity(0.16),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: palette.bunk.withOpacity(0.5),
                                ),
                              ),
                              child: Text(
                                'Changed',
                                style: TextStyle(
                                  color: palette.bunk,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            )
                          else
                            Icon(
                              Icons.edit_calendar_rounded,
                              size: 18,
                              color: palette.textSecondary,
                            ),
                        ],
                      ),
                    ),
                  )
                      .animate(delay: (index * 45).ms)
                      .fadeIn(duration: 350.ms)
                      .slideX(begin: 0.05);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
