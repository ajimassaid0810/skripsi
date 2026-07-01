import '../../domain/entities/process_event.dart';
import '../../domain/entities/process_run.dart';

class ProcessRunDto {
  const ProcessRunDto({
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
  final List<ProcessEventDto> events;

  factory ProcessRunDto.fromJson(Map<String, dynamic> json) {
    final startedAt =
        _asDate(json['started_at']) ??
        _asDate(json['created_at']) ??
        _asDate(json['ended_at']) ??
        DateTime.fromMillisecondsSinceEpoch(0);

    return ProcessRunDto(
      id: _asInt(json['id']),
      deviceCode: json['device_code']?.toString() ?? '',
      presetName: json['preset_name']?.toString() ?? 'Default',
      startedAt: startedAt,
      durationSeconds: _asInt(json['duration_seconds']),
      finalState: json['final_state']?.toString() ?? 'ABORTED',
      endedAt: _asDate(json['ended_at']),
      resultStatus: json['result_status']?.toString(),
      resultNote: _asNonEmptyString(json['result_note']),
      finalTemperature: _asDouble(json['final_temperature']),
      imageUrl: _asNonEmptyString(
        json['image_url'] ?? json['result_photo_url'],
      ),
      events: _asList(
        json['events'],
      ).map((item) => ProcessEventDto.fromJson(_asMap(item))).toList(),
    );
  }

  ProcessRun toEntity() {
    return ProcessRun(
      id: id,
      deviceCode: deviceCode,
      presetName: presetName,
      startedAt: startedAt,
      durationSeconds: durationSeconds,
      finalState: finalState,
      endedAt: endedAt,
      resultStatus: resultStatus,
      resultNote: resultNote,
      finalTemperature: finalTemperature,
      imageUrl: imageUrl,
      events: events.map((event) => event.toEntity()).toList(),
    );
  }

  static DateTime? _asDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static double? _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  static int _asInt(dynamic value, {int fallback = 0}) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static String? _asNonEmptyString(dynamic value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  static List<dynamic> _asList(dynamic value) {
    return value is List<dynamic> ? value : const [];
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }

    return const {};
  }
}

class ProcessEventDto {
  const ProcessEventDto({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.occurredAt,
    this.state,
  });

  final String id;
  final String type;
  final String title;
  final String description;
  final DateTime occurredAt;
  final String? state;

  factory ProcessEventDto.fromJson(Map<String, dynamic> json) {
    final type = json['type']?.toString() ?? 'STATE';

    return ProcessEventDto(
      id: json['id']?.toString() ?? '',
      type: type,
      title: json['title']?.toString() ?? type,
      description: json['description']?.toString() ?? '-',
      occurredAt:
          ProcessRunDto._asDate(json['occurred_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      state: json['state']?.toString(),
    );
  }

  ProcessEvent toEntity() {
    return ProcessEvent(
      id: id,
      type: type,
      title: title,
      description: description,
      occurredAt: occurredAt,
      state: state,
    );
  }
}
