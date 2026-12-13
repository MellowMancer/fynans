import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:fynans/entities/period.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/period_sheet.dart';

/// A fling faster than this, in logical pixels per second, changes the
/// period.
const double _kSwipeVelocity = 300;

/// A slow drag past this share of the card's width changes the period on
/// release. A shorter one springs back.
const double _kCommitShare = 0.4;

/// How hard the edge resists a drag toward a period that has not started:
/// the rubber-band constant of iOS scroll views.
const double _kRubberBand = 0.55;

/// The gap between the card and its neighbour while they slide.
const double _kPageGap = AppSpacing.xl;

/// Settles the card after a release, from the finger's speed. Critically
/// damped, so it does not overshoot.
final SpringDescription _kSettleSpring =
    SpringDescription.withDampingRatio(mass: 1, stiffness: 300, ratio: 1);

/// When the settling card counts as still: within half a pixel of its place,
/// and slower than a pixel in 0.1 s. The default tolerance suits values from
/// 0 to 1, so on a card's offset in pixels the spring runs about twice as
/// long as it looks.
const Tolerance _kSettleTolerance = Tolerance(distance: 0.5, velocity: 10);

/// The period's name between ‹ and ›, with [child] under it. A swipe on
/// either moves [child] with the finger, and [ghost] comes in from the edge
/// as the neighbouring period: left for the next period, right for the
/// previous one. The bar itself stays in place. Toward a period that has not
/// started, the card resists and springs back. A tap on the name opens
/// [showPeriodSheet].
class PeriodBar extends StatefulWidget {
  const PeriodBar({
    super.key,
    required this.period,
    required this.onChanged,
    required this.child,
    this.ghost,
    this.onDrag,
    this.now,
  });

  final Period period;
  final ValueChanged<Period> onChanged;

  /// The figures for [period]. They slide with the finger.
  final Widget child;

  /// A placeholder for the neighbouring period's figures, shown at the edge
  /// while [child] slides.
  final Widget? ghost;

  /// How far a drag has moved the card toward a period it can turn to, as a
  /// share of one page: 0 in place, 1 a full page. It follows the finger,
  /// and a cancelled drag's spring back. A turn does not report it: from
  /// the release on, the period has changed.
  final ValueChanged<double>? onDrag;

  /// Injectable clock, so the labels and the forward limit are testable.
  final DateTime? now;

  @override
  State<PeriodBar> createState() => _PeriodBarState();
}

