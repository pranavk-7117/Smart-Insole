import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/constants.dart';
import '../../domain/models/session_summary.dart';

class PdfReportService {
  PdfReportService._();

  static Future<Uint8List> buildSessionReport({
    required SessionSummary summary,
    required List<double> peiSharePct,
    required List<String> insights,
  }) async {
    final pw.Document doc = pw.Document();
    final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context ctx) => <pw.Widget>[
          pw.Header(
            level: 0,
            child: pw.Text(
              'Adaptive Smart Insole — Session Report',
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.teal800,
              ),
            ),
          ),
          pw.Text(
            'Session #${summary.sessionId}  |  '
            '${fmt.format(summary.startTime)} to ${fmt.format(summary.endTime)}',
            style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 14),
          pw.TableHelper.fromTextArray(
            headers: const <String>['Metric', 'Value'],
            data: <List<String>>[
              <String>[
                'Duration',
                '${(summary.durationSeconds / 60).toStringAsFixed(1)} min',
              ],
              <String>['Mean FLRI', summary.meanFlri.toStringAsFixed(1)],
              <String>['Median FLRI', summary.medianFlri.toStringAsFixed(1)],
              <String>['P95 FLRI', summary.p95Flri.toStringAsFixed(1)],
              <String>['Peak FLRI', summary.peakFlri.toStringAsFixed(1)],
              <String>['Peak Zone', summary.peakZone.label],
              <String>[
                'Time in Low / Mod / High',
                '${summary.minutesLow.toStringAsFixed(1)} / '
                    '${summary.minutesModerate.toStringAsFixed(1)} / '
                    '${summary.minutesHigh.toStringAsFixed(1)} min',
              ],
              <String>[
                'Total Exposure (PEI)',
                '${summary.totalExposureWeu.toStringAsFixed(2)} WEU',
              ],
              <String>['Average PRI', summary.avgPri.toStringAsFixed(1)],
              <String>['Alerts Emitted', '${summary.alertCount}'],
              <String>['Total Steps', '${summary.totalSteps}'],
              <String>[
                'Avg Cadence',
                '${summary.avgCadenceSpm.toStringAsFixed(1)} spm',
              ],
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Exposure Share by Zone',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: const <String>[
              'Big Toe',
              'Medial FF',
              'Lateral FF',
              'Midfoot',
              'Heel',
            ],
            data: <List<String>>[
              peiSharePct
                  .map((double v) => '${v.toStringAsFixed(1)}%')
                  .toList(),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Session Insights',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          ...insights.map((String s) => pw.Bullet(text: s)),
          pw.SizedBox(height: 20),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Text(
              InsoleConstants.preventiveDisclaimer,
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }
}
