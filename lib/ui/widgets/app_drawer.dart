import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/developer_mode/developer_mode_cubit.dart';
import 'package:fynans/ui/screens/settings_screen.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/common.dart';

/// The menu: Developer Mode, and links to Settings and About. The app's
/// sections are in the bottom bar.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      // Fills the screen when it fits, so the footer sits at the bottom, and
      // scrolls when it does not, on a short screen.
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.xxl,
                      AppSpacing.xl,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppSectionLabel('Menu', color: context.colors.accent),
                        AppSpacing.gapXs,
                        Text('Fynans', style: context.type.display),
                      ],
                    ),
                  ),
                  const Divider(),
                  const _DeveloperModeToggle(),
                  const Divider(),
                  _DrawerItem(
                    icon: Icons.tune,
                    label: 'Settings',
                    onTap: () {
                      final navigator = Navigator.of(context)..pop();
                      navigator.push(MaterialPageRoute<void>(
                          builder: (_) => const SettingsScreen()));
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.info_outline,
                    label: 'About',
                    onTap: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: MonoText.small('Device-local · no cloud sync'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Developer mode on or off, persisted through [DeveloperModeCubit].
class _DeveloperModeToggle extends StatelessWidget {
  const _DeveloperModeToggle();

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      title: Text('Developer Mode', style: context.type.bodyStrong),
      value: context.watch<DeveloperModeCubit>().state,
      onChanged: (on) => context.read<DeveloperModeCubit>().set(on),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: AppIconSize.lg, color: context.colors.inkMuted),
      title: Text(label, style: context.type.bodyStrong),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xxs,
      ),
    );
  }
}
