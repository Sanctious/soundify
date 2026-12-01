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
import '../../../shared/models/track.dart';
import '../../../shared/widgets/cover_image.dart';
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
        actions: [
          if (playlist != null)
            PopupMenuButton<String>(
              tooltip: 'گزینه‌ها',
              icon: const Icon(AppIcons.dotsThreeVertical),
              onSelected: (action) => action == 'edit'
                  ? showPlaylistForm(context, existing: playlist)
                  : _delete(context, ref, playlist),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('ویرایش')),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    'حذف پلی‌لیست',
                    style: TextStyle(color: AppColors.danger),
                  ),
                ),
              ],
            ),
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
                onAddSongs: () => context.go(AppRoutes.search),
              ),
              if (d.tracks.isEmpty)
                EmptyView(
                  icon: AppIcons.musicNotesPlus,
                  title: 'این پلی‌لیست خالی است',
                  message: 'در جست‌وجو، از منوی ⋮ کنار هر آهنگ آن را به اینجا اضافه کنید.',
                  action: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(160, 44),
                    ),
                    onPressed: () => context.go(AppRoutes.search),
                    icon: const Icon(AppIcons.magnifyingGlass, size: 18),
                    label: const Text('یافتن آهنگ'),
                  ),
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
  const _Header({
    required this.detail,
    required this.onPlay,
    required this.onAddSongs,
  });

  final PlaylistDetail detail;
  final VoidCallback onPlay;
  final VoidCallback onAddSongs;

  String get _meta {
    final count = detail.tracks.length;
    final minutes = detail.tracks
        .fold(Duration.zero, (sum, t) => sum + t.duration)
        .inMinutes;
    return toPersianDigits(
      count == 0 ? 'بدون آهنگ' : '$count آهنگ · $minutes دقیقه',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = detail.playlist;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        children: [
          _CoverMosaic(
            covers: detail.tracks
                .map((t) => t.coverUrl)
                .where((u) => u.isNotEmpty)
                .take(4)
                .toList(),
            size: 168,
          ),
          const SizedBox(height: 16),
          Text(
            p.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (p.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              p.description,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.mutedForeground,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            _meta,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: detail.tracks.isEmpty ? null : onPlay,
                  icon: const Icon(AppIcons.playFill, size: 18),
                  label: const Text('پخش'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onAddSongs,
                  icon: const Icon(AppIcons.plus, size: 18),
                  label: const Text('افزودن آهنگ'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Square artwork built from up to four track covers, or the playlist icon.
class _CoverMosaic extends StatelessWidget {
  const _CoverMosaic({required this.covers, required this.size});

  final List<String> covers;
  final double size;

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (covers.isEmpty) {
      body = const Center(
        child: Icon(AppIcons.playlistFill, size: 64, color: AppColors.primary),
      );
    } else if (covers.length < 4) {
      body = LayoutBuilder(
        builder: (context, constraints) => CoverImage(
          url: covers.first,
          size: constraints.maxWidth,
          radius: 0,
        ),
      );
    } else {
      body = LayoutBuilder(
        builder: (context, constraints) {
          final half = constraints.maxWidth / 2;
          return Wrap(
            children: [
              for (final url in covers)
                CoverImage(url: url, size: half, radius: 0),
            ],
          );
        },
      );
    }
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.muted,
        borderRadius: AppTheme.borderRadius,
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 24,
            spreadRadius: -6,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: body,
    );
  }
}
