import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../domain/models/calibration_profile.dart';
import '../../domain/models/sensor_reading.dart';
import '../../domain/models/zone.dart';
import '../../domain/pipeline/calibration_processor.dart';

enum _CalStep {
  zero(
    0,
    'Zero Offset',
    InsoleConstants.calZeroSeconds,
    'Keep your foot completely OFF the insole for 5 seconds so resting noise is zeroed.',
  ),
  stand(
    1,
    'Standing Baseline',
    InsoleConstants.calStandSeconds,
    'Stand naturally with balanced weight for 10 seconds to set your personalized baseline.',
  );

  const _CalStep(this.stepIndex, this.title, this.durationSeconds, this.hint);
  final int stepIndex;
  final String title;
  final int durationSeconds;
  final String hint;
}

class CalibrationScreen extends ConsumerStatefulWidget {
  const CalibrationScreen({super.key});

  @override
  ConsumerState<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends ConsumerState<CalibrationScreen> {
  _CalStep _step = _CalStep.zero;
  bool _running = false;
  bool _completed = false;
  int _elapsedS = 0;
  int _stepSamples = 0;
  Timer? _timer;
  StreamSubscription<SensorReading>? _sub;
  late CalibrationProcessor _processor;
  List<double> _zeros = <double>[0, 0, 0, 0, 0];
  List<double> _standing = <double>[0, 0, 0, 0, 0];
  List<int> _liveRaw = <int>[0, 0, 0, 0, 0];

  @override
  void initState() {
    super.initState();
    final bool isLeft = ref.read(settingsProvider).config.isLeftFoot;
    _processor = CalibrationProcessor(isLeftFoot: isLeft);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  void _startStep() {
    final LiveSessionNotifier notifier = ref.read(liveSessionProvider.notifier);
    if (!ref.read(liveSessionProvider).linkStatus.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Connect your SmartInsole first to calibrate.'),
        ),
      );
      return;
    }

    _timer?.cancel();
    _sub?.cancel();

    setState(() {
      _running = true;
      _completed = false;
      _elapsedS = 0;
      _stepSamples = 0;
    });

    _sub = notifier.transportManager.readings.listen((SensorReading r) {
      if (!r.isValid) return;
      switch (_step) {
        case _CalStep.zero:
          _processor.addZeroSample(r);
        case _CalStep.stand:
          _processor.addStandSample(r, _zeros);
      }
      if (mounted) {
        setState(() {
          _stepSamples++;
          _liveRaw = List<int>.from(r.rawFsr);
        });
      }
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return;
      setState(() => _elapsedS++);
      if (_elapsedS >= _step.durationSeconds) {
        _completeCurrentStep();
      }
    });
  }

  void _pauseStep() {
    _timer?.cancel();
    _sub?.cancel();
    setState(() => _running = false);
  }

  void _restartWizard() {
    _pauseStep();
    _processor.reset();
    setState(() {
      _step = _CalStep.zero;
      _completed = false;
      _elapsedS = 0;
      _stepSamples = 0;
      _zeros = <double>[0, 0, 0, 0, 0];
      _standing = <double>[0, 0, 0, 0, 0];
    });
  }

