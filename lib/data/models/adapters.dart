import 'package:hive/hive.dart';

import 'attendance_log.dart';
import 'daily_override.dart';
import 'enums.dart';
import 'subject.dart';
import 'timetable_slot.dart';

class SubjectAdapter extends TypeAdapter<Subject> {
  @override
  final int typeId = 0;

  @override
  Subject read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Subject(
      id: fields[0] as String,
      name: fields[1] as String,
      type: SubjectType.values[(fields[2] as int?) ?? 0],
      totalClasses: (fields[3] as int?) ?? 0,
      attendedClasses: (fields[4] as int?) ?? 0,
      bunkedClasses: (fields[5] as int?) ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, Subject obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.type.index)
      ..writeByte(3)
      ..write(obj.totalClasses)
      ..writeByte(4)
      ..write(obj.attendedClasses)
      ..writeByte(5)
      ..write(obj.bunkedClasses);
  }
}

class TimetableSlotAdapter extends TypeAdapter<TimetableSlot> {
  @override
  final int typeId = 1;

  @override
  TimetableSlot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TimetableSlot(
      id: fields[0] as String,
      day: DayOfWeek.values[(fields[1] as int?) ?? 0],
      periodNumber: (fields[2] as int?) ?? 0,
      subjectId: (fields[3] as String?) ?? '',
      roomNo: (fields[4] as String?) ?? '',
      isRecess: (fields[5] as bool?) ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, TimetableSlot obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.day.index)
      ..writeByte(2)
      ..write(obj.periodNumber)
      ..writeByte(3)
      ..write(obj.subjectId)
      ..writeByte(4)
      ..write(obj.roomNo)
      ..writeByte(5)
      ..write(obj.isRecess);
  }
}

class AttendanceLogAdapter extends TypeAdapter<AttendanceLog> {
  @override
  final int typeId = 2;

  @override
  AttendanceLog read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AttendanceLog(
      id: fields[0] as String,
      date: DateTime.fromMillisecondsSinceEpoch((fields[1] as int?) ?? 0),
      subjectId: (fields[2] as String?) ?? '',
      status:
          AttendanceStatus.values[(fields[3] as int?) ?? 0],
      periodNumber: (fields[4] as int?) ?? -1,
    );
  }

  @override
  void write(BinaryWriter writer, AttendanceLog obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date.millisecondsSinceEpoch)
      ..writeByte(2)
      ..write(obj.subjectId)
      ..writeByte(3)
      ..write(obj.status.index)
      ..writeByte(4)
      ..write(obj.periodNumber);
  }
}

class DailyOverrideAdapter extends TypeAdapter<DailyOverride> {
  @override
  final int typeId = 3;

  @override
  DailyOverride read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyOverride(
      id: fields[0] as String,
      date: DateTime.fromMillisecondsSinceEpoch((fields[1] as int?) ?? 0),
      periodNumber: (fields[2] as int?) ?? 0,
      originalSubjectId: (fields[3] as String?) ?? '',
      newSubjectId: (fields[4] as String?) ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, DailyOverride obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date.millisecondsSinceEpoch)
      ..writeByte(2)
      ..write(obj.periodNumber)
      ..writeByte(3)
      ..write(obj.originalSubjectId)
      ..writeByte(4)
      ..write(obj.newSubjectId);
  }
}
