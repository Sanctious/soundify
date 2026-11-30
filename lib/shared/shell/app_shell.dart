import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../features/player/presentation/player_providers.dart';
import '../../features/player/presentation/widgets/mini_player.dart';

/// Tab scaffold with a compact icon-only tab bar on top and the now-playing card at the bottom.
///
/// Tab names appear as tooltips on long press.
///
/// The body extends behind the now-playing card, so screens pad their scroll
/// content by the bottom inset. The card hides while the keyboard is open.
///
/// Tab padding is derived from the scaffold body's [MediaQuery], which has the
/// keyboard inset already consumed, so tab scaffolds do not resize twice.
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
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      extendBody: true,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: _DockCard(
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
            ),
          ),
          Expanded(
            child: Builder(
              builder: (bodyContext) => MediaQuery.removePadding(
                context: bodyContext,
                removeTop: true,
                child: navigationShell,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Offstage(
        offstage: !hasTrack || keyboardOpen,
        child: const SafeArea(
          minimum: EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: _DockCard(child: MiniPlayer()),
        ),
      ),
    );
  }
}

/// Hosts the tab navigators in a swipeable [PageView] kept in sync with the shell.
///
/// Every tab stays alive offscreen so scroll positions and nested routes
/// survive switching.
class TabPager extends StatefulWidget {
  const TabPager({
    super.key,
    required this.currentIndex,
    required this.onPageChanged,
    required this.children,
  });

  final int currentIndex;
  final ValueChanged<int> onPageChanged;
  final List<Widget> children;

  @override
  State<TabPager> createState() => _TabPagerState();
}

class _TabPagerState extends State<TabPager> {
  late final PageController _controller = PageController(
    initialPage: widget.currentIndex,
  );
  bool _animating = false;

  @override
  void didUpdateWidget(TabPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    final page = _controller.hasClients ? _controller.page?.round() : null;
    if (widget.currentIndex != oldWidget.currentIndex &&
        page != widget.currentIndex) {
      _animating = true;
      _controller
          .animateToPage(
            widget.currentIndex,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() => _animating = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: _controller,
      onPageChanged: (i) {
        if (!_animating && i != widget.currentIndex) widget.onPageChanged(i);
      },
      children: [for (final child in widget.children) _KeepAlive(child: child)],
    );
  }
}

class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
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
