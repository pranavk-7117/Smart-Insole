import '../../core/constants.dart';

/// Configurable algorithm parameters (Settings screen, Section 5 & 7).
/// Zone weights [w] and activity gains [G] are read-only defaults with reset.
class PipelineConfig {
  const PipelineConfig({
    this.zoneWeights = InsoleConstants.defaultZoneWeights,
    this.alphaS = InsoleConstants.alphaSmooth,
    this.contactC = InsoleConstants.contactThreshold,
    this.theta = InsoleConstants.exposureThresholdTheta,
    this.thetaR = InsoleConstants.recoveryThresholdThetaR,
    this.e0 = InsoleConstants.defaultE0,
    this.kappa = InsoleConstants.defaultKappa,
    this.kA = InsoleConstants.defaultKa,
    this.tauRecSeconds = InsoleConstants.defaultTauRecSeconds,
    this.tauSlowSeconds = InsoleConstants.defaultTauSlowSeconds,
    this.rTarget = InsoleConstants.defaultRTarget,
    this.tMaxSeconds = InsoleConstants.defaultTMaxSeconds,
    this.uBarTauSeconds = 4.0,
    this.bandModerateMin = InsoleConstants.bandModerateMin,
    this.bandHighMin = InsoleConstants.bandHighMin,
    this.alertEscalateN = InsoleConstants.defaultAlertEscalateN,
    this.alertRecoverM = InsoleConstants.defaultAlertRecoverM,
    this.level2HapticRepeatMinutes =
        InsoleConstants.alertLevel2HapticRepeatMinutes,
    this.isLeftFoot = false,
  });

  final List<double> zoneWeights;
  final double alphaS;
  final double contactC;
  final double theta;
  final double thetaR;
  final double e0;
  final double kappa;
  final double kA;
  final double tauRecSeconds;
  final double tauSlowSeconds;
  final double rTarget;
  final double tMaxSeconds;
  final double uBarTauSeconds;
  final double bandModerateMin;
  final double bandHighMin;
  final int alertEscalateN;
  final int alertRecoverM;
  final int level2HapticRepeatMinutes;
  final bool isLeftFoot;

  PipelineConfig copyWith({
    List<double>? zoneWeights,
    double? alphaS,
    double? contactC,
    double? theta,
    double? thetaR,
    double? e0,
    double? kappa,
    double? kA,
    double? tauRecSeconds,
    double? tauSlowSeconds,
    double? rTarget,
    double? tMaxSeconds,
    double? uBarTauSeconds,
    double? bandModerateMin,
    double? bandHighMin,
    int? alertEscalateN,
    int? alertRecoverM,
    int? level2HapticRepeatMinutes,
    bool? isLeftFoot,
  }) {
    return PipelineConfig(
      zoneWeights: zoneWeights ?? this.zoneWeights,
      alphaS: alphaS ?? this.alphaS,
      contactC: contactC ?? this.contactC,
      theta: theta ?? this.theta,
      thetaR: thetaR ?? this.thetaR,
      e0: e0 ?? this.e0,
      kappa: kappa ?? this.kappa,
      kA: kA ?? this.kA,
      tauRecSeconds: tauRecSeconds ?? this.tauRecSeconds,
      tauSlowSeconds: tauSlowSeconds ?? this.tauSlowSeconds,
      rTarget: rTarget ?? this.rTarget,
      tMaxSeconds: tMaxSeconds ?? this.tMaxSeconds,
      uBarTauSeconds: uBarTauSeconds ?? this.uBarTauSeconds,
      bandModerateMin: bandModerateMin ?? this.bandModerateMin,
      bandHighMin: bandHighMin ?? this.bandHighMin,
      alertEscalateN: alertEscalateN ?? this.alertEscalateN,
      alertRecoverM: alertRecoverM ?? this.alertRecoverM,
      level2HapticRepeatMinutes:
          level2HapticRepeatMinutes ?? this.level2HapticRepeatMinutes,
      isLeftFoot: isLeftFoot ?? this.isLeftFoot,
    );
  }
}
