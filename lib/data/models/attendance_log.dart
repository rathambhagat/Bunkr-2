import 'enums.dart';

class AttendanceLog {
  final String id;
  final DateTime date;
  final String subjectId;
  final AttendanceStatus status;
  final int periodNumber;

  const AttendanceLog({
    required this.id,
    required this.date,
    required this.subjectId,
    required this.status,
    this.periodNumber = -1,
  });
}
