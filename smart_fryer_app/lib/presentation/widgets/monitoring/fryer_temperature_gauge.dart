import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/entities/fryer_workflow.dart';
import '../../../domain/entities/monitoring_snapshot.dart';

class FryerTemperatureGauge extends StatelessWidget {
  const FryerTemperatureGauge({
    super.key,
    required this.snapshot,
    this.workflow,
  });

  final MonitoringSnapshot snapshot;
  final FryerWorkflow? workflow;

  @override
  Widget build(BuildContext context) {
    final theme = _gaugeTheme(snapshot, workflow);
    final rawValue =
        (snapshot.currentTemperature / 220).clamp(0.0, 1.0).toDouble();
    final normalizedValue = snapshot.currentTemperature <= 0
        ? 0.0
        : rawValue.clamp(0.08, 1.0).toDouble();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
      decoration: BoxDecoration(
        color: const Color(0x66111A27),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: theme.glow.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: const Color(0x2438BDF8),
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 270,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: normalizedValue),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return CustomPaint(
                        painter: _GaugePainter(
                          value: value,
                          accent: theme.accent,
                          glow: theme.glow,
                        ),
                      );
                    },
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${snapshot.currentTemperature.toStringAsFixed(1)}\u00B0',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'CURRENT TEMP',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: const Color(0xFFCBD5E1),
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
            decoration: BoxDecoration(
              color: theme.accent.withOpacity(0.18),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: theme.accent.withOpacity(0.42)),
            ),
            child: Text(
              workflow?.headline ?? snapshot.operatorHeadline,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            workflow?.hint ?? snapshot.operatorHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFCBD5E1),
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _CompactMetric(
                  label: 'Target',
                  value:
                      '${snapshot.targetTemperature.toStringAsFixed(0)}\u00B0C',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CompactMetric(
                  label: snapshot.isCooking ? 'Timer' : 'Zona',
                  value: snapshot.isCooking
                      ? snapshot.timerDisplay
                      : _zoneLabel(snapshot),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _zoneLabel(MonitoringSnapshot snapshot) {
  if (snapshot.isDangerZone) return 'Bahaya';
  if (snapshot.isHeavyLoadZone) return 'Beban';
  if (snapshot.isIdealZone) return 'Ideal';
  if (snapshot.isHeatingZone) return 'Heating';
  return 'Dingin';
}

_GaugeTheme _gaugeTheme(MonitoringSnapshot snapshot, FryerWorkflow? workflow) {
  switch (workflow?.phase) {
    case FryerWorkflowPhase.overheat:
    case FryerWorkflowPhase.sensorError:
    case FryerWorkflowPhase.offline:
    case FryerWorkflowPhase.systemError:
      return const _GaugeTheme(
        accent: Color(0xFFEF4444),
        glow: Color(0xFFEF4444),
      );
    case FryerWorkflowPhase.initializing:
    case FryerWorkflowPhase.heating:
      return const _GaugeTheme(
        accent: Color(0xFF38BDF8),
        glow: Color(0xFF38BDF8),
      );
    case FryerWorkflowPhase.ready:
      return const _GaugeTheme(
        accent: Color(0xFF22C55E),
        glow: Color(0xFF22C55E),
      );
    case FryerWorkflowPhase.cooking:
      return const _GaugeTheme(
        accent: Color(0xFFF97316),
        glow: Color(0xFFF97316),
      );
    case FryerWorkflowPhase.finished:
      return const _GaugeTheme(
        accent: Color(0xFFEAB308),
        glow: Color(0xFFEAB308),
      );
    case FryerWorkflowPhase.uninitialized:
      return const _GaugeTheme(
        accent: Color(0xFF94A3B8),
        glow: Color(0xFF94A3B8),
      );
    case null:
      break;
  }

  if (snapshot.isDangerZone) {
    return const _GaugeTheme(
      accent: Color(0xFFEF4444),
      glow: Color(0xFFEF4444),
    );
  }

  if (snapshot.currentTemperature < 120) {
    return const _GaugeTheme(
      accent: Color(0xFF94A3B8),
      glow: Color(0xFF94A3B8),
    );
  }

  if (snapshot.currentTemperature <= 185) {
    return const _GaugeTheme(
      accent: Color(0xFF22C55E),
      glow: Color(0xFF22C55E),
    );
  }

  return const _GaugeTheme(
    accent: Color(0xFFEF4444),
    glow: Color(0xFFEF4444),
  );
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.value,
    required this.accent,
    required this.glow,
  });

  final double value;
  final Color accent;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.54);
    final radius = math.min(size.width, size.height) / 2 - 18;
    const start = math.pi * 0.78;
    const sweep = math.pi * 1.44;

    final trackRect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..color = const Color(0xFF1D2634)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(trackRect, start, sweep, false, track);

    final progressGlow = Paint()
      ..color = glow.withOpacity(0.18)
      ..strokeWidth = 22
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawArc(trackRect, start, sweep * value, false, progressGlow);

    final progress = Paint()
      ..color = accent
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(trackRect, start, sweep * value, false, progress);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.accent != accent ||
        oldDelegate.glow != glow;
  }
}

class _CompactMetric extends StatelessWidget {
  const _CompactMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x991F2937),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x2238BDF8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF94A3B8),
                ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _GaugeTheme {
  const _GaugeTheme({
    required this.accent,
    required this.glow,
  });

  final Color accent;
  final Color glow;
}
