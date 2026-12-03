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

  static const _bounds = Rect.fromLTRB(27, 26, 82, 82);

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

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(48, 70)
        ..lineTo(48, 30)
        ..cubicTo(56, 30, 58, 40, 64, 40)
        ..cubicTo(70, 40, 72, 32, 76, 32),
      stroke,
    );

    canvas
      ..save()
      ..translate(39, 71)
      ..rotate(-18 * math.pi / 180)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: 22, height: 18),
        Paint()..color = color,
      )
      ..restore()
      ..drawCircle(const Offset(76, 32), 5, Paint()..color = AppColors.accent)
      ..drawCircle(const Offset(76, 32), 5, stroke..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(_AppLogoPainter oldDelegate) => oldDelegate.color != color;
}
