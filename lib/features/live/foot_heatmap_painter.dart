import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/models/zone.dart';

enum HeatmapLayer {
  pressure('Pressure (u)'),
  exposure('Exposure (PEI60)'),
  arm('Risk Memory (ARM)'),
  risk('Risk (ρ)');

  const HeatmapLayer(this.label);
  final String label;
}

/// Interactive plantar foot heatmap with smooth radial-gradient blobs,
/// pulsing ring on worst zone, COP dot + fading trail, and left/right mirroring.
class FootHeatmap extends StatefulWidget {
  const FootHeatmap({
    super.key,
    required this.zoneIntensities,
    required this.worstZone,
    required this.copX,
    required this.copY,
    required this.copTrail,
    required this.isLeftFoot,
    this.showLabels = true,
  });

  /// Normalized 0..1 intensity per zone [BT, MF, LF, MID, HEEL].
  final List<double> zoneIntensities;
  final ZoneId worstZone;
  final double copX;
  final double copY;
  final List<(double x, double y)> copTrail;
  final bool isLeftFoot;
  final bool showLabels;

  @override
  State<FootHeatmap> createState() => _FootHeatmapState();
}

class _FootHeatmapState extends State<FootHeatmap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (BuildContext context, _) {
          return CustomPaint(
            painter: FootHeatmapPainter(
              zoneIntensities: widget.zoneIntensities,
              worstZone: widget.worstZone,
              copX: widget.copX,
              copY: widget.copY,
              copTrail: widget.copTrail,
              isLeftFoot: widget.isLeftFoot,
              pulsePhase: _pulseCtrl.value,
              outlineColor: theme.colorScheme.outline.withValues(alpha: 0.7),
              footFillColor: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.45),
              labelColor: theme.colorScheme.onSurface,
              showLabels: widget.showLabels,
            ),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class FootHeatmapPainter extends CustomPainter {
  FootHeatmapPainter({
    required this.zoneIntensities,
    required this.worstZone,
    required this.copX,
    required this.copY,
    required this.copTrail,
    required this.isLeftFoot,
    required this.pulsePhase,
    required this.outlineColor,
    required this.footFillColor,
    required this.labelColor,
    this.showLabels = true,
  });

  final List<double> zoneIntensities;
  final ZoneId worstZone;
  final double copX;
  final double copY;
  final List<(double x, double y)> copTrail;
  final bool isLeftFoot;
  final double pulsePhase;
  final Color outlineColor;
  final Color footFillColor;
  final Color labelColor;
  final bool showLabels;

  Offset _toCanvas(double nx, double ny, Size size) {
    // Domain coords: origin bottom-left, y toward toes.
    // Canvas coords: origin top-left, y downward.
    return Offset(nx * size.width, (1.0 - ny) * size.height);
  }

  Path _buildFootOutline(Size size) {
    // Organic anatomical right-foot silhouette in normalized [0..1] space
    // mirrored horizontally if isLeftFoot.
    Offset pt(double rx, double ny) {
      final double nx = isLeftFoot ? (1.0 - rx) : rx;
      return _toCanvas(nx, ny, size);
    }

    final Path path = Path();
    final Offset heelBottom = pt(0.46, 0.03);
    path.moveTo(heelBottom.dx, heelBottom.dy);

    // Lateral border up to 5th toe
    path.cubicTo(
      pt(0.24, 0.03).dx,
      pt(0.24, 0.03).dy,
      pt(0.20, 0.25).dx,
      pt(0.25, 0.25).dy,
      pt(0.22, 0.50).dx,
      pt(0.22, 0.50).dy,
    );
    path.cubicTo(
      pt(0.18, 0.70).dx,
      pt(0.18, 0.70).dy,
      pt(0.20, 0.83).dx,
      pt(0.20, 0.83).dy,
      pt(0.30, 0.88).dx,
      pt(0.30, 0.88).dy,
    );
    // Toe box arc to Big Toe
    path.cubicTo(
      pt(0.45, 0.96).dx,
      pt(0.45, 0.96).dy,
      pt(0.66, 0.98).dx,
      pt(0.66, 0.98).dy,
      pt(0.75, 0.90).dx,
      pt(0.75, 0.90).dy,
    );
    // Medial border down through arch to heel
    path.cubicTo(
      pt(0.78, 0.74).dx,
      pt(0.78, 0.74).dy,
      pt(0.62, 0.55).dx,
      pt(0.62, 0.55).dy,
      pt(0.58, 0.42).dx,
      pt(0.58, 0.42).dy,
    );
    path.cubicTo(
      pt(0.64, 0.22).dx,
      pt(0.64, 0.22).dy,
      pt(0.64, 0.05).dx,
      pt(0.64, 0.05).dy,
      heelBottom.dx,
      heelBottom.dy,
    );
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Path footPath = _buildFootOutline(size);

    canvas.drawPath(footPath, Paint()..color = footFillColor);

    canvas.save();
    canvas.clipPath(footPath);

    final double blobRadius = math.min(size.width, size.height) * 0.28;

    for (int i = 0; i < 5; i++) {
      final ZoneId zone = ZoneId.fromIndex(i);
      final (double zx, double zy) = zone.coordinates(isLeftFoot: isLeftFoot);
      final Offset center = _toCanvas(zx, zy, size);
      final double intensity = zoneIntensities[i].clamp(0.0, 1.0);
      if (intensity < 0.04) continue; // No blob when zone has no load
      final Color c = AppColors.heatmapColor(intensity);
      final double norm = ((intensity - 0.04) / 0.96).clamp(0.0, 1.0);

      final Paint blobPaint = Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            c.withValues(alpha: 0.15 + 0.78 * norm),
            c.withValues(alpha: 0.06 + 0.40 * norm),
            c.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: blobRadius));

      canvas.drawCircle(center, blobRadius, blobPaint);
    }

