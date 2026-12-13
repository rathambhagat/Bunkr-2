import 'package:bunkr/data/models/enums.dart';
import 'package:bunkr/data/models/subject.dart';
import 'package:bunkr/data/models/timetable_slot.dart';
import 'package:bunkr/domain/models/class_block.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const subjects = <String, Subject>{
    'lab': Subject(id: 'lab', name: 'Lab', type: SubjectType.lab),
    'theory': Subject(id: 'theory', name: 'Theory', type: SubjectType.theory),
  };
  final date = DateTime(2026, 1, 5);

  TimetableSlot slot(
    int period,
    String subjectId, {
    bool recess = false,
  }) {
    return TimetableSlot(
      id: 'slot-$period',
      day: DayOfWeek.monday,
      periodNumber: period,
      subjectId: subjectId,
      roomNo: '101',
      isRecess: recess,
    );
  }

  test('groups consecutive lab periods into one block', () {
    final blocks = ClassBlockBuilder.build(
      slots: <TimetableSlot>[
        slot(6, 'lab'),
        slot(7, 'lab'),
        slot(8, 'theory'),
      ],
      date: date,
      subjects: subjects,
    );

    expect(blocks, hasLength(2));
    expect(blocks.first.startPeriod, 6);
    expect(blocks.first.endPeriod, 7);
    expect(blocks.first.periodLabel, 'P6-P7');
  });

  test('does not merge consecutive theory periods', () {
    final blocks = ClassBlockBuilder.build(
      slots: <TimetableSlot>[
        slot(1, 'theory'),
        slot(2, 'theory'),
      ],
      date: date,
      subjects: subjects,
    );

    expect(blocks, hasLength(2));
  });

  test('does not merge labs separated by a recess', () {
    final blocks = ClassBlockBuilder.build(
      slots: <TimetableSlot>[
        slot(1, 'lab'),
        slot(2, '', recess: true),
        slot(3, 'lab'),
      ],
      date: date,
      subjects: subjects,
    );

    expect(blocks, hasLength(3));
  });
}
