class AppConstants {
  const AppConstants._();

  /// First day of the current semester timetable (classes began).
  static final DateTime semesterStart = DateTime(2026, 12, 14);

  static const List<String> periodStarts = <String>[
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
  ];

  static const List<String> periodEnds = <String>[
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
  ];

  static String periodStart(int period) {
    if (period < 0 || period >= periodStarts.length) {
      return '--:--';
    }
    return periodStarts[period];
  }

  static String periodRange(int period) {
    if (period < 0 || period >= periodStarts.length) {
      return '--:--';
    }
    return '${periodStarts[period]} - ${periodEnds[period]}';
  }

  static String blockRange(int startPeriod, int endPeriod) {
    if (startPeriod < 0 ||
        startPeriod >= periodStarts.length ||
        endPeriod < 0 ||
        endPeriod >= periodEnds.length) {
      return '--:--';
    }
    return '${periodStarts[startPeriod]} - ${periodEnds[endPeriod]}';
  }
}
