import 'package:flutter/material.dart';
import 'package:fynans/entities/period.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/date_range_calendar.dart';

/// Earliest date the date picker allows.
const int _kPickerHistoryYears = 5;

/// Opens the period picker: one chip per calendar unit, and a way to pick
/// dates. Resolves to the chosen period, or null if dismissed.
Future<Period?> showPeriodSheet({
  required BuildContext context,
  required Period current,
  DateTime? now,
}) {
  return showModalBottomSheet<Period>(
    context: context,
    builder: (_) => PeriodSheet(current: current, now: now),
  );
}

/// The body of [showPeriodSheet].
class PeriodSheet extends StatelessWidget {
  const PeriodSheet({super.key, required this.current, this.now});

  /// The period shown now; its chip, if it has one, is highlighted.
  final Period current;

  /// Injectable clock, so the chosen period is testable.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final today = now ?? DateTime.now();
    final current = this.current;
    final selectedUnit = current is CalendarPeriod ? current.unit : null;

    return AppSheet(
      title: 'Period',
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final unit in PeriodUnit.values)
                  AppPill(
                    unit.label,
                    tone: unit == selectedUnit
                        ? AppPillTone.accent
                        : AppPillTone.outline,
                    onTap: () =>
                        Navigator.pop(context, CalendarPeriod(unit, today)),
                  ),
              ],
            ),
            AppSpacing.gapLg,
            AppButton(
              label: 'Pick dates…',
              icon: Icons.date_range_outlined,
              variant: selectedUnit == null
                  ? AppButtonVariant.accent
                  : AppButtonVariant.secondary,
              onPressed: () => _pickDates(context, today),
            ),
          ],
        ),
      ),
    );
  }

  /// Opens the calendar over this sheet. Cancel returns to this sheet;
  /// Apply closes both.
  Future<void> _pickDates(BuildContext context, DateTime today) async {
    final current = this.current;
    final picked = await DateRangeCalendarSheet.show(
      context: context,
      firstDate: DateTime(today.year - _kPickerHistoryYears),
      lastDate: today,
      initialRange: current is CalendarPeriod ? null : current.range,
      initialRepeat: current is MonthlyWindow,
    );
    if (picked != null && context.mounted) Navigator.pop(context, picked);
  }
}