    // COP fading trail
    for (int i = 0; i < copTrail.length; i++) {
      final double frac = (i + 1) / math.max(1, copTrail.length);
      final Offset p = _toCanvas(copTrail[i].$1, copTrail[i].$2, size);
      canvas.drawCircle(
        p,
        2.5 + 2.5 * frac,
        Paint()..color = Colors.white.withValues(alpha: 0.15 + 0.45 * frac),
      );
    }

    canvas.restore();

    // Foot outline stroke
    canvas.drawPath(
      footPath,
      Paint()
        ..color = outlineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Pulsing ring on worst zone
    final (double wx, double wy) = worstZone.coordinates(
      isLeftFoot: isLeftFoot,
    );
    final Offset worstCenter = _toCanvas(wx, wy, size);
    final double ringR = 14.0 + 18.0 * pulsePhase;
    final Color worstColor = AppColors.heatmapColor(
      zoneIntensities[worstZone.idx].clamp(0.0, 1.0),
    );
    canvas.drawCircle(
      worstCenter,
      ringR,
      Paint()
        ..color = worstColor.withValues(alpha: (1.0 - pulsePhase) * 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Current COP dot
    final Offset copOffset = _toCanvas(copX, copY, size);
    canvas.drawCircle(copOffset, 7, Paint()..color = Colors.black54);
    canvas.drawCircle(copOffset, 5, Paint()..color = Colors.white);

    // Zone labels
    if (showLabels) {
      for (int i = 0; i < 5; i++) {
        final ZoneId z = ZoneId.fromIndex(i);
        final (double zx, double zy) = z.coordinates(isLeftFoot: isLeftFoot);
        final Offset c = _toCanvas(zx, zy, size);
        final TextPainter tp = TextPainter(
          text: TextSpan(
            text: z.code,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: labelColor.withValues(alpha: 0.85),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant FootHeatmapPainter old) =>
      old.pulsePhase != pulsePhase ||
      old.isLeftFoot != isLeftFoot ||
      old.worstZone != worstZone ||
      old.copX != copX ||
      old.copY != copY ||
      old.zoneIntensities != zoneIntensities;
}