  Future<void> _completeCurrentStep() async {
    _pauseStep();
    if (_stepSamples == 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No sensor packets received during this step. Check insole connection and retry.'),
        ),
      );
      return;
    }

    switch (_step) {
      case _CalStep.zero:
        _zeros = _processor.computeZeroOffsets();
        setState(() {
          _step = _CalStep.stand;
          _elapsedS = 0;
          _stepSamples = 0;
        });
      case _CalStep.stand:
        _standing = _processor.computeStandingProfile();
        final CalibrationProfile profile = _processor.buildProfile(
          progress: 1.0,
          zeroOffsetsOverride: _zeros,
          standingOverride: _standing,
        );
        await ref.read(calibrationProvider.notifier).save(profile);
        if (!mounted) return;
        setState(() => _completed = true);
    }
  }

  Future<void> _applyHardwareDefaults() async {
    _pauseStep();
    final bool isLeft = ref.read(settingsProvider).config.isLeftFoot;
    final CalibrationProfile preset = CalibrationProfile.hardwarePreset(
      isLeftFoot: isLeft,
    );
    await ref.read(calibrationProvider.notifier).save(preset);
    if (!mounted) return;
    setState(() => _completed = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recommended default calibration values applied.'),
      ),
    );
  }

  Future<void> _skipWithCurrentProgress() async {
    _pauseStep();
    final double progress = (_step.stepIndex / 2.0).clamp(0.0, 0.9);
    final CalibrationProfile profile = _processor.buildProfile(
      progress: progress,
      zeroOffsetsOverride: _zeros,
      standingOverride: _standing,
    );
    await ref.read(calibrationProvider.notifier).save(profile);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Calibration skipped; defaults applied.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CalibrationProfile current = ref.watch(calibrationProvider);
    final ThemeData theme = Theme.of(context);
    final double stepProgress =
        (_elapsedS / _step.durationSeconds).clamp(0.0, 1.0);
    final double overallProgress = _completed
        ? 1.0
        : ((_step.stepIndex + stepProgress) / 2.0).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: const Text('Calibration')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          // 3-Step Visual Stepper
          Row(
            children: _CalStep.values.map((_CalStep s) {
              final bool isDone =
                  _completed || s.stepIndex < _step.stepIndex;
              final bool isActive = !_completed && s == _step;
              final Color c = isDone
                  ? AppColors.riskLow
                  : isActive
                      ? AppColors.primaryTeal
                      : Colors.grey;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: isActive || isDone ? 0.14 : 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: c.withValues(alpha: isActive ? 0.8 : 0.35),
                      ),
                    ),
                    child: Column(
                      children: <Widget>[
                        Icon(
                          isDone
                              ? Icons.check_circle
                              : isActive
                                  ? Icons.radio_button_checked
                                  : Icons.circle_outlined,
                          size: 18,
                          color: c,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${s.stepIndex + 1}. ${s.title.split(" ").first}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: c,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          if (_completed)
            GlassCard(
              borderColor: AppColors.riskLow.withValues(alpha: 0.7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.verified,
                        color: AppColors.riskLow,
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Calibration Complete & Verified',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.riskLow,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your personalized baseline (T0 = ${current.baselineTempC.toStringAsFixed(1)} °C) is active. '
                    'Confidence is now 100% when connected.',
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => context.go('/live'),
                          icon: const Icon(Icons.monitor_heart),
                          label: const Text('Go to Live'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: _restartWizard,
                        child: const Text('Re-Calibrate'),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Step ${_step.stepIndex + 1} of 2: ${_step.title}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text('${(overallProgress * 100).round()}%'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: overallProgress, minHeight: 8),
                  const SizedBox(height: 12),
                  Text(_step.hint),
                  if (_running) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      'Live Sensor Activity',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...ZoneId.values.map((ZoneId z) {
                      final double frac =
                          (_liveRaw[z.idx] / 4095.0).clamp(0.0, 1.0);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: <Widget>[
                            SizedBox(
                              width: 58,
                              child: Text(
                                z.code,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: frac,
                                  minHeight: 7,
                                  color: frac > 0.05
                                      ? AppColors.primaryTeal
                                      : Colors.grey.shade400,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 38,
                              child: Text(
                                '${(frac * 100).round()}%',
                                textAlign: TextAlign.end,
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        '$_elapsedS / ${_step.durationSeconds} s',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Samples: $_stepSamples',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _stepSamples > 0
                              ? AppColors.riskLow
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _running ? _pauseStep : _startStep,
                          icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                          label: Text(_running ? 'Pause' : 'Start Step ${_step.stepIndex + 1}'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: _skipWithCurrentProgress,
                        child: const Text('Skip'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: _applyHardwareDefaults,
                      icon: const Icon(Icons.restore, size: 18),
                      label: const Text('Use Recommended Default Values'),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),

          // Per-Zone Verification Card
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Per-Zone Calibration Values',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    StatusChip(
                      label: current.isCalibrated ? 'Calibrated' : 'Default',
                      color: current.isCalibrated
                          ? AppColors.riskLow
                          : AppColors.riskModerate,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...ZoneId.values.map((ZoneId z) {
                  final bool unloaded = current.unloadedFlags[z.idx];
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      unloaded ? Icons.info_outline : Icons.check_circle,
                      color: unloaded
                          ? AppColors.riskModerate
                          : AppColors.riskLow,
                    ),
                    title: Text('${z.label} (${z.code})'),
                    subtitle: Text(
                      'Zero: ${current.zeroOffsets[z.idx].round()} ADC • '
                      'Baseline B: ${current.baselineB[z.idx].toStringAsFixed(2)}',
                    ),
                    trailing: unloaded
                        ? const StatusChip(
                            label: 'Unloaded',
                            color: AppColors.riskModerate,
                          )
                        : null,
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
