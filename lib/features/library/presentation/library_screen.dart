import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/digits.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/models/playlist.dart';
import '../../../shared/widgets/track_tile.dart';
import '../../player/presentation/player_providers.dart';
import 'library_providers.dart';
import 'widgets/playlist_form_sheet.dart';

/// Library tab with the user's playlists and liked tracks.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _Segments(
              labels: const ['پلی‌لیست‌ها', 'علاقه‌مندی‌ها'],
              selected: _segment,
              onChanged: (i) => setState(() => _segment = i),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _segment,
              children: const [_PlaylistsList(), _FavoritesList()],
            ),
          ),
        ],
      ),
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments({
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppTheme.borderRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: Material(
                  color: i == selected ? AppColors.muted : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTheme.radius - 2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppTheme.radius - 2),
                    onTap: () => onChanged(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        labels[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: i == selected
                              ? AppColors.primary
                              : AppColors.mutedForeground,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

bool _nearEnd(ScrollNotification n) => n.metrics.extentAfter < 600;

class _PlaylistsList extends ConsumerWidget {
  const _PlaylistsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return playlists.when(
      loading: () => const LoadingView(),
      error: (e, _) =>
          ErrorView(error: e, onRetry: () => ref.invalidate(playlistsProvider)),
      data: (paged) => RefreshIndicator(
        onRefresh: () => ref.read(playlistsProvider.notifier).refresh(),
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (_nearEnd(n)) ref.read(playlistsProvider.notifier).loadMore();
            return false;
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(bottom: bottom + 16),
            children: [
              ListTile(
                leading: const _PlaylistArt(icon: AppIcons.plus),
                title: const Text('ساخت پلی‌لیست جدید'),
                onTap: () => showPlaylistForm(context),
              ),
              if (paged.items.isEmpty)
                const EmptyView(
                  icon: AppIcons.playlist,
                  title: 'هنوز پلی‌لیستی ندارید',
                  message: 'آهنگ‌های دلخواهتان را در پلی‌لیست جمع کنید.',
                ),
              for (final p in paged.items) _PlaylistTile(playlist: p),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaylistArt extends StatelessWidget {
  const _PlaylistArt({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.muted,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(icon, color: AppColors.primary, size: 22),
    );
  }
}

class _PlaylistTile extends ConsumerWidget {
  const _PlaylistTile({required this.playlist});

  final Playlist playlist;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmDialog(
      context,
      title: 'حذف پلی‌لیست',
      message: '«${playlist.name}» برای همیشه حذف شود؟',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(playlistsProvider.notifier).delete(playlist.id);
      if (context.mounted) AppSnackbar.info(context, 'پلی‌لیست حذف شد.');
    } on Object catch (e) {
      if (context.mounted) AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtitle = [
      toPersianDigits('${playlist.trackCount} آهنگ'),
      if (playlist.description.isNotEmpty) playlist.description,
    ].join(' · ');
    return ListTile(
      leading: const _PlaylistArt(icon: AppIcons.playlistFill),
      title: Text(playlist.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.mutedForeground),
      ),
      onTap: () => context.push(AppRoutes.playlist(playlist.id)),
      trailing: PopupMenuButton<String>(
        tooltip: 'گزینه‌ها',
        icon: const Icon(
          AppIcons.dotsThreeVertical,
          color: AppColors.mutedForeground,
        ),
        onSelected: (action) => action == 'edit'
            ? showPlaylistForm(context, existing: playlist)
            : _delete(context, ref),
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'edit', child: Text('ویرایش')),
          PopupMenuItem(
            value: 'delete',
            child: Text('حذف', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}

class _FavoritesList extends ConsumerWidget {
  const _FavoritesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return favorites.when(
      loading: () => const LoadingView(),
      error: (e, _) =>
          ErrorView(error: e, onRetry: () => ref.invalidate(favoritesProvider)),
      data: (paged) => RefreshIndicator(
        onRefresh: () => ref.read(favoritesProvider.notifier).refresh(),
        child: paged.items.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 48),
                  EmptyView(
                    icon: AppIcons.heart,
                    title: 'هنوز آهنگی را لایک نکرده‌اید',
                    message: 'با زدن ♡ کنار هر آهنگ، آن را اینجا ذخیره کنید.',
                  ),
                ],
              )
            : NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (_nearEnd(n)) {
                    ref.read(favoritesProvider.notifier).loadMore();
                  }
                  return false;
                },
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(bottom: bottom + 16),
                  itemCount: paged.items.length,
                  itemBuilder: (context, i) => TrackTile(
                    track: paged.items[i],
                    onTap: () => ref
                        .read(playbackControllerProvider)
                        .playQueue(paged.items, i),
                  ),
                ),
              ),
      ),
    );
  }
}
