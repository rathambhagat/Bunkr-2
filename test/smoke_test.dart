import 'package:bunkr/core/math_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('percentage math works', () {
    expect(AttendanceMath.percentage(3, 4), 75);
    expect(AttendanceMath.percentage(0, 0), 0);
  });

  test('75 percent calculators match the spec', () {
    expect(AttendanceMath.neededToReach(3, 4), 0);
    expect(AttendanceMath.neededToReach(0, 0), 0);
    expect(AttendanceMath.canBunk(4, 4), 1);
  });
}
