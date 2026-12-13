import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/accent/accent_cubit.dart';
import 'package:fynans/adapters/blocs/font/font_cubit.dart';
import 'package:fynans/adapters/blocs/theme/theme_cubit.dart';
import 'package:fynans/entities/accent_preference.dart';
import 'package:fynans/entities/font_preference.dart';
import 'package:fynans/entities/theme_preference.dart';
import 'package:fynans/ui/theme/app_accent.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/hue_wheel_sheet.dart';

/// The size of an accent swatch.
const _swatchSize = 40.0;

/// The width of the ring around the selected swatch.
const _swatchRing = 2.0;

/// How the app looks: light or dark, the accent colour and the fonts. Opened
/// from the drawer.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: AppSpacing.pageInsets,
        children: [
          _PillChoice<ThemePreference>(
            title: 'Appearance',
            options: const [
              (ThemePreference.system, 'Auto', Icons.brightness_auto_outlined),
              (ThemePreference.light, 'Light', Icons.light_mode_outlined),
              (ThemePreference.dark, 'Dark', Icons.dark_mode_outlined),
            ],
            selected: context.watch<ThemeCubit>().state,
            onSelect: context.read<ThemeCubit>().select,
          ),
          const _AccentChoice(),
          _PillChoice<FontPreference>(
            title: 'Font',
            options: const [
              (FontPreference.mono, 'Mono', null),
              (FontPreference.mixed, 'Mono + Sans', null),
              (FontPreference.sans, 'Sans', null),
            ],
            selected: context.watch<FontCubit>().state,
            onSelect: context.read<FontCubit>().select,
          ),
        ],
      ),
    );
  }
}

/// A titled row of pills, one per option; the selected one is filled.
class _PillChoice<T> extends StatelessWidget {
  const _PillChoice({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final String title;
  final List<(T, String, IconData?)> options;
  final T selected;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: title,
      children: [
        for (final (value, label, icon) in options)
          AppPill(
            label,
            icon: icon,
            tone: value == selected ? AppPillTone.accent : AppPillTone.outline,
            onTap: () => onSelect(value),
          ),
      ],
    );
  }
}

/// One swatch per accent, persisted through [AccentCubit]. The wallpaper
/// swatch shows the wallpaper's accent, and only where the device has one.
/// The custom swatch shows the custom hue and opens the hue wheel.
class _AccentChoice extends StatelessWidget {
  const _AccentChoice();

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<AccentCubit>();
    final hue = cubit.wallpaperHue;
    final choice = cubit.state;
    return _Section(
      title: 'Accent',
      children: [
        for (final preference in AccentPreference.values)
          if (preference != AccentPreference.wallpaper || hue != null)
            _Swatch(
              preference: preference,
              color: AppAccent.of(preference,
                      wallpaperHue: hue, customHue: choice.hue)
                  .base,
              selected: preference == choice.preference,
              onTap: preference == AccentPreference.custom
                  ? () => _pickHue(context, cubit)
                  : () => cubit.select(preference),
            ),
      ],
    );
  }
}

/// Opens the hue wheel at the custom hue, and selects the hue picked.
Future<void> _pickHue(BuildContext context, AccentCubit cubit) async {
  final hue = await showHueWheelSheet(context, cubit.state.hue);
  if (hue != null) await cubit.selectHue(hue);
}

/// A round swatch of [color]: a check when [selected], else an icon for the
/// wallpaper and custom choices.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.preference,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final AccentPreference preference;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = selected
        ? Icons.check
        : switch (preference) {
            AccentPreference.wallpaper => Icons.wallpaper,
            AccentPreference.custom => Icons.palette_outlined,
            _ => null,
          };
    return Semantics(
      button: true,
      selected: selected,
      label: preference.name,
      child: InkResponse(
        onTap: onTap,
        child: Container(
          width: _swatchSize,
          height: _swatchSize,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: selected
                ? Border.all(color: colors.ink, width: _swatchRing)
                : null,
          ),
          // Near-black reads on every accent, as on the cards.
          child: icon == null
              ? null
              : Icon(icon, size: AppIconSize.md, color: colors.onFill),
        ),
      ),
    );
  }
}

/// A section label over a wrapping row of [children].
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionLabel(title),
          AppSpacing.gapSm,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: children,
          ),
        ],
      ),
    );
  }
}
