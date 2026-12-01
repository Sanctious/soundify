import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/cover_image.dart';
import '../../../shared/widgets/like_button.dart';
import '../../../shared/widgets/now_playing_bars.dart';
import 'player_providers.dart';

/// Fullscreen player with cover, equalizer animation, seek bar and controls.
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(currentTrackProvider).value;
    final playing = ref.watch(
      playerStateProvider.select((s) => s.value?.playing ?? false),
    );
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'بستن',
          icon: const Icon(AppIcons.caretDown),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('در حال پخش'),
      ),
      body: track == null
          ? const Center(child: Text('آهنگی در حال پخش نیست'))
          : SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cover = (constraints.maxWidth - 48).clamp(160.0, 360.0);
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        Stack(
                          children: [
                            CoverImage(
                              url: track.coverUrl,
                              size: cover,
                              radius: AppTheme.radius,
                            ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.background.withValues(
                                    alpha: 0.7,
                                  ),
                                  borderRadius: AppTheme.borderRadius,
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: LikeButton(track: track, size: 24),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    track.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    [
                                      track.artist,
                                      track.album,
                                    ].where((s) => s.isNotEmpty).join(' · '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.mutedForeground,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            NowPlayingBars(playing: playing, size: 28, bars: 5),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const _SeekBar(),
                        const SizedBox(height: 12),
                        const _Controls(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _SeekBar extends ConsumerStatefulWidget {
  const _SeekBar();

  @override
  ConsumerState<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends ConsumerState<_SeekBar> {
  double? _dragMs;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(positionDataProvider).value;
    final duration = data?.duration ?? Duration.zero;
    final maxMs = duration.inMilliseconds.toDouble();
    final positionMs = (data?.position.inMilliseconds ?? 0).toDouble();
    final bufferedMs = (data?.buffered.inMilliseconds ?? 0).toDouble();
    final value = (_dragMs ?? positionMs).clamp(0.0, maxMs <= 0 ? 0.0 : maxMs);
    const timeStyle = TextStyle(
      fontFamily: AppTheme.monoFontFamily,
      fontSize: 12,
      color: AppColors.mutedForeground,
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.border,
              secondaryActiveTrackColor: AppColors.borderStrong,
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.12),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              trackShape: const RectangularSliderTrackShape(),
            ),
            child: Slider(
              max: maxMs <= 0 ? 1 : maxMs,
              value: maxMs <= 0 ? 0 : value,
              secondaryTrackValue: maxMs <= 0
                  ? 0
                  : bufferedMs.clamp(0.0, maxMs),
              onChanged: maxMs <= 0 ? null : (v) => setState(() => _dragMs = v),
              onChangeEnd: (v) {
                ref
                    .read(playbackControllerProvider)
                    .seek(Duration(milliseconds: v.round()));
                setState(() => _dragMs = null);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatDuration(Duration(milliseconds: value.round())),
                  style: timeStyle,
                ),
                Text(formatDuration(duration), style: timeStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Controls extends ConsumerWidget {
  const _Controls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(playbackControllerProvider);
    final state = ref.watch(playerStateProvider).value;
    final playing = state?.playing ?? false;
    final buffering =
        playing &&
        (state?.processingState == ProcessingState.loading ||
            state?.processingState == ProcessingState.buffering);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            tooltip: 'قبلی',
            iconSize: 32,
            onPressed: controller.previous,
            icon: const Icon(AppIcons.skipBackFill),
          ),
          const SizedBox(width: 24),
          SizedBox.square(
            dimension: 68,
            child: FilledButton(
              style: FilledButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size.square(68),
              ),
              onPressed: controller.togglePlay,
              child: buffering
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primaryForeground,
                      ),
                    )
                  : Icon(
                      playing ? AppIcons.pauseFill : AppIcons.playFill,
                      size: 30,
                    ),
            ),
          ),
          const SizedBox(width: 24),
          IconButton(
            tooltip: 'بعدی',
            iconSize: 32,
            onPressed: controller.next,
            icon: const Icon(AppIcons.skipForwardFill),
          ),
        ],
      ),
    );
  }
}
