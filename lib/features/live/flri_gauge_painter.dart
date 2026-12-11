import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Radial FLRI gauge (0-100, banded colors, animated needle) with readout
/// placed cleanly below the arc so large system font scales never overlap.
class FlriGauge extends StatelessWidget {
  const FlriGauge({
    super.key,
    required this.value,
    this.worstZoneLabel,
    this.size = 200,
  });

  final double value;
  final String? worstZoneLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.clamp(0, 100)),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double animatedVal, _) {
        final Color bandColor = AppColors.riskBandColor(animatedVal);
        final String bandLabel = animatedVal > 65
            ? 'HIGH'
            : animatedVal >= 35
                ? 'MODERATE'
                : 'LOW';
        final double arcHeight = size * 0.56;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: size,
              height: arcHeight,
              child: CustomPaint(
                size: Size(size, arcHeight),
                painter: _FlriGaugePainter(
                  value: animatedVal,
                  trackColor: theme.colorScheme.surfaceContainerHighest,
                  needleColor: theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              animatedVal.toStringAsFixed(0),
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: bandColor,
                height: 1.05,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'FLRI • $bandLabel',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: bandColor,
              ),
            ),
            if (worstZoneLabel != null) ...<Widget>[
              const SizedBox(height: 2),
              Text(
                'Peak: $worstZoneLabel',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _FlriGaugePainter extends CustomPainter {
  _FlriGaugePainter({
    required this.value,
    required this.trackColor,
    required this.needleColor,
  });

  final double value;
  final Color trackColor;
  final Color needleColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height * 0.84);
    final double radius = math.min(size.width * 0.42, size.height * 0.74);
    const double startAngle = math.pi * 0.90;
    const double totalSweep = math.pi * 1.20;
    const double strokeW = 14.0;

    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    // Background track
    final Paint bgPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, totalSweep, false, bgPaint);

    // Banded segments: Low (0-35), Moderate (35-65), High (65-100)
    void drawBand(double fromFrac, double toFrac, Color c) {
      final Paint p = Paint()
        ..color = c
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        rect,
        startAngle + totalSweep * fromFrac,
        totalSweep * (toFrac - fromFrac),
        false,
        p,
      );
    }

    drawBand(0.0, 0.35, AppColors.riskLow.withValues(alpha: 0.85));
    drawBand(0.35, 0.65, AppColors.riskModerate.withValues(alpha: 0.90));
    drawBand(0.65, 1.0, AppColors.riskHigh.withValues(alpha: 0.90));

    // Needle
    final double frac = (value / 100.0).clamp(0.0, 1.0);
    final double angle = startAngle + totalSweep * frac;
    final Offset tip = Offset(
      center.dx + (radius - 10) * math.cos(angle),
      center.dy + (radius - 10) * math.sin(angle),
    );
    final Paint needlePaint = Paint()
      ..color = needleColor
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, tip, needlePaint);
    canvas.drawCircle(center, 6, Paint()..color = needleColor);
  }

  @override
  bool shouldRepaint(covariant _FlriGaugePainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.needleColor != needleColor;
}
