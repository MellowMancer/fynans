import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_accent.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/common.dart';

/// The wheel's outer size.
const _wheelSize = 240.0;

/// The width of the coloured ring.
const _ringWidth = 32.0;

/// The size of the dot that marks the picked hue on the ring.
const _thumbSize = 28.0;

/// The width of the thumb's outline.
const _thumbLine = 3.0;

/// How many colours the ring blends between, one per this many degrees.
const _ringStep = 5;

/// How far a screen reader's increase or decrease moves the hue.
const _semanticsStep = 15.0;

/// Opens a sheet with a hue wheel at [initial]. Returns the picked hue, or
/// null if the user cancels.
Future<double?> showHueWheelSheet(BuildContext context, double initial) =>
    showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _HueWheelSheet(initial: initial),
    );

class _HueWheelSheet extends StatefulWidget {
  const _HueWheelSheet({required this.initial});

  final double initial;

  @override
  State<_HueWheelSheet> createState() => _HueWheelSheetState();
}

class _HueWheelSheetState extends State<_HueWheelSheet> {
  late double _hue = widget.initial;

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: 'Custom accent',
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        // Centred across the sheet, and only as tall as its content.
        child: Center(
          heightFactor: 1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HueWheel(
                  hue: _hue, onChanged: (hue) => setState(() => _hue = hue)),
              AppSpacing.gapLg,
              Text(
                // The ring skips the hues of green and red, which mean money
                // in and danger.
                'Greens and reds stay for money in and warnings.',
                style: context.type.small,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      actions: AppSheetActions(
        secondaryLabel: 'Cancel',
        onSecondary: () => Navigator.pop(context),
        primaryLabel: 'Use this colour',
        onPrimary: () => Navigator.pop(context, _hue),
      ),
    );
  }
}

/// A ring of accent colours round the hue circle, with the accent for [hue]
/// in the middle. A tap or a drag on it picks a hue.
class HueWheel extends StatelessWidget {
  const HueWheel({super.key, required this.hue, required this.onChanged});

  /// The picked HCT hue, in degrees.
  final double hue;
  final ValueChanged<double> onChanged;

  void _pick(Offset position) {
    const centre = Offset(_wheelSize / 2, _wheelSize / 2);
    final delta = position - centre;
    onChanged((math.atan2(delta.dy, delta.dx) * 180 / math.pi + 360) % 360);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final angle = hue * math.pi / 180;
    const radius = (_wheelSize - _ringWidth) / 2;
    final up = (hue + _semanticsStep) % 360;
    final down = (hue - _semanticsStep + 360) % 360;
    String degrees(double value) => '${value.round()} degrees';
    return Semantics(
      label: 'Hue',
      value: degrees(hue),
      increasedValue: degrees(up),
      decreasedValue: degrees(down),
      onIncrease: () => onChanged(up),
      onDecrease: () => onChanged(down),
      child: GestureDetector(
        onPanDown: (details) => _pick(details.localPosition),
        onPanUpdate: (details) => _pick(details.localPosition),
        child: SizedBox.square(
          dimension: _wheelSize,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // The colours that the accent really takes, so the green
                    // and red gaps show as flat stretches.
                    gradient: SweepGradient(colors: [
                      for (var h = 0; h <= 360; h += _ringStep)
                        AppAccent.fromHue(h.toDouble()).base,
                    ]),
                  ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(_ringWidth),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppAccent.fromHue(hue).base,
                    ),
                  ),
                ),
              ),
              Positioned(
                left:
                    _wheelSize / 2 + radius * math.cos(angle) - _thumbSize / 2,
                top: _wheelSize / 2 + radius * math.sin(angle) - _thumbSize / 2,
                child: Container(
                  width: _thumbSize,
                  height: _thumbSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.onFill, width: _thumbLine),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
