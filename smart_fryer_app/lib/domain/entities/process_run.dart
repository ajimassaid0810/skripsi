import 'process_event.dart';

class ProcessRun {
  const ProcessRun({
    required this.id,
    required this.deviceCode,
    required this.presetName,
    required this.startedAt,
    required this.durationSeconds,
    required this.finalState,
    this.endedAt,
    this.resultStatus,
    this.resultNote,
    this.finalTemperature,
    this.imageUrl,
    this.events = const [],
  });

  final int id;
  final String deviceCode;
  final String presetName;
  final DateTime startedAt;
  final int durationSeconds;
  final String finalState;
  final DateTime? endedAt;
  final String? resultStatus;
  final String? resultNote;
  final double? finalTemperature;
  final String? imageUrl;
  final List<ProcessEvent> events;
}
