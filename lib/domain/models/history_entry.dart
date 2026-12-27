import '../../data/models/attendance_log.dart';
import 'class_block.dart';

class HistoryEntry {
  final ClassBlock block;
  final AttendanceLog? log;

  const HistoryEntry({
    required this.block,
    this.log,
  });

  bool get isMarked => log != null;
}

class HistoryDay {
  final DateTime date;
  final List<HistoryEntry> entries;

  const HistoryDay({
    required this.date,
    required this.entries,
  });

  int get markedCount =>
      entries.where((entry) => entry.isMarked).length;

  int get unmarkedCount => entries.length - markedCount;
}
