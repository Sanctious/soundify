import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Soundify mark: an eighth note whose flag is a sine wave ending in a dot.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 88, this.color = AppColors.primary});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _AppLogoPainter(color),
    );
  }
}

/// Paints the mark cropped to its bounds, in the launcher icon's 108-unit grid.
class _AppLogoPainter extends CustomPainter {
  const _AppLogoPainter(this.color);

  final Color color;

  static const _bounds = Rect.fromLTRB(34, 31, 74, 77);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _bounds.longestSide;
    canvas
      ..translate(
        (size.width - _bounds.width * scale) / 2,
        (size.height - _bounds.height * scale) / 2,
      )
      ..scale(scale)
      ..translate(-_bounds.left, -_bounds.top);

    final fill = Paint()..color = color;
    canvas
      ..drawPath(
        Path()
          ..moveTo(50.74, 67.39)
          ..lineTo(50.74, 37.33)
          ..cubicTo(54.74, 37.33, 54.74, 42.33, 58.74, 42.33)
          ..cubicTo(62.74, 42.33, 62.74, 37.33, 66.74, 37.33)
          ..lineTo(67.74, 37.33),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeJoin = StrokeJoin.round,
      )
      ..save()
      ..translate(44, 68.83)
      ..rotate(-20 * math.pi / 180)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: 20, height: 15),
        fill,
      )
      ..restore()
      ..drawCircle(const Offset(67.74, 37.33), 6, fill)
      ..drawCircle(
        const Offset(67.74, 37.33),
        3,
        Paint()..color = AppColors.accent,
      );
  }

  @override
  bool shouldRepaint(_AppLogoPainter oldDelegate) => oldDelegate.color != color;
}
