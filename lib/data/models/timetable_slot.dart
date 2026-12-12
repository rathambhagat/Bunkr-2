import 'enums.dart';

class TimetableSlot {
  final String id;
  final DayOfWeek day;
  final int periodNumber;
  final String subjectId;
  final String roomNo;
  final bool isRecess;

  const TimetableSlot({
    required this.id,
    required this.day,
    required this.periodNumber,
    required this.subjectId,
    required this.roomNo,
    this.isRecess = false,
  });

  TimetableSlot copyWith({
    String? id,
    DayOfWeek? day,
    int? periodNumber,
    String? subjectId,
    String? roomNo,
    bool? isRecess,
  }) {
    return TimetableSlot(
      id: id ?? this.id,
      day: day ?? this.day,
      periodNumber: periodNumber ?? this.periodNumber,
      subjectId: subjectId ?? this.subjectId,
      roomNo: roomNo ?? this.roomNo,
      isRecess: isRecess ?? this.isRecess,
    );
  }
}
