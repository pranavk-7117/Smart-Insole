import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';

class HowItWorksScreen extends StatelessWidget {
  const HowItWorksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('How It Works')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Text(
            'Plain-Language Metric Glossary',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const _GlossaryCard(
            term: 'PEI (Pressure Exposure Index)',
            desc:
                'Measures cumulative gait-weighted pressure above your baseline threshold in Weighted Exposure Units (WEU). PEI60 tracks your rolling 60-minute load.',
          ),
          const _GlossaryCard(
            term: 'ARM (Adaptive Risk Memory, 0–100)',
            desc:
                'Captures lingering tissue fatigue. Builds up during high exposure (amplified by warmth or moisture) and decays faster when unloaded, with an 8-hour decay across sessions.',
          ),
          const _GlossaryCard(
            term: 'PRI (Pressure Recovery Index, 0–100)',
            desc:
                'Higher is better. Reflects how often and how recently a zone got genuine offloading breaks (u < 0.20) over the last 10 minutes.',
          ),
          const _GlossaryCard(
            term: 'PTR (Predictive Time-to-Risk, min)',
            desc:
                'Estimates how many minutes remain before your rolling stress budget runs out at your current loading pace. Shows "Stable" when load is below threshold.',
          ),
          const _GlossaryCard(
            term: 'FLRI (Foot Loading Risk Index, 0–100)',
            desc:
                'Overall foot risk score combining the worst zone (never averaged away) with the average of the other four zones. Low < 35, Moderate 35–65, High > 65.',
          ),
          const SizedBox(height: 16),
          Text(
            'System Flowcharts',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const _VectorFlowchartCard(
            title: '(a) System Architecture',
            nodes: <String>[
              'Sensors (5 FSR, DS18B20, Moisture, MPU6050)',
              'ESP32 (10 Hz Oversampling + Activity)',
              'BLE GATT / Wi-Fi WebSocket',
              'TransportManager (Backoff Reconnect)',
              'SignalPipeline (F1–F16)',
              'Drift DB (1 Hz) / UI (10 Hz) / AlertEngine (1 Hz)',
            ],
          ),
          const _VectorFlowchartCard(
            title: '(b) Data Pipeline (10 Hz & 1 Hz Tick)',
            nodes: <String>[
              'SensorReading (10 Hz) -> Validate seq & range',
              'F1–F3: Normalize, Smooth (α=0.35), Relative u_i',
              'F4–F6: Temp/Wet Modifiers -> Rate e_i -> PEI / PEI60',
              'F7–F10: ARM -> Stress Budget -> PRI -> PTR',
              'F11–F16: Zone Risk ρ_i -> FLRI -> Confidence & Gait',
              '1 Hz Tick -> AlertEngine + 1 Hz SQLite Persist',
            ],
          ),
          const _VectorFlowchartCard(
            title: '(c) Calibration Wizard Flow',
            nodes: <String>[
              'Step 1: Zero (5 s foot off) -> median z_i',
              'Step 2: Stand (15 s) -> standing profile',
              'Step 3: Walk (90 s) -> 90th pct B_i (floor 0.15) & T0',
              'Flag Unloaded Zones (e.g. high arch) instead of failing',
              'Save CalibrationProfile -> q_cal = 1.0 (Skip lowers q_cal)',
            ],
          ),
          const _VectorFlowchartCard(
            title: '(d) Alert Hysteresis State Machine',
            nodes: <String>[
              'Level 0 (Normal) --[L_cand > 0 for N=3 ticks & conf >= 0.6]--> Level 1/2',
              'Level 1 (Advisory) --[L_cand == 2 for N=3 & conf >= 0.6]--> Level 2',
              'Level 2 (Warning) --[Haptic Buzz + Repeat every 5 min]--> Active',
              'Step Down: L_cand < L_cur for M=5 ticks -> L_cur - 1',
              'conf < 0.6 -> Emit Low Signal Quality Info (Block Escalation)',
            ],
          ),
          const _VectorFlowchartCard(
            title: '(e) Connection State Machine',
            nodes: <String>[
              'Disconnected -> Scanning / Discovering (BLE / mDNS / SoftAP)',
              'Connecting -> Connected (10 Hz stream + 5s ping/RSSI)',
              'Link Drop -> Reconnecting (Backoff 1s -> 2s -> 4s ... 30s)',
              'Disconnected > 10s -> Link Lost Advisory Alert',
            ],
          ),
          const _VectorFlowchartCard(
            title: '(f) ESP32 Firmware Loop',
            nodes: <String>[
              '100 ms Tick (10 Hz): Read 5x ADC1 (4x oversample)',
              'Read DS18B20 (GPIO4), Moisture (GPIO33 w/ hysteresis), MPU6050',
              'Classify Activity: Accel var -> Walk | Sum > thr -> Stand | Rest',
              'Send 16B BLE Notify & JSON WS Frame; Poll Haptic Cmd (GPIO25)',
            ],
          ),
        ],
      ),
    );
  }
}

class _GlossaryCard extends StatelessWidget {
  const _GlossaryCard({required this.term, required this.desc});
  final String term;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              term,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryTeal,
              ),
            ),
            const SizedBox(height: 4),
            Text(desc),
          ],
        ),
      ),
    );
  }
}

class _VectorFlowchartCard extends StatelessWidget {
  const _VectorFlowchartCard({required this.title, required this.nodes});
  final String title;
  final List<String> nodes;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: nodes.length * 56.0,
              child: CustomPaint(
                size: Size(double.infinity, nodes.length * 56.0),
                painter: _FlowchartPainter(
                  nodes: nodes,
                  boxColor: theme.colorScheme.primaryContainer,
                  borderColor: theme.colorScheme.primary,
                  textColor: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlowchartPainter extends CustomPainter {
  _FlowchartPainter({
    required this.nodes,
    required this.boxColor,
    required this.borderColor,
    required this.textColor,
  });

  final List<String> nodes;
  final Color boxColor;
  final Color borderColor;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double boxH = 38.0;
    const double stepY = 56.0;
    final Paint fill = Paint()..color = boxColor;
    final Paint stroke = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final Paint arrow = Paint()
      ..color = borderColor
      ..strokeWidth = 1.8;

    for (int i = 0; i < nodes.length; i++) {
      final double y = i * stepY;
      final RRect rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(4, y, size.width - 8, boxH),
        const Radius.circular(10),
      );
      canvas.drawRRect(rect, fill);
      canvas.drawRRect(rect, stroke);

      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: nodes[i],
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 2,
        ellipsis: '...',
      )..layout(maxWidth: size.width - 24);
      tp.paint(canvas, Offset(14, y + (boxH - tp.height) / 2));

      if (i < nodes.length - 1) {
        final double cx = size.width / 2;
        final double y1 = y + boxH;
        final double y2 = (i + 1) * stepY;
        canvas.drawLine(Offset(cx, y1), Offset(cx, y2), arrow);
        canvas.drawLine(Offset(cx - 4, y2 - 5), Offset(cx, y2), arrow);
        canvas.drawLine(Offset(cx + 4, y2 - 5), Offset(cx, y2), arrow);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FlowchartPainter old) => false;
}
