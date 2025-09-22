import 'dart:math';
import 'package:flutter/material.dart';
import 'app_theme.dart';

class ShapeBackdrop extends StatelessWidget {
  const ShapeBackdrop({super.key, this.seed = 7});
  final int seed;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ShapePainter(seed: seed),
      child: const SizedBox.expand(),
    );
  }
}

class _ShapePainter extends CustomPainter {
  _ShapePainter({required this.seed});
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(seed);
    final paints = [
      Paint()..color = AppColors.primary.withValues(alpha: .09),
      Paint()..color = AppColors.accent.withValues(alpha: .10),
      Paint()..color = Colors.white.withValues(alpha: .10),
    ];

    // soft circles
    for (int i = 0; i < 6; i++) {
      final r = size.width * (.10 + rnd.nextDouble() * .15); // radius
      final dx = rnd.nextDouble() * size.width;
      final dy = rnd.nextDouble() * size.height * .9;
      canvas.drawCircle(Offset(dx, dy), r, paints[i % paints.length]);
    }

    // organic rounded rects
    for (int i = 0; i < 3; i++) {
      final w = size.width * (.25 + rnd.nextDouble() * .25);
      final h = size.height * (.08 + rnd.nextDouble() * .10);
      final dx = rnd.nextDouble() * (size.width - w);
      final dy = rnd.nextDouble() * (size.height * .6 - h);
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(dx, dy, w, h),
        Radius.circular(24 + rnd.nextDouble() * 32),
      );
      canvas.drawRRect(r, paints[(i + 1) % paints.length]);
    }
  }

  @override
  bool shouldRepaint(covariant _ShapePainter oldDelegate) =>
      oldDelegate.seed != seed;
}
