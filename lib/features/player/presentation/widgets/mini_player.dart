import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/cover_image.dart';
import '../player_providers.dart';

/// Compact now-playing bar shown at the top of the tabs while a track is loaded.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(currentTrackProvider).value;
    if (track == null) return const SizedBox.shrink();

    final controller = ref.read(playbackControllerProvider);
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(AppRoutes.player),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _MiniProgress(),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
              child: Row(
                children: [
                  CoverImage(url: track.coverUrl, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          track.artist,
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
                  const _MiniTime(),
                  const _PlayPauseButton(),
                  IconButton(
                    tooltip: 'بعدی',
                    onPressed: controller.next,
                    icon: const Icon(AppIcons.skipForwardFill, size: 22),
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

class _MiniProgress extends ConsumerWidget {
  const _MiniProgress();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(
      positionDataProvider.select((p) => p.value?.progress ?? 0),
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 2,
        backgroundColor: AppColors.border,
        color: AppColors.primary,
      ),
    );
  }
}

class _MiniTime extends ConsumerWidget {
  const _MiniTime();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(positionDataProvider).value;
    if (data == null || data.duration == Duration.zero) {
      return const SizedBox.shrink();
    }
    return Text(
      '${formatDuration(data.position)} / ${formatDuration(data.duration)}',
      textDirection: TextDirection.ltr,
      style: const TextStyle(
        fontFamily: AppTheme.monoFontFamily,
        fontSize: 11,
        color: AppColors.mutedForeground,
      ),
    );
  }
}

class _PlayPauseButton extends ConsumerWidget {
  const _PlayPauseButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playerStateProvider).value;
    final loading =
        state?.processingState == ProcessingState.loading ||
        state?.processingState == ProcessingState.buffering;
    final playing = state?.playing ?? false;
    if (loading && playing) {
      return const SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return IconButton(
      tooltip: playing ? 'توقف' : 'پخش',
      onPressed: ref.read(playbackControllerProvider).togglePlay,
      icon: Icon(playing ? AppIcons.pauseFill : AppIcons.playFill, size: 24),
    );
  }
}
