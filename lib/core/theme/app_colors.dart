import 'package:flutter/material.dart';

/// Semantic & brand color palette for the Adaptive Smart Insole app
/// (Teal / Indigo Material 3 palette with accessible risk-band colors).
class AppColors {
  AppColors._();

  // Brand
  static const Color primaryTeal = Color(0xFF0D9488);
  static const Color primaryTealDark = Color(0xFF2DD4BF);
  static const Color secondaryIndigo = Color(0xFF4F46E5);
  static const Color secondaryIndigoDark = Color(0xFF818CF8);

  // Risk bands (Low < 35, Moderate 35-65, High > 65)
  static const Color riskLow = Color(0xFF10B981);
  static const Color riskModerate = Color(0xFFF59E0B);
  static const Color riskHigh = Color(0xFFEF4444);

  // Heatmap ramp: teal -> green -> yellow -> orange -> red
  static const List<Color> heatmapRamp = <Color>[
    Color(0xFF0D9488), // 0.00 teal
    Color(0xFF22C55E), // 0.25 green
    Color(0xFFEAB308), // 0.50 yellow
    Color(0xFFF97316), // 0.75 orange
    Color(0xFFEF4444), // 1.00 red
  ];

  // Surfaces
  static const Color lightBackground = Color(0xFFF4F7F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFE8EEF2);

  static const Color darkBackground = Color(0xFF0B1117);
  static const Color darkSurface = Color(0xFF131C26);
  static const Color darkSurfaceVariant = Color(0xFF1C2836);

  /// Interpolates smoothly along [heatmapRamp] for normalized value [0, 1].
  static Color heatmapColor(double t) {
    final double clamped = t.clamp(0.0, 1.0);
    final int segments = heatmapRamp.length - 1;
    final double scaled = clamped * segments;
    final int idx = scaled.floor().clamp(0, segments - 1);
    final double localT = scaled - idx;
    return Color.lerp(heatmapRamp[idx], heatmapRamp[idx + 1], localT)!;
  }

  static Color riskBandColor(double score) {
    if (score > 65.0) return riskHigh;
    if (score >= 35.0) return riskModerate;
    return riskLow;
  }
}
