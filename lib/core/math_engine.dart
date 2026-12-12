class AttendanceMath {
  const AttendanceMath._();

  static double percentage(int attended, int total) {
    if (total <= 0) {
      return 0;
    }
    return (attended / total) * 100;
  }

  static int neededToReach(
    int attended,
    int total, {
    double target = 0.75,
  }) {
    if (total <= 0) {
      return 0;
    }
    if (target >= 1 || target <= 0) {
      return 0;
    }
    final raw = ((target * total) - attended) / (1 - target);
    final rounded = (raw - 1e-9).ceil();
    return rounded > 0 ? rounded : 0;
  }

  static int canBunk(
    int attended,
    int total, {
    double target = 0.75,
  }) {
    if (total <= 0 || target <= 0) {
      return 0;
    }
    final raw = (attended - (target * total)) / target;
    final rounded = (raw + 1e-9).floor();
    return rounded > 0 ? rounded : 0;
  }
}
