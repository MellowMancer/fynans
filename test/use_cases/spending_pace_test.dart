import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/use_cases/spending_pace.dart';

void main() {
  final december = DateRange.month(DateTime(2026, 12));

  test('today counts as a day spent, and the days after it are left', () {
    final pace = spendingPace(december, 1300, DateTime(2026, 12, 13, 18));

    expect(pace?.perDay, 100);
    expect(pace?.daysLeft, 18);
  });

  test('the first and the last day of the period', () {
    expect(spendingPace(december, 500, DateTime(2026, 12, 1))?.perDay, 500);
    expect(
        spendingPace(december, 0, DateTime(2026, 12, 31, 23, 59))?.daysLeft, 0);
  });

  test('a period that is over averages over all its days', () {
    final pace = spendingPace(december, 3100, DateTime(2027, 2, 1));

    expect(pace?.perDay, 100);
    expect(pace?.daysLeft, isNull);
  });

  test('a period that has not started has no pace', () {
    expect(spendingPace(december, 900, DateTime(2026, 11, 30)), isNull);
  });
}
