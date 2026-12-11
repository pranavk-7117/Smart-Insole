import '../../core/constants.dart';

/// Calibration profile produced by the 3-step Calibration Wizard (Section 6).
class CalibrationProfile {
  const CalibrationProfile({
    this.id,
    required this.zeroOffsets,
    required this.baselineB,
    required this.baselineTempC,
    required this.calibrationProgress,
    required this.unloadedFlags,
    this.standingProfile = const <double>[0, 0, 0, 0, 0],
    this.calibratedAt,
    this.isLeftFoot = false,
  });

  factory CalibrationProfile.uncalibrated({bool isLeftFoot = false}) {
    return CalibrationProfile(
      zeroOffsets: const <double>[0, 0, 0, 0, 0],
      baselineB: List<double>.filled(5, InsoleConstants.defaultBaselineB),
      baselineTempC: InsoleConstants.defaultBaselineTempC,
      calibrationProgress: 0.0,
      unloadedFlags: const <bool>[false, false, false, false, false],
      standingProfile: const <double>[0, 0, 0, 0, 0],
      calibratedAt: null,
      isLeftFoot: isLeftFoot,
    );
  }

  /// Hardware-verified default baselines for the 1 kOhm insole configuration.
  factory CalibrationProfile.hardwarePreset({bool isLeftFoot = false}) {
    final List<double> preset =
        List<double>.from(InsoleConstants.recommendedBaselineB);
    return CalibrationProfile(
      zeroOffsets: const <double>[0, 0, 0, 0, 0],
      baselineB: preset,
      baselineTempC: InsoleConstants.defaultBaselineTempC,
      calibrationProgress: 1.0,
      unloadedFlags: const <bool>[false, false, false, false, false],
      standingProfile: List<double>.from(preset),
      calibratedAt: DateTime.now(),
      isLeftFoot: isLeftFoot,
    );
  }

  final int? id;
  final List<double> zeroOffsets;
  final List<double> baselineB;
  final double baselineTempC;
  final double calibrationProgress; // 0.0 .. 1.0
  final List<bool> unloadedFlags; // true if zone never loaded during walk step
  final List<double> standingProfile;
  final DateTime? calibratedAt;
  final bool isLeftFoot;

  bool get isCalibrated => calibrationProgress >= 0.99;

  CalibrationProfile copyWith({
    int? id,
    List<double>? zeroOffsets,
    List<double>? baselineB,
    double? baselineTempC,
    double? calibrationProgress,
    List<bool>? unloadedFlags,
    List<double>? standingProfile,
    DateTime? calibratedAt,
    bool? isLeftFoot,
  }) {
    return CalibrationProfile(
      id: id ?? this.id,
      zeroOffsets: zeroOffsets ?? this.zeroOffsets,
      baselineB: baselineB ?? this.baselineB,
      baselineTempC: baselineTempC ?? this.baselineTempC,
      calibrationProgress: calibrationProgress ?? this.calibrationProgress,
      unloadedFlags: unloadedFlags ?? this.unloadedFlags,
      standingProfile: standingProfile ?? this.standingProfile,
      calibratedAt: calibratedAt ?? this.calibratedAt,
      isLeftFoot: isLeftFoot ?? this.isLeftFoot,
    );
  }
}
