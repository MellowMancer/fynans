import 'package:flutter/material.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/period.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:intl/intl.dart';

/// Height of a day cell; also the band's diameter, so a pill radius of `height
/// / 2` produces exact semi-circles at every vertical edge.
const double _kCellHeight = 40;

const int _kDaysPerWeek = DateTime.daysPerWeek;

/// The opacity of the repeat switch when the span is too long to repeat.
const double _kFadedOpacity = 0.4;

/// A contiguous run of selected days within one week row, as column indices.
@immutable
class SelectedRun {
  const SelectedRun({required this.startIndex, required this.endIndex});

  final int startIndex;
  final int endIndex;

  int get length => endIndex - startIndex + 1;

  @override
  bool operator ==(Object other) =>
      other is SelectedRun &&
      other.startIndex == startIndex &&
      other.endIndex == endIndex;

  @override
  int get hashCode => Object.hash(startIndex, endIndex);

  @override
  String toString() => 'SelectedRun($startIndex..$endIndex)';
}

/// Splits one week row into the contiguous stretches covered by [range].
List<SelectedRun> selectedRunsInWeek(List<DateTime?> week, DateRange? range) {
  if (range == null) return const [];

  final runs = <SelectedRun>[];
  int? runStart;

  for (var i = 0; i < week.length; i++) {
    final day = week[i];
    final selected = day != null && range.contains(day);

    if (selected) {
      runStart ??= i;
    } else if (runStart != null) {
      runs.add(SelectedRun(startIndex: runStart, endIndex: i - 1));
      runStart = null;
    }
  }
  if (runStart != null) {
    runs.add(SelectedRun(startIndex: runStart, endIndex: week.length - 1));
  }
  return runs;
}

/// Full-screen calendar for picking a custom span.
class DateRangeCalendarSheet extends StatefulWidget {
  const DateRangeCalendarSheet({
    super.key,
    required this.firstDate,
    required this.lastDate,
    this.initialRange,
    this.initialRepeat = false,
  });

  final DateTime firstDate;
  final DateTime lastDate;
  final DateRange? initialRange;

  /// Starts with "Repeat every month" on.
  final bool initialRepeat;

  /// Opens the picker. Resolves to the picked dates (a [MonthlyWindow] if
  /// the user turned on "Repeat every month"), or null if dismissed.
  static Future<Period?> show({
    required BuildContext context,
    required DateTime firstDate,
    required DateTime lastDate,
    DateRange? initialRange,
    bool initialRepeat = false,
  }) {
    return showModalBottomSheet<Period>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxHeight: 640),
      builder: (_) => DateRangeCalendarSheet(
        firstDate: firstDate,
        lastDate: lastDate,
        initialRange: initialRange,
        initialRepeat: initialRepeat,
      ),
    );
  }

  @override
  State<DateRangeCalendarSheet> createState() => _DateRangeCalendarSheetState();
}

class _DateRangeCalendarSheetState extends State<DateRangeCalendarSheet> {
  DateTime? _start;
  DateTime? _end;
  late bool _repeat = widget.initialRepeat;

  @override
  void initState() {
    super.initState();
    _start = widget.initialRange?.start;
    _end = widget.initialRange?.end;
  }

  DateRange? get _range {
    if (_start == null) return null;
    return DateRange.spanning(_start!, _end ?? _start!);
  }

  void _onDayTapped(DateTime day) {
    setState(() {
      final start = _start;
      // A complete span (or none) starts a new selection; otherwise extend.
      if (start == null || _end != null) {
        _start = day;
        _end = null;
      } else if (day.isBefore(start)) {
        _start = day;
        _end = start;
      } else {
        _end = day;
      }
    });
  }

  List<DateTime> get _months {
    final months = <DateTime>[];
    var cursor = DateTime(widget.firstDate.year, widget.firstDate.month);
    final last = DateTime(widget.lastDate.year, widget.lastDate.month);
    while (!cursor.isAfter(last)) {
      months.add(cursor);
      cursor = DateTime(cursor.year, cursor.month + 1);
    }
    return months;
  }

