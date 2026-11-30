import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../features/player/presentation/player_providers.dart';
import '../../features/player/presentation/widgets/mini_player.dart';

/// Tab scaffold: the active branch, the mini player and the navigation bar.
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

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: (i) => navigationShell.goBranch(
                i,
                initialLocation: i == navigationShell.currentIndex,
              ),
              destinations: [
                for (final tab in _tabs)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.active),
                    label: tab.label,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
