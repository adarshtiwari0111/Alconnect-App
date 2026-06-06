import 'dart:math' as math;

import 'package:alconnect/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Branded onboarding backdrop — gradient mesh with soft accent orbs.
class GetStartedBackground extends StatelessWidget {
  const GetStartedBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1E293B),
            Color(0xFF0F172A),
            Color(0xFF1C1410),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: CustomPaint(
        painter: _GetStartedBackgroundPainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _GetStartedBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void drawOrb({
      required Offset center,
      required double radius,
      required Color color,
    }) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.38),
            color.withValues(alpha: 0.12),
            color.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    drawOrb(
      center: Offset(w * 0.88, h * 0.12),
      radius: w * 0.55,
      color: AppColors.primary,
    );
    drawOrb(
      center: Offset(w * 0.05, h * 0.42),
      radius: w * 0.48,
      color: AppColors.accent,
    );
    drawOrb(
      center: Offset(w * 0.72, h * 0.78),
      radius: w * 0.42,
      color: AppColors.secondary,
    );

    // Subtle diagonal highlight band
    final bandPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.06),
          Colors.transparent,
          Colors.white.withValues(alpha: 0.03),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bandPaint);

    // Fine dot grid for depth
    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 1.2;
    const spacing = 28.0;
    for (var x = 0.0; x < w; x += spacing) {
      for (var y = 0.0; y < h; y += spacing) {
        final jitter = math.sin(x * 0.02 + y * 0.015) * 2;
        canvas.drawCircle(Offset(x, y + jitter), 1.1, dotPaint);
      }
    }

    // Bottom vignette for legibility over CTAs
    final vignette = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.15),
          Colors.black.withValues(alpha: 0.45),
        ],
        stops: const [0.5, 0.82, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), vignette);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
