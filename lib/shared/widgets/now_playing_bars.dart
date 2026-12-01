import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Animated equalizer bars indicating active playback.
///
/// Each bar mixes waves with whole cycles per loop, so the animation repeats
/// without a visible jump.
class NowPlayingBars extends StatefulWidget {
  const NowPlayingBars({
    super.key,
    required this.playing,
    this.size = 16,
    this.bars = 3,
    this.color = AppColors.primary,
  });

  final bool playing;
  final double size;
  final int bars;
  final Color color;

  @override
  State<NowPlayingBars> createState() => _NowPlayingBarsState();
}

class _NowPlayingBarsState extends State<NowPlayingBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  static const List<int> _cycles = [2, 3, 1, 4, 2];

  @override
  void initState() {
    super.initState();
    if (widget.playing) _controller.repeat();
  }

  @override
  void didUpdateWidget(NowPlayingBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.playing && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barWidth = widget.size / (widget.bars * 2 - 1);
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          textDirection: TextDirection.ltr,
          children: List.generate(widget.bars, (i) {
            final t = _controller.value * 2 * math.pi;
            final wave =
                0.6 * math.sin(t * _cycles[i % _cycles.length] + i * 1.3) +
                0.4 * math.sin(t * _cycles[(i + 2) % _cycles.length] + i * 0.7);
            final level = widget.playing ? 0.3 + 0.35 * (1 + wave) : 0.3;
            return Container(
              width: barWidth,
              height: widget.size * level,
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(1),
              ),
            );
          }),
        ),
      ),
    );
  }
}
