import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/period.dart';

void main() {
  // A Wednesday, so week boundaries are unambiguous.
  final now = DateTime(2026, 7, 15, 14, 30);

  group('CalendarPeriod', () {
    test('a week runs Monday to Sunday around the given day', () {
      final range = CalendarPeriod(PeriodUnit.week, now).range;

      expect(range.start, DateTime(2026, 7, 13));
      expect(range.end.weekday, DateTime.sunday);
      expect(range.contains(DateTime(2026, 7, 19, 23)), isTrue);
      expect(range.contains(DateTime(2026, 7, 12)), isFalse);
    });

    test('a month spans the whole calendar month', () {
      final range = CalendarPeriod(PeriodUnit.month, now).range;

      expect(range.start, DateTime(2026, 7, 1));
      expect(range.contains(DateTime(2026, 7, 31, 23, 59)), isTrue);
      expect(range.contains(DateTime(2026, 8, 1)), isFalse);
    });

    test('a year spans Jan to Dec', () {
      final range = CalendarPeriod(PeriodUnit.year, now).range;

      expect(range.start, DateTime(2026, 1, 1));
      expect(range.contains(DateTime(2026, 12, 31, 23, 59)), isTrue);
      expect(range.contains(DateTime(2027, 1, 1)), isFalse);
    });

    test('after April, the FY started this year', () {
      final range = CalendarPeriod(PeriodUnit.fy, now).range;

      expect(range.start, DateTime(2026, 4, 1));
      expect(range.contains(DateTime(2027, 3, 31, 23, 59)), isTrue);
      expect(range.contains(DateTime(2027, 4, 1)), isFalse);
    });

    test('before April, the FY is the one that began last April', () {
      final range = CalendarPeriod(PeriodUnit.fy, DateTime(2026, 2, 10)).range;

      expect(range.start, DateTime(2025, 4, 1));
      expect(range.contains(DateTime(2026, 3, 31, 12)), isTrue);
    });

    test('a step moves by one unit', () {
      expect(CalendarPeriod(PeriodUnit.week, now).shift(-1).range.start,
          DateTime(2026, 7, 6));
      // 31 Jan steps to February, not to 3 March.
      expect(
          CalendarPeriod(PeriodUnit.month, DateTime(2026, 1, 31))
              .shift(1)
              .range,
          DateRange.month(DateTime(2026, 2)));
      expect(CalendarPeriod(PeriodUnit.fy, now).shift(1).range.start,
          DateTime(2027, 4, 1));
    });

    test('the current period has no later one; a past one has', () {
      final month = CalendarPeriod(PeriodUnit.month, now);

      expect(month.isPastAt(now), isFalse);
      expect(month.shift(-1).isPastAt(now), isTrue);
    });
  });

  group('MonthlyWindow', () {
    test('days 1 to 14 stay inside the month, and step a month', () {
      final window =
          MonthlyWindow(fromDay: 1, toDay: 14, month: DateTime(2026, 3));

      expect(window.range,
          DateRange.spanning(DateTime(2026, 3, 1), DateTime(2026, 3, 14)));
      expect(window.shift(1).range.start, DateTime(2026, 4, 1));
    });

    test('the 25th to the 24th ends in the next month', () {
      final window =
          MonthlyWindow(fromDay: 25, toDay: 24, month: DateTime(2026, 12));

      expect(window.range,
          DateRange.spanning(DateTime(2026, 12, 25), DateTime(2027, 1, 24)));
    });

    test('a day past the month end becomes its last day', () {
      final window =
          MonthlyWindow(fromDay: 15, toDay: 31, month: DateTime(2026, 2));

      expect(window.range.end.day, 28);
    });

    test('only a span shorter than a month can repeat', () {
      bool canRepeat(DateTime from, DateTime to) =>
          MonthlyWindow.canRepeat(DateRange.spanning(from, to));

      expect(canRepeat(DateTime(2026, 3, 1), DateTime(2026, 3, 14)), isTrue);
      expect(canRepeat(DateTime(2026, 3, 25), DateTime(2026, 4, 24)), isTrue);
      expect(canRepeat(DateTime(2026, 3, 10), DateTime(2026, 4, 10)), isFalse);
      expect(canRepeat(DateTime(2026, 1, 1), DateTime(2026, 3, 1)), isFalse);
    });
  });

  group('FixedPeriod', () {
    test('a step moves the dates by their own length', () {
      final period = FixedPeriod(
          DateRange.spanning(DateTime(2026, 3, 10), DateTime(2026, 3, 19)));

      expect(period.shift(-1).range,
          DateRange.spanning(DateTime(2026, 2, 28), DateTime(2026, 3, 9)));
      expect(period.shift(1).range.start, DateTime(2026, 3, 20));
    });
  });

  group('DateRange', () {
    test('spanning normalises reversed input and covers whole days', () {
      final range =
          DateRange.spanning(DateTime(2026, 7, 20), DateTime(2026, 7, 10));

      expect(range.start, DateTime(2026, 7, 10));
      expect(range.contains(DateTime(2026, 7, 20, 23, 59)), isTrue);
    });

    test('month covers the final microsecond of the last day', () {
      final range = DateRange.month(DateTime(2026, 2, 5));

      expect(range.start, DateTime(2026, 2, 1));
      expect(range.contains(DateTime(2026, 2, 28, 23, 59, 59)), isTrue);
      expect(range.contains(DateTime(2026, 3, 1)), isFalse);
    });
  });
}
