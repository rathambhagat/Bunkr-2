import 'enums.dart';

class Subject {
  final String id;
  final String name;
  final SubjectType type;
  final int totalClasses;
  final int attendedClasses;
  final int bunkedClasses;

  const Subject({
    required this.id,
    required this.name,
    required this.type,
    this.totalClasses = 0,
    this.attendedClasses = 0,
    this.bunkedClasses = 0,
  });

  Subject copyWith({
    String? id,
    String? name,
    SubjectType? type,
    int? totalClasses,
    int? attendedClasses,
    int? bunkedClasses,
  }) {
    return Subject(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      totalClasses: totalClasses ?? this.totalClasses,
      attendedClasses: attendedClasses ?? this.attendedClasses,
      bunkedClasses: bunkedClasses ?? this.bunkedClasses,
    );
  }
}
