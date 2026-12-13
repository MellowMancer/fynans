import 'package:fynans/entities/date_range.dart';

/// How fast money went out in a period: the average spent a day, and, while
/// the period runs, the whole days left after today.
typedef SpendingPace = ({double perDay, int? daysLeft});

/// The pace of [spent] across [range] on [today]. A running period averages
/// over the days so far, today included, and counts the days left. A period
/// that is over averages over all its days, and has no days left. Returns
/// null if the period has not started.
SpendingPace? spendingPace(DateRange range, double spent, DateTime today) {
  if (today.isBefore(range.start)) return null;
  // Whole days in UTC, so a daylight-saving change cannot shorten a day.
  final start = _utcDay(range.start);
  final end = _utcDay(range.end);
  final running = range.contains(today);
  final lastDay = running ? _utcDay(today) : end;
  return (
    perDay: spent / (lastDay.difference(start).inDays + 1),
    daysLeft: running ? end.difference(lastDay).inDays : null,
  );
}

DateTime _utcDay(DateTime d) => DateTime.utc(d.year, d.month, d.day);
