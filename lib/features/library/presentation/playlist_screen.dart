import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/models/playlist.dart';
import '../../../shared/models/track.dart';
import '../../../shared/widgets/track_tile.dart';
import '../../player/presentation/player_providers.dart';
import 'library_providers.dart';
import 'widgets/playlist_form_sheet.dart';

/// Playlist page with its tracks, playback and edit, delete and remove actions.
class PlaylistScreen extends ConsumerWidget {
  const PlaylistScreen({super.key, required this.id});

  final int id;

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Playlist playlist,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: 'حذف پلی‌لیست',
      message: '«${playlist.name}» برای همیشه حذف شود؟',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(playlistsProvider.notifier).delete(id);
      if (!context.mounted) return;
      AppSnackbar.info(context, 'پلی‌لیست حذف شد.');
      context.pop();
    } on Object catch (e) {
      if (context.mounted) AppSnackbar.error(context, e);
    }
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, Track t) async {
    try {
      await ref.read(playlistsProvider.notifier).removeTrack(id, t);
      if (context.mounted) AppSnackbar.info(context, 'از پلی‌لیست حذف شد.');
    } on Object catch (e) {
      if (context.mounted) AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(playlistDetailProvider(id));
    final playlist = detail.value?.playlist;

    return Scaffold(
      appBar: AppBar(
        title: Text(playlist?.name ?? 'پلی‌لیست'),
        actions: [
          if (playlist != null) ...[
            IconButton(
              tooltip: 'ویرایش',
              icon: const Icon(AppIcons.pencilSimple),
              onPressed: () => showPlaylistForm(context, existing: playlist),
            ),
            IconButton(
              tooltip: 'حذف',
              icon: const Icon(AppIcons.trash, color: AppColors.danger),
              onPressed: () => _delete(context, ref, playlist),
            ),
          ],
        ],
      ),
      body: detail.when(
        skipLoadingOnRefresh: true,
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(playlistDetailProvider(id)),
        ),
        data: (d) => RefreshIndicator(
          onRefresh: () => ref.refresh(playlistDetailProvider(id).future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 16,
            ),
            children: [
              _Header(
                detail: d,
                onPlay: () =>
                    ref.read(playbackControllerProvider).playQueue(d.tracks, 0),
              ),
              if (d.tracks.isEmpty)
                const EmptyView(
                  icon: AppIcons.musicNotesPlus,
                  title: 'این پلی‌لیست خالی است',
                  message: 'از منوی ⋮ کنار هر آهنگ، آن را به اینجا اضافه کنید.',
                ),
              for (var i = 0; i < d.tracks.length; i++)
                TrackTile(
                  track: d.tracks[i],
                  onTap: () => ref
                      .read(playbackControllerProvider)
                      .playQueue(d.tracks, i),
                  onRemoveFromPlaylist: () =>
                      _remove(context, ref, d.tracks[i]),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.detail, required this.onPlay});

  final PlaylistDetail detail;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = detail.playlist;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.muted,
              borderRadius: AppTheme.borderRadius,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              AppIcons.playlistFill,
              size: 44,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (p.description.isNotEmpty)
                  Text(
                    p.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedForeground,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  '${detail.tracks.length} آهنگ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(120, 40),
                  ),
                  onPressed: detail.tracks.isEmpty ? null : onPlay,
                  icon: const Icon(AppIcons.playFill, size: 18),
                  label: const Text('پخش'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
