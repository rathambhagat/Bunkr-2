class DailyOverride {
  final String id;
  final DateTime date;
  final int periodNumber;
  final String originalSubjectId;
  final String newSubjectId;

  const DailyOverride({
    required this.id,
    required this.date,
    required this.periodNumber,
    required this.originalSubjectId,
    required this.newSubjectId,
  });
}
