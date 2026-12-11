/// Pure-Dart constants for the Adaptive Smart Insole System.
///
/// Every formula constant from Section 5, BLE/Wi-Fi protocol identifiers from
/// Section 2, and alert engine defaults from Section 7 live here.
class InsoleConstants {
  InsoleConstants._();

  // ---- ADC & Sampling ----
  static const int adcMax = 4095;
  static const double nominalSampleRateHz = 10.0;
  static const double nominalDtSeconds = 0.1;
  static const int rawRingBufferCapacity = 6000; // 10 min @ 10 Hz
  static const int oneSecondBinWindowSeconds = 3600; // 60 min rolling PEI60
  static const int saturationAdcThreshold = 4090;
  static const double saturationWindowSeconds = 5.0;
  static const double linkConfidenceWindowSeconds = 5.0;

  // ---- Zone Weights & Gain (read-only defaults) ----
  /// Zone order: [BT, MF, LF, MID, HEEL]
  static const List<double> defaultZoneWeights = <double>[
    1.4, // Big Toe (BT)
    1.15, // Medial Forefoot (MF)
    1.0, // Lateral Forefoot (LF)
    0.6, // Midfoot (MID)
    1.0, // Heel (HEEL)
  ];

  static const double gainRest = 0.5;
  static const double gainStand = 1.3;
  static const double gainWalk = 1.0;

  // ---- Signal Processing & Exposure Constants (F1-F16) ----
  static const double alphaSmooth = 0.35;
  static const double contactThreshold = 0.05; // c
  static const double defaultBaselineB = 0.5;
  /// Hardware-tested 1 kOhm standing baselines: [BT, MF, LF, MID, HEEL].
  static const List<double> recommendedBaselineB = <double>[
    0.55, // Big Toe
    0.87, // Medial Forefoot (~3560 ADC)
    0.89, // Lateral Forefoot (~3645 ADC)
    0.50, // Midfoot
    0.91, // Heel (~3725 ADC)
  ];
  static const double baselineFloorB = 0.15;
  static const double exposureThresholdTheta = 0.50; // theta
  static const double recoveryThresholdThetaR = 0.20; // theta_r
  static const double sustainedLoadTauSeconds = 20.0; // u_bar time constant

  static const double defaultE0 = 30.0; // WEU per rolling 60 min
  static const double defaultKappa = 0.5;
  static const double defaultKa = 0.09;
  static const double defaultTauRecSeconds = 600.0;
  static const double defaultTauSlowSeconds = 3600.0;
  static const double defaultRTarget = 0.30;
  static const double defaultTMaxSeconds = 300.0;
  static const int priWindowSeconds = 600;
  static const double armCrossSessionTauHours = 8.0;
  static const double armCrossSessionTauSeconds =
      armCrossSessionTauHours * 3600.0;

  // ---- Thermal & Moisture (F4, F16) ----
  static const double defaultBaselineTempC = 30.0;
  static const double thermalDenominatorC = 3.0;
  static const double warmthDeltaThresholdC = 2.0;
  static const int warmthSustainedSeconds = 60;
  static const int moistureSustainedSeconds = 600; // > 10 min

  // ---- PTR (F10) ----
  static const double ptrEmaTauSeconds = 60.0;
  static const double ptrMinDrainThreshold = 0.02;
  static const double ptrDisplayCapMinutes = 240.0;

  // ---- Risk Bands ----
  static const double bandModerateMin = 35.0;
  static const double bandHighMin = 65.0; // High is > 65 (or >= 65 in alert)

  // ---- Posture / Gait (F15) ----
  /// Right-foot normalized coordinates (origin bottom-left, y toward toes).
  static const List<(double x, double y)> rightFootZoneCoords =
      <(double, double)>[
        (0.65, 0.92), // BT
        (0.60, 0.72), // MF
        (0.30, 0.72), // LF
        (0.40, 0.45), // MID
        (0.45, 0.10), // HEEL
      ];
  static const double heelStrikeFraction = 0.3;
  static const int stepRefractoryMs = 300;
  static const int cadenceWindowSeconds = 30;

  // ---- Calibration (Section 6) ----
  static const int calZeroSeconds = 5;
  static const int calStandSeconds = 10;
  static const int calWalkSeconds = 20;

  // ---- Alert Engine (Section 7) ----
  static const int defaultAlertEscalateN = 3;
  static const int defaultAlertRecoverM = 5;
  static const double alertConfidenceGate = 0.6;
  static const double ptrWarnMinutes = 10.0;
  static const double ptrAdvisoryMinutes = 20.0;
  static const int alertCooldownSeconds = 120;
  static const int alertSnoozeMinutes = 15;
  static const int alertLevel2HapticRepeatMinutes = 5;
  static const int linkLostAlertSeconds = 10;

  // ---- Connectivity (Section 2) ----
  static const String bleDeviceName = 'SmartInsole';
  static const String bleServiceUuid = '7a1f0001-5b3c-4e8a-9d21-0c5f1a2b3c4d';
  static const String bleDataNotifyUuid =
      '7a1f0002-5b3c-4e8a-9d21-0c5f1a2b3c4d';
  static const String bleControlWriteUuid =
      '7a1f0003-5b3c-4e8a-9d21-0c5f1a2b3c4d';

  static const String wifiMdnsName = 'smartinsole.local';
  static const String wifiSoftApSsid = 'SmartInsole-AP';
  static const String wifiSoftApIp = '192.168.4.1';
  static const int wifiWebSocketPort = 81;

  static const int reconnectMinBackoffMs = 1000;
  static const int reconnectMaxBackoffMs = 30000;

  // ---- Preventive Disclaimer (Hard Rule 2) ----
  static const String preventiveDisclaimer =
      'Adaptive Smart Insole is a preventive foot-load monitoring and decision-support tool, '
      'NOT a medical or diagnostic device. It does not diagnose disease, predict ulcers, or '
      'replace clinical care. All insights and alerts are informational prompts to consider '
      'shifting weight, offloading, or taking a short rest. All data remains on your device.';
}
