import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers/app_providers.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/db/app_database.dart';
import '../../data/export/csv_service.dart';
import '../../data/export/pdf_report_service.dart';
import '../../domain/models/activity_state.dart';
import '../../domain/models/analytics_snapshot.dart';
import '../../domain/models/sensor_reading.dart';
import '../../domain/models/session_summary.dart';
import '../../domain/models/zone.dart';
import '../../domain/pipeline/insights_generator.dart';
import '../analysis/analysis_charts.dart';
import '../analysis/analysis_screen.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late Future<List<Session>> _sessionsFuture;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    _sessionsFuture = ref.read(appDatabaseProvider).listSessions();
  }

  Future<void> _importCsvForReplay() async {
    final FilePickerResult? picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['csv'],
    );
    if (picked == null || picked.files.single.path == null) return;
    final File file = File(picked.files.single.path!);
    final String content = await file.readAsString();
    final List<SensorReading> readings = CsvService.parseReplayCsv(content);
    if (readings.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No valid SmartInsole readings found in CSV.'),
        ),
      );
      return;
    }

    await ref
        .read(liveSessionProvider.notifier)
        .startReplay(readings, picked.files.single.name);
    if (!mounted) return;
    context.go('/live');
  }

  @override
  Widget build(BuildContext context) {
    final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session History'),
        actions: <Widget>[
          TextButton.icon(
            onPressed: _importCsvForReplay,
            icon: const Icon(Icons.upload_file),
            label: const Text('Replay CSV'),
          ),
        ],
      ),
      body: FutureBuilder<List<Session>>(
        future: _sessionsFuture,
        builder: (BuildContext context, AsyncSnapshot<List<Session>> snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final List<Session> sessions = snap.data ?? <Session>[];
          if (sessions.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.history, size: 48),
                      const SizedBox(height: 12),
                      const Text(
                        'No recorded sessions yet',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Connect your ESP32 SmartInsole to record a session, or import an exported CSV for replay.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: _importCsvForReplay,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Import CSV for Replay'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => setState(_refresh),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: sessions.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (BuildContext context, int i) {
                final Session s = sessions[i];
                final Duration dur = (s.endTime ?? DateTime.now()).difference(
                  s.startTime,
                );
                return GlassCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SessionDetailScreen(session: s),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        s.transportKind == 'ble' ? Icons.bluetooth : Icons.wifi,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Session #${s.id} • ${s.deviceName}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${fmt.format(s.startTime)} • ${dur.inMinutes} min • ${s.totalSteps} steps',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class SessionDetailScreen extends ConsumerWidget {
  const SessionDetailScreen({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppDatabase db = ref.read(appDatabaseProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Session #${session.id}'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Export CSV',
            icon: const Icon(Icons.table_view_outlined),
            onPressed: () async {
              final List<TelemetrySample> rows = await db.getSessionSamples(
                session.id,
              );
              final File csv = await CsvService.exportSessionSamples(
                sessionId: session.id,
                samples: rows,
              );
              await Share.shareXFiles(<XFile>[XFile(csv.path)]);
            },
          ),
          IconButton(
            tooltip: 'Export PDF Report',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () async {
              final List<TelemetrySample> rows = await db.getSessionSamples(
                session.id,
              );
              final List<AnalyticsSnapshot> snaps = rows
                  .map(_sampleToSnapshot)
                  .toList();
              final SessionSummary summary =
                  AnalysisScreen.buildSummaryFromSnapshots(
                    sessionId: session.id,
                    snapshots: snaps,
                    alertCount: 0,
                  );
              final List<double> peiShare = snaps.isEmpty
                  ? List<double>.filled(5, 20.0)
                  : snaps.last.peiSharePct;
              final List<String> insights = InsightsGenerator.generate(
                summary: summary,
                peiSharePct: peiShare,
                standMinutes: 0,
                avgPriStand: summary.avgPri,
                warmthNoticed: false,
                moistureNoticed: false,
              );
              final Uint8List pdfBytes =
                  await PdfReportService.buildSessionReport(
                    summary: summary,
                    peiSharePct: peiShare,
                    insights: insights,
                  );
              await Printing.sharePdf(
                bytes: pdfBytes,
                filename: 'smart_insole_session_${session.id}.pdf',
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<TelemetrySample>>(
        future: db.getSessionSamples(session.id),
        builder:
            (BuildContext context, AsyncSnapshot<List<TelemetrySample>> snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final List<TelemetrySample> rows =
                  snap.data ?? <TelemetrySample>[];
              final List<AnalyticsSnapshot> snaps = rows
                  .map(_sampleToSnapshot)
                  .toList();
              final SessionSummary summary =
                  AnalysisScreen.buildSummaryFromSnapshots(
                    sessionId: session.id,
                    snapshots: snaps,
                    alertCount: 0,
                  );
              final Map<DateTime, double> cal = <DateTime, double>{};
              final DateTime day = DateTime(
                session.startTime.year,
                session.startTime.month,
                session.startTime.day,
              );
              cal[day] = summary.peakFlri;

              return AnalysisBody(
                snapshots: snaps,
                summary: summary,
                dailyPeakFlri: cal,
                isLeftFoot: session.isLeftFoot,
              );
            },
      ),
    );
  }

  AnalyticsSnapshot _sampleToSnapshot(TelemetrySample t) {
    final List<double> sMean = AppDatabase.decodeDoubleList(t.sMeanJson);
    final List<double> u = AppDatabase.decodeDoubleList(t.uJson);
    final List<double> rho = AppDatabase.decodeDoubleList(t.rhoJson);
    final List<double> arm = AppDatabase.decodeDoubleList(t.armJson);
    final List<double> pei60 = AppDatabase.decodeDoubleList(t.pei60Json);
    final List<double> sb = AppDatabase.decodeDoubleList(t.sbJson);
    final List<double> pri = AppDatabase.decodeDoubleList(t.priJson);

    int worstIdx = 0;
    for (int i = 1; i < 5; i++) {
      if (rho[i] > rho[worstIdx]) worstIdx = i;
    }
    final double sumS = sMean.fold(0.0, (double a, double b) => a + b);
    final double sumPei = pei60.fold(0.0, (double a, double b) => a + b);

    return AnalyticsSnapshot(
      timestampMs: t.timestamp.millisecondsSinceEpoch,
      rawFsr: const <int>[0, 0, 0, 0, 0],
      normalizedP: sMean,
      smoothedS: sMean,
      relativeU: u,
      sustainedUBar: u,
      exposureRateE: const <double>[0, 0, 0, 0, 0],
      peiSession: pei60,
      pei60: pei60,
      peiSharePct: List<double>.generate(
        5,
        (int i) => sumPei <= 1e-6 ? 0.0 : (pei60[i] / sumPei) * 100.0,
      ),
      armA: arm,
      cap: List<double>.filled(5, 30.0),
      budget: List<double>.generate(5, (int i) => 30.0 * (sb[i] / 100.0)),
      stressBudgetPct: sb,
      pri: pri,
      ptrMinutes: List<double>.filled(
        5,
        t.ptrMin < 0 ? double.infinity : t.ptrMin,
      ),
      minPtrMinutes: t.ptrMin < 0 ? double.infinity : t.ptrMin,
      sustainedLoadL: List<double>.filled(5, 0.0),
      zoneRiskRho: rho,
      flri: t.flri,
      worstZone: ZoneId.fromIndex(worstIdx),
      confidence: 1.0,
      qLink: 1.0,
      qCal: 1.0,
      qSig: 1.0,
      loadDistributionPct: List<double>.generate(
        5,
        (int i) => sumS <= 1e-6 ? 0.0 : (sMean[i] / sumS) * 100.0,
      ),
      forefootRearfootRatio: 1.0,
      medialLateralRatio: 1.0,
      copX: t.copX,
      copY: t.copY,
      stepCount: session.totalSteps,
      cadenceSpm: t.cadenceSpm,
      tempC: t.tempC,
      deltaT: 0.0,
      wet: t.wet,
      activity: ActivityState.fromCode(t.activityCode),
      warmthNotice: false,
      moistureNotice: false,
      saturatedZones: const <bool>[false, false, false, false, false],
    );
  }
}
