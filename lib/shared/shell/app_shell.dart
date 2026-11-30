import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../features/player/presentation/player_providers.dart';
import '../../features/player/presentation/widgets/mini_player.dart';

/// Tab scaffold with a floating mini player card and a compact icon-only tab bar.
///
/// Tab names appear as tooltips on long press.
///
/// The body extends behind the dock; screens pad their scroll content by the
/// bottom inset from [MediaQuery].
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _tabs = [
    (icon: AppIcons.house, active: AppIcons.houseFill, label: 'خانه'),
    (
      icon: AppIcons.magnifyingGlass,
      active: AppIcons.magnifyingGlassFill,
      label: 'جست‌وجو',
    ),
    (icon: AppIcons.books, active: AppIcons.booksFill, label: 'کتابخانه'),
    (icon: AppIcons.user, active: AppIcons.userFill, label: 'پروفایل'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(playbackErrorProvider, (_, next) {
      if (next.hasValue) {
        AppSnackbar.error(context, 'پخش این آهنگ ممکن نشد.');
      }
    });

    final hasTrack = ref.watch(
      currentTrackProvider.select((t) => t.value != null),
    );

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasTrack) ...[
              const _DockCard(child: MiniPlayer()),
              const SizedBox(height: 8),
            ],
            _DockCard(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < _tabs.length; i++)
                      _DockItem(
                        icon: _tabs[i].icon,
                        activeIcon: _tabs[i].active,
                        label: _tabs[i].label,
                        selected: navigationShell.currentIndex == i,
                        onTap: () => navigationShell.goBranch(
                          i,
                          initialLocation: i == navigationShell.currentIndex,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DockCard extends StatelessWidget {
  const _DockCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.dock,
        borderRadius: AppTheme.borderRadius,
        border: Border.all(color: AppColors.dockBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 28,
            spreadRadius: -6,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: AppTheme.borderRadius, child: child),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: IconButton(
        tooltip: label,
        onPressed: onTap,
        isSelected: selected,
        style: IconButton.styleFrom(
          fixedSize: const Size(52, 44),
          backgroundColor: selected ? AppColors.muted : Colors.transparent,
          foregroundColor: selected
              ? AppColors.primary
              : AppColors.mutedForeground,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(AppTheme.radius - 2),
            ),
          ),
        ),
        icon: Icon(selected ? activeIcon : icon, size: 22),
      ),
    );
  }
}
