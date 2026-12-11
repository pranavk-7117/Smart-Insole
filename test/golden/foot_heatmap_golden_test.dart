import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_insole/domain/models/zone.dart';
import 'package:smart_insole/features/live/foot_heatmap_painter.dart';

void main() {
  testWidgets('FootHeatmapPainter golden test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: SizedBox(
              width: 220,
              height: 400,
              child: CustomPaint(
                painter: FootHeatmapPainter(
                  zoneIntensities: const <double>[0.90, 0.65, 0.35, 0.15, 0.50],
                  worstZone: ZoneId.bt,
                  copX: 0.58,
                  copY: 0.72,
                  copTrail: const <(double, double)>[
                    (0.45, 0.15),
                    (0.48, 0.45),
                    (0.55, 0.65),
                  ],
                  isLeftFoot: false,
                  pulsePhase: 0.4,
                  outlineColor: Colors.black87,
                  footFillColor: const Color(0xFFE8EEF2),
                  labelColor: Colors.black87,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await expectLater(
      find.byType(CustomPaint).last,
      matchesGoldenFile('foot_heatmap.png'),
    );
  });
}
