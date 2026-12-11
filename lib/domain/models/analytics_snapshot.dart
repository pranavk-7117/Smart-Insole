import 'activity_state.dart';
import 'zone.dart';

/// Complete 1 Hz / 10 Hz analytics output from [SignalPipeline].
class AnalyticsSnapshot {
  const AnalyticsSnapshot({
    required this.timestampMs,
    required this.rawFsr,
    required this.normalizedP,
    required this.smoothedS,
    required this.relativeU,
    required this.sustainedUBar,
    required this.exposureRateE,
    required this.peiSession,
    required this.pei60,
    required this.peiSharePct,
    required this.armA,
    required this.cap,
    required this.budget,
    required this.stressBudgetPct,
    required this.pri,
    required this.ptrMinutes,
    required this.minPtrMinutes,
    required this.sustainedLoadL,
    required this.zoneRiskRho,
    required this.flri,
    required this.worstZone,
    required this.confidence,
    required this.qLink,
    required this.qCal,
    required this.qSig,
    required this.loadDistributionPct,
    required this.forefootRearfootRatio,
    required this.medialLateralRatio,
    required this.copX,
    required this.copY,
    required this.stepCount,
    required this.cadenceSpm,
    required this.tempC,
    required this.deltaT,
    required this.wet,
    required this.activity,
    required this.warmthNotice,
    required this.moistureNotice,
    required this.saturatedZones,
  });

  final int timestampMs;
  final List<int> rawFsr;
  final List<double> normalizedP;
  final List<double> smoothedS;
  final List<double> relativeU;
  final List<double> sustainedUBar;
  final List<double> exposureRateE;
  final List<double> peiSession;
  final List<double> pei60;
  final List<double> peiSharePct;
  final List<double> armA;
  final List<double> cap;
  final List<double> budget;
  final List<double> stressBudgetPct;
  final List<double> pri;
  final List<double> ptrMinutes;
  final double minPtrMinutes; // double.infinity means "Stable"
  final List<double> sustainedLoadL;
  final List<double> zoneRiskRho;
  final double flri;
  final ZoneId worstZone;
  final double confidence;
  final double qLink;
  final double qCal;
  final double qSig;
  final List<double> loadDistributionPct;
  final double forefootRearfootRatio;
  final double medialLateralRatio;
  final double copX;
  final double copY;
  final int stepCount;
  final double cadenceSpm;
  final double tempC;
  final double deltaT;
  final int wet;
  final ActivityState activity;
  final bool warmthNotice;
  final bool moistureNotice;
  final List<bool> saturatedZones;

  String get formattedPtr {
    if (minPtrMinutes.isInfinite) return 'Stable';
    if (minPtrMinutes >= 240.0) return '240+ min';
    if (minPtrMinutes <= 0.0) return '0 min';
    return '${minPtrMinutes.round()} min';
  }
}
