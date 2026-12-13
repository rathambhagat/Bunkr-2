import '../../data/models/enums.dart';
import '../../data/models/subject.dart';
import '../../data/models/timetable_slot.dart';

class ClassBlock {
  final String id;
  final DayOfWeek day;
  final int startPeriod;
  final int endPeriod;
  final String subjectId;
  final String roomNo;
  final bool isRecess;
  final DateTime date;

  const ClassBlock({
    required this.id,
    required this.day,
    required this.startPeriod,
    required this.endPeriod,
    required this.subjectId,
    required this.roomNo,
    required this.date,
    this.isRecess = false,
  });

  int get periodCount => endPeriod - startPeriod + 1;

  bool get isMultiPeriod => periodCount > 1;

  String get periodLabel =>
      periodCount == 1 ? 'P$startPeriod' : 'P$startPeriod-P$endPeriod';

  ClassBlock copyWith({String? subjectId}) {
    return ClassBlock(
      id: id,
      day: day,
      startPeriod: startPeriod,
      endPeriod: endPeriod,
      subjectId: subjectId ?? this.subjectId,
      roomNo: roomNo,
      isRecess: isRecess,
      date: date,
    );
  }
}

class ClassBlockBuilder {
  const ClassBlockBuilder._();

  static List<ClassBlock> build({
    required List<TimetableSlot> slots,
    required DateTime date,
    required Map<String, Subject> subjects,
  }) {
    final sorted = <TimetableSlot>[...slots]
      ..sort((a, b) => a.periodNumber.compareTo(b.periodNumber));

    final blocks = <ClassBlock>[];
    var index = 0;

    while (index < sorted.length) {
      final slot = sorted[index];

      if (slot.isRecess) {
        blocks.add(
          ClassBlock(
            id: slot.id,
            day: slot.day,
            startPeriod: slot.periodNumber,
            endPeriod: slot.periodNumber,
            subjectId: '',
            roomNo: '',
            isRecess: true,
            date: date,
          ),
        );
        index += 1;
        continue;
      }

      final isLab = subjects[slot.subjectId]?.type == SubjectType.lab;
      var endPeriod = slot.periodNumber;
      var nextIndex = index + 1;

      if (isLab) {
        while (nextIndex < sorted.length) {
          final next = sorted[nextIndex];
          if (next.isRecess ||
              next.day != slot.day ||
              next.subjectId != slot.subjectId ||
              next.periodNumber != endPeriod + 1) {
            break;
          }
          endPeriod = next.periodNumber;
          nextIndex += 1;
        }
      }

      blocks.add(
        ClassBlock(
          id: endPeriod == slot.periodNumber
              ? slot.id
              : '${slot.id}-$endPeriod',
          day: slot.day,
          startPeriod: slot.periodNumber,
          endPeriod: endPeriod,
          subjectId: slot.subjectId,
          roomNo: slot.roomNo,
          date: date,
        ),
      );

      index = nextIndex;
    }

    return blocks;
  }
}