  @override
  Widget build(BuildContext context) {
    final range = _range;
    final months = _months;
    final canRepeat = range != null && MonthlyWindow.canRepeat(range);

    return AppSheet(
      eyebrow: 'Custom range',
      title: range == null ? 'Pick a start date' : Fmt.range(range),
      header: const _WeekdayHeader(),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        itemCount: months.length,
        // Chronological with the latest month at the BOTTOM.
        reverse: true,
        itemBuilder: (context, index) => _MonthGrid(
          month: months[months.length - 1 - index],
          range: range,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          onDayTapped: _onDayTapped,
        ),
      ),
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Only a span shorter than a month can repeat each month; a
          // longer span fades the switch out and disables it.
          if (range != null)
            AnimatedOpacity(
              opacity: canRepeat ? 1 : _kFadedOpacity,
              duration: AppDuration.fast,
              child: SwitchListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                title:
                    Text('Repeat every month', style: context.type.bodyStrong),
                value: canRepeat && _repeat,
                onChanged:
                    canRepeat ? (on) => setState(() => _repeat = on) : null,
              ),
            ),
          AppSheetActions(
            secondaryLabel: 'Cancel',
            onSecondary: () => Navigator.pop(context),
            primaryLabel: 'Apply',
            onPrimary: range == null
                ? null
                : () => Navigator.pop(
                      context,
                      canRepeat && _repeat
                          ? MonthlyWindow.of(range)
                          : FixedPeriod(range),
                    ),
          ),
        ],
      ),
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader();

  @override
  Widget build(BuildContext context) {
    // Monday-first, matching the week grouping and "This Week" preset.
    final labels = DateFormat().dateSymbols.STANDALONENARROWWEEKDAYS;
    final ordered = [...labels.sublist(1), labels.first];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          for (final label in ordered)
            Expanded(
              child: Center(child: MonoText.small(label)),
            ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.range,
    required this.firstDate,
    required this.lastDate,
    required this.onDayTapped,
  });

  final DateTime month;
  final DateRange? range;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onDayTapped;

  /// The month laid out as Monday-first week rows, padded with nulls.
  List<List<DateTime?>> get _weeks {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = (DateTime(month.year, month.month, 1).weekday -
            kWeekStartsOn +
            _kDaysPerWeek) %
        _kDaysPerWeek;

    final cells = <DateTime?>[
      ...List<DateTime?>.filled(leading, null),
      for (var d = 1; d <= daysInMonth; d++) DateTime(month.year, month.month, d),
    ];
    while (cells.length % _kDaysPerWeek != 0) {
      cells.add(null);
    }

    return [
      for (var i = 0; i < cells.length; i += _kDaysPerWeek)
        cells.sublist(i, i + _kDaysPerWeek),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSectionLabel(Fmt.monthYear(month)),
          AppSpacing.gapSm,
          for (final week in _weeks)
            _WeekRow(
              week: week,
              range: range,
              firstDate: firstDate,
              lastDate: lastDate,
              onDayTapped: onDayTapped,
            ),
        ],
      ),
    );
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({
    required this.week,
    required this.range,
    required this.firstDate,
    required this.lastDate,
    required this.onDayTapped,
  });

  final List<DateTime?> week;
  final DateRange? range;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onDayTapped;

  bool _selectable(DateTime day) =>
      !day.isBefore(DateTime(firstDate.year, firstDate.month, firstDate.day)) &&
      !day.isAfter(DateTime(lastDate.year, lastDate.month, lastDate.day));

  @override
  Widget build(BuildContext context) {
    final runs = selectedRunsInWeek(week, range);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = constraints.maxWidth / _kDaysPerWeek;

        return SizedBox(
          height: _kCellHeight,
          child: Stack(
            children: [
              // The band sits behind the numbers.
              for (final run in runs)
                Positioned(
                  left: run.startIndex * cellWidth,
                  width: run.length * cellWidth,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                    decoration: BoxDecoration(
                      color: context.colors.accentSoft,
                      border: Border.all(color: context.colors.accent),
                      borderRadius: BorderRadius.circular(_kCellHeight / 2),
                    ),
                  ),
                ),
              Row(
                children: [
                  for (final day in week)
                    Expanded(
                      child: day == null
                          ? const SizedBox.shrink()
                          : _DayCell(
                              day: day,
                              isSelected: range?.contains(day) ?? false,
                              isEndpoint: _isEndpoint(day),
                              enabled: _selectable(day),
                              onTap: () => onDayTapped(day),
                            ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  bool _isEndpoint(DateTime day) {
    final r = range;
    if (r == null) return false;
    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;
    return sameDay(day, r.start) || sameDay(day, r.end);
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isSelected,
    required this.isEndpoint,
    required this.enabled,
    required this.onTap,
  });

  final DateTime day;
  final bool isSelected;
  final bool isEndpoint;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = !enabled
        ? context.colors.inkFaint
        : isEndpoint
            ? context.colors.onAccent
            : isSelected
                ? context.colors.accentStrong
                : context.colors.ink;

    return InkWell(
      onTap: enabled ? onTap : null,
      customBorder: const CircleBorder(),
      child: Center(
        child: Container(
          width: _kCellHeight - 8,
          height: _kCellHeight - 8,
          alignment: Alignment.center,
          decoration: isEndpoint
              ? BoxDecoration(
                  color: context.colors.accent,
                  shape: BoxShape.circle,
                )
              : null,
          child: MonoText(
            '${day.day}',
            style: context.type.monoSmall,
            color: color,
          ),
        ),
      ),
    );
  }
}
