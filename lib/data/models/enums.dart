enum AttendanceStatus { present, absent, bunk, cancel }

enum SubjectType { theory, lab, project, library, sports }

enum DayOfWeek { monday, tuesday, wednesday, thursday, friday, saturday }

extension AttendanceStatusX on AttendanceStatus {
  String get label {
    switch (this) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.bunk:
        return 'Bunk';
      case AttendanceStatus.cancel:
        return 'Cancel';
    }
  }
}

extension SubjectTypeX on SubjectType {
  String get label {
    switch (this) {
      case SubjectType.theory:
        return 'Theory';
      case SubjectType.lab:
        return 'Lab';
      case SubjectType.project:
        return 'Project';
      case SubjectType.library:
        return 'Library';
      case SubjectType.sports:
        return 'Sports';
    }
  }
}

extension DayOfWeekX on DayOfWeek {
  String get label {
    switch (this) {
      case DayOfWeek.monday:
        return 'Monday';
      case DayOfWeek.tuesday:
        return 'Tuesday';
      case DayOfWeek.wednesday:
        return 'Wednesday';
      case DayOfWeek.thursday:
        return 'Thursday';
      case DayOfWeek.friday:
        return 'Friday';
      case DayOfWeek.saturday:
        return 'Saturday';
    }
  }

  String get shortLabel {
    switch (this) {
      case DayOfWeek.monday:
        return 'Mon';
      case DayOfWeek.tuesday:
        return 'Tue';
      case DayOfWeek.wednesday:
        return 'Wed';
      case DayOfWeek.thursday:
        return 'Thu';
      case DayOfWeek.friday:
        return 'Fri';
      case DayOfWeek.saturday:
        return 'Sat';
    }
  }

  int get weekdayNumber => index + 1;
}
