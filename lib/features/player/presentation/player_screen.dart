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
  double? _dragFraction;

  double _fractionAt(double dx, double width) => (dx / width).clamp(0.0, 1.0);

  void _seekTo(double fraction, Duration duration) {
    ref.read(playbackControllerProvider).seek(duration * fraction);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(positionDataProvider).value;
    final duration = data?.duration ?? Duration.zero;
    final totalMs = duration.inMilliseconds;
    final enabled = totalMs > 0;
    final played = enabled
        ? (data!.position.inMilliseconds / totalMs).clamp(0.0, 1.0)
        : 0.0;
    final buffered = enabled
        ? (data!.buffered.inMilliseconds / totalMs).clamp(0.0, 1.0)
        : 0.0;
    final fraction = _dragFraction ?? played;
    const timeStyle = TextStyle(
      fontFamily: AppTheme.monoFontFamily,
      fontSize: 12,
      color: AppColors.mutedForeground,
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: enabled
                    ? (d) => _seekTo(
                        _fractionAt(d.localPosition.dx, width),
                        duration,
                      )
                    : null,
                onHorizontalDragStart: enabled
                    ? (d) => setState(
                        () => _dragFraction = _fractionAt(
                          d.localPosition.dx,
                          width,
                        ),
                      )
                    : null,
                onHorizontalDragUpdate: enabled
                    ? (d) => setState(
                        () => _dragFraction = _fractionAt(
                          d.localPosition.dx,
                          width,
                        ),
                      )
                    : null,
                onHorizontalDragEnd: enabled
                    ? (_) {
                        _seekTo(_dragFraction ?? played, duration);
                        setState(() => _dragFraction = null);
                      }
                    : null,
                child: SizedBox(
                  height: 32,
                  width: width,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: _dragFraction == null ? 0 : 1),
                    duration: const Duration(milliseconds: 120),
                    builder: (context, active, _) => CustomPaint(
                      painter: _SeekBarPainter(
                        played: fraction,
                        buffered: buffered,
                        active: active,
                        enabled: enabled,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formatDuration(duration * fraction), style: timeStyle),
                Text(formatDuration(duration), style: timeStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints the seek track with buffered and played segments and a square thumb.
///
/// [active] (0..1) grows the track and thumb while the user drags.
class _SeekBarPainter extends CustomPainter {
  const _SeekBarPainter({
    required this.played,
    required this.buffered,
    required this.active,
    required this.enabled,
  });

  final double played;
  final double buffered;
  final double active;
  final bool enabled;

  @override
  void paint(Canvas canvas, Size size) {
    final trackHeight = 6 + 2 * active;
    final thumbSize = 14 + 4 * active;
    final inset = thumbSize / 2;
    final width = size.width - inset * 2;
    final top = (size.height - trackHeight) / 2;
    const radius = Radius.circular(3);

    RRect segment(double from, double to) => RRect.fromLTRBR(
      inset + width * from,
      top,
      inset + width * to,
      top + trackHeight,
      radius,
    );

    canvas
      ..drawRRect(segment(0, 1), Paint()..color = AppColors.muted)
      ..drawRRect(segment(0, buffered), Paint()..color = AppColors.border)
      ..drawRRect(
        segment(0, played),
        Paint()..color = enabled ? AppColors.primary : AppColors.borderStrong,
      );

    if (!enabled) return;
    final center = Offset(inset + width * played, size.height / 2);
    final thumb = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: thumbSize, height: thumbSize),
      const Radius.circular(AppTheme.radius - 2),
    );
    canvas
      ..drawRRect(thumb.inflate(2), Paint()..color = AppColors.background)
      ..drawRRect(thumb, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(_SeekBarPainter old) =>
      old.played != played ||
      old.buffered != buffered ||
      old.active != active ||
      old.enabled != enabled;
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