class _PeriodBarState extends State<PeriodBar>
    with SingleTickerProviderStateMixin {
  /// The card's offset, in logical pixels. Negative is toward the next
  /// period.
  late final AnimationController _offset =
      AnimationController.unbounded(vsync: this)..addListener(_reportDrag);

  /// The finger's travel since the drag began, before the edge resists.
  double _drag = 0;

  /// One page of travel: the card's width and the gap to its neighbour.
  double _page = 0;

  /// The step of a turn that waits for its new period, else null.
  int? _turning;

  /// The old period's figures, while they slide out after a turn. They take
  /// the ghost's place, so the old card leaves as it was.
  Widget? _leaving;

  DateTime get _today => widget.now ?? DateTime.now();

  /// False when the next period has not started yet.
  bool get _hasNext => widget.period.isPastAt(_today);

  @override
  void didUpdateWidget(PeriodBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period == widget.period) return;
    final step = _turning;
    _turning = null;
    if (step == null || widget.period != oldWidget.period.shift(step)) {
      // A pick from the sheet: no slide.
      _offset.value = 0;
      _leaving = null;
      return;
    }
    // The new period's card is the neighbour that slides in: it takes the
    // neighbour's place and speed, and the old card slides out beside it.
    final velocity = _offset.velocity;
    _leaving = oldWidget.child;
    _offset.value += step * _page;
    _settle(0, velocity).then((_) {
      if (mounted) setState(() => _leaving = null);
    });
  }

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _reportDrag() {
    final onDrag = widget.onDrag;
    if (onDrag == null || _turning != null || _leaving != null || _page == 0) {
      return;
    }
    final dx = _offset.value;
    // Toward a period that has not started, nothing will change.
    final blocked = dx < 0 && !_hasNext;
    onDrag(blocked ? 0 : (dx.abs() / _page).clamp(0.0, 1.0));
  }

  /// A finger can catch the card while it settles.
  void _dragStart(DragStartDetails details) {
    _offset.stop();
    _leaving = null;
    _drag = _offset.value;
  }

  void _dragUpdate(DragUpdateDetails details) {
    _drag += details.primaryDelta ?? 0;
    final blocked = _drag < 0 && !_hasNext;
    _offset.value = blocked ? -_rubberBand(-_drag) : _drag;
  }

  /// [distance] after the edge's resistance: it grows ever more slowly, and
  /// never reaches one page.
  double _rubberBand(double distance) =>
      (1 - 1 / (distance * _kRubberBand / _page + 1)) * _page;

  /// A fling steps in its own direction. A slow drag steps only if it went
  /// far enough.
  void _dragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final offset = _offset.value;
    final step = velocity.abs() >= _kSwipeVelocity
        ? (velocity < 0 ? 1 : -1)
        : (offset.abs() >= _page * _kCommitShare ? (offset < 0 ? 1 : -1) : 0);
    if (step == 0 || (step == 1 && !_hasNext)) {
      _settle(0, velocity);
      return;
    }
    _turn(step, velocity);
  }

  /// Springs the card to [target] from [velocity]. If a finger or a new
  /// spring stops it first, the future never completes.
  Future<void> _settle(double target, double velocity) async {
    await _offset.animateWith(
        SpringSimulation(_kSettleSpring, _offset.value, target, velocity,
            tolerance: _kSettleTolerance));
    // The spring stops within a tolerance of the target; land on it.
    _offset.value = target;
  }

  /// Starts to slide the neighbour [step] pages in, and reports its period
  /// at once, so its figures load while it slides. When the new period
  /// arrives, [didUpdateWidget] carries the slide on.
  void _turn(int step, [double velocity = 0]) {
    _turning = step;
    _settle(-step * _page, velocity);
    widget.onChanged(widget.period.shift(step));
  }

  @override
  Widget build(BuildContext context) {
    final period = widget.period;
    final label = periodLabel(period, _today);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: _dragStart,
      onHorizontalDragUpdate: _dragUpdate,
      onHorizontalDragEnd: _dragEnd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              AppIconButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Previous period',
                onPressed: () => _turn(-1),
              ),
              Expanded(
                child: InkWell(
                  borderRadius: AppRadius.smAll,
                  onTap: () async {
                    final picked = await showPeriodSheet(
                        context: context, current: period, now: widget.now);
                    if (picked != null) widget.onChanged(picked);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: AnimatedSwitcher(
                          duration: AppDuration.fast,
                          child: Text(
                            label,
                            key: ValueKey(label),
                            style: context.type.h2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_drop_down_rounded,
                        size: AppIconSize.lg,
                        color: context.colors.inkFaint,
                      ),
                    ],
                  ),
                ),
              ),
              AppIconButton(
                icon: Icons.chevron_right_rounded,
                tooltip: 'Next period',
                onPressed: _hasNext ? () => _turn(1) : null,
              ),
            ],
          ),
          AppSpacing.gapMd,
          LayoutBuilder(builder: (context, constraints) {
            _page = constraints.maxWidth + _kPageGap;
            return ClipRect(
              child: AnimatedBuilder(
                animation: _offset,
                child: widget.child,
                builder: (context, child) => _slide(child!),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// [child] at the card's offset, and the ghost one page behind it, on the
  /// side the card uncovers.
  Widget _slide(Widget child) {
    final dx = _offset.value;
    final ghost = _leaving ?? widget.ghost;
    return Stack(
      children: [
        Transform.translate(offset: Offset(dx, 0), child: child),
        if (ghost != null && dx != 0)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Transform.translate(
              offset: Offset(dx - dx.sign * _page, 0),
              child: ghost,
            ),
          ),
      ],
    );
  }
}

/// The name of [period]: "This month" for the current calendar unit, else
/// its dates, with "· monthly" for a window that repeats.
String periodLabel(Period period, DateTime now) {
  final range = period.range;
  return switch (period) {
    CalendarPeriod(:final unit) when range.contains(now) => switch (unit) {
        PeriodUnit.week => 'This week',
        PeriodUnit.month => 'This month',
        PeriodUnit.year => 'This year',
        PeriodUnit.fy => 'This FY',
      },
    CalendarPeriod(:final unit) => switch (unit) {
        PeriodUnit.week => 'Week of ${Fmt.dayMonth(range.start)}',
        PeriodUnit.month => Fmt.monthYear(range.start),
        PeriodUnit.year => '${range.start.year}',
        PeriodUnit.fy =>
          'FY ${range.start.year}–${'${range.end.year % 100}'.padLeft(2, '0')}',
      },
    MonthlyWindow() => '${Fmt.range(range)} · monthly',
    FixedPeriod() => Fmt.range(range),
  };
}
