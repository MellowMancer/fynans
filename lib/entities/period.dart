import 'dart:math' as math;

import 'package:fynans/entities/date_range.dart';
import 'package:meta/meta.dart';

/// The day a week starts on.
const int kWeekStartsOn = DateTime.monday;

/// The month the financial year starts in — April, per the Indian FY (1 Apr –
/// 31 Mar) this app's currency and bank parsing target.
const int kFinancialYearStartMonth = DateTime.april;

/// The span the Expenses tab shows, and the rule that steps it to the next
/// or the previous span.
@immutable
sealed class Period {
  const Period();

  /// The dates this period covers.
  DateRange get range;

  /// The period [steps] steps later (or earlier, if negative).
  Period shift(int steps);

  /// True when the whole period is over at [now], so a later one can exist.
  bool isPastAt(DateTime now) => range.end.isBefore(now);
}

/// The calendar units a [CalendarPeriod] steps by.
enum PeriodUnit {
  week('Week'),
  month('Month'),
  year('Year'),
  fy('FY');

  const PeriodUnit(this.label);

  /// User-facing chip label.
  final String label;
}

/// The week, month, year or financial year that holds [anchor].
final class CalendarPeriod extends Period {
  CalendarPeriod(this.unit, DateTime anchor)
      : anchor = DateTime(anchor.year, anchor.month, anchor.day);

  final PeriodUnit unit;
  final DateTime anchor;

  @override
  DateRange get range => switch (unit) {
        PeriodUnit.week => DateRange.spanning(
            _weekStart,
            DateTime(_weekStart.year, _weekStart.month,
                _weekStart.day + DateTime.daysPerWeek - 1)),
        PeriodUnit.month => DateRange.month(anchor),
        PeriodUnit.year => DateRange.spanning(
            DateTime(anchor.year), DateTime(anchor.year, 12, 31)),
        PeriodUnit.fy => DateRange.spanning(
            DateTime(_fyStartYear, kFinancialYearStartMonth),
            DateTime(_fyStartYear + 1, kFinancialYearStartMonth, 0)),
      };

  DateTime get _weekStart => DateTime(anchor.year, anchor.month,
      anchor.day - (anchor.weekday - kWeekStartsOn + 7) % 7);

  /// Before April, the FY is the one that began last April.
  int get _fyStartYear =>
      anchor.month >= kFinancialYearStartMonth ? anchor.year : anchor.year - 1;

  @override
  CalendarPeriod shift(int steps) => CalendarPeriod(
        unit,
        switch (unit) {
          PeriodUnit.week => DateTime(anchor.year, anchor.month,
              anchor.day + steps * DateTime.daysPerWeek),
          PeriodUnit.month => DateTime(anchor.year, anchor.month + steps),
          PeriodUnit.year ||
          PeriodUnit.fy =>
            DateTime(anchor.year + steps, anchor.month),
        },
      );

  @override
  bool operator ==(Object other) =>
      other is CalendarPeriod && other.unit == unit && other.range == range;

  @override
  int get hashCode => Object.hash(unit, range);
}

/// Days [fromDay] to [toDay] of each month, starting in [month]. If
/// [fromDay] is after [toDay], the window ends in the next month (a salary
/// cycle such as the 25th to the 24th). A day past a month's end becomes the
/// month's last day. A step is one month.
final class MonthlyWindow extends Period {
  MonthlyWindow({
    required this.fromDay,
    required this.toDay,
    required DateTime month,
  }) : month = DateTime(month.year, month.month);

  /// The window that repeats [dates] each month.
  MonthlyWindow.of(DateRange dates)
      : this(
          fromDay: dates.start.day,
          toDay: dates.end.day,
          month: dates.start,
        );

  final int fromDay;
  final int toDay;
  final DateTime month;

  /// True when [dates] can repeat each month: the span is shorter than one
  /// month, so the next month's window does not overlap it.
  static bool canRepeat(DateRange dates) {
    // TODO(human): decide which spans can repeat each month.
    return false;
  }

  @override
  DateRange get range {
    final endMonth = fromDay <= toDay ? month.month : month.month + 1;
    return DateRange.spanning(
      _clamped(month.year, month.month, fromDay),
      _clamped(month.year, endMonth, toDay),
    );
  }

  /// [day] of the given month, or the month's last day if it has no [day].
  static DateTime _clamped(int year, int month, int day) =>
      DateTime(year, month, math.min(day, DateTime(year, month + 1, 0).day));

  @override
  MonthlyWindow shift(int steps) => MonthlyWindow(
        fromDay: fromDay,
        toDay: toDay,
        month: DateTime(month.year, month.month + steps),
      );

  @override
  bool operator ==(Object other) =>
      other is MonthlyWindow &&
      other.fromDay == fromDay &&
      other.toDay == toDay &&
      other.month == month;

  @override
  int get hashCode => Object.hash(fromDay, toDay, month);
}

/// Dates the user picked. A step moves them by their own length.
final class FixedPeriod extends Period {
  const FixedPeriod(this.range);

  @override
  final DateRange range;

  /// The number of whole days in [range].
  int get _days =>
      DateTime.utc(range.end.year, range.end.month, range.end.day)
          .difference(DateTime.utc(
              range.start.year, range.start.month, range.start.day))
          .inDays +
      1;

  @override
  FixedPeriod shift(int steps) {
    final offset = steps * _days;
    DateTime moved(DateTime d) => DateTime(d.year, d.month, d.day + offset);
    return FixedPeriod(
        DateRange.spanning(moved(range.start), moved(range.end)));
  }

  @override
  bool operator ==(Object other) =>
      other is FixedPeriod && other.range == range;

  @override
  int get hashCode => range.hashCode;
}
