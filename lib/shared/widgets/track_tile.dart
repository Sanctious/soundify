import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../features/player/presentation/player_providers.dart';
import '../models/track.dart';
import 'cover_image.dart';
import 'like_button.dart';
import 'now_playing_bars.dart';
import 'track_actions.dart';

/// List row for a track with like and action buttons; highlights itself while
/// it is the current track.
class TrackTile extends ConsumerWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    this.onRemoveFromPlaylist,
  });

  final Track track;
  final VoidCallback onTap;
  final VoidCallback? onRemoveFromPlaylist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCurrent = ref.watch(
      currentTrackProvider.select((t) => t.value?.id == track.id),
    );
    final playing = ref.watch(
      playerStateProvider.select((s) => s.value?.playing ?? false),
    );
    final theme = Theme.of(context);
    final subtitle = [
      track.artist,
      track.album,
    ].where((s) => s.isNotEmpty).join(' · ');

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 8),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                CoverImage(url: track.coverUrl, size: 48),
                if (isCurrent)
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    alignment: Alignment.center,
                    child: NowPlayingBars(playing: playing),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isCurrent ? AppColors.primary : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatDuration(track.duration),
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                fontFamily: AppTheme.monoFontFamily,
                fontSize: 12,
                color: AppColors.mutedForeground,
              ),
            ),
            LikeButton(track: track, size: 20),
            IconButton(
              tooltip: 'گزینه‌ها',
              visualDensity: VisualDensity.compact,
              onPressed: () => showTrackActions(
                context,
                track,
                onRemove: onRemoveFromPlaylist,
              ),
              icon: const Icon(
                AppIcons.dotsThreeVertical,
                size: 20,
                color: AppColors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
