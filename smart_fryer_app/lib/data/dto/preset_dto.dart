import '../../domain/entities/device_preset.dart';

class PresetDto {
  const PresetDto({
    required this.id,
    required this.deviceCode,
    required this.presetName,
    required this.minTemperature,
    required this.maxTemperature,
    required this.dangerTemperature,
    required this.durationSeconds,
    required this.isActive,
  });

  final int id;
  final String deviceCode;
  final String presetName;
  final double minTemperature;
  final double maxTemperature;
  final double dangerTemperature;
  final int durationSeconds;
  final bool isActive;

  factory PresetDto.fromJson(Map<String, dynamic> json) {
    return PresetDto(
      id: _asInt(json['id']),
      deviceCode: json['device_code']?.toString() ?? '',
      presetName: json['preset_name']?.toString() ?? 'Default',
      minTemperature: _asDouble(json['min_temp'], fallback: 160),
      maxTemperature: _asDouble(json['max_temp'], fallback: 180),
      dangerTemperature: _asDouble(json['danger_temp'], fallback: 200),
      durationSeconds: _asInt(json['duration_seconds'], fallback: 300),
      isActive: _asBool(json['is_active']),
    );
  }

  DevicePreset toEntity() {
    return DevicePreset(
      id: id,
      deviceCode: deviceCode,
      presetName: presetName,
      minTemperature: minTemperature,
      maxTemperature: maxTemperature,
      dangerTemperature: dangerTemperature,
      durationSeconds: durationSeconds,
      isActive: isActive,
    );
  }

  static double _asDouble(dynamic value, {required double fallback}) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static int _asInt(dynamic value, {int fallback = 0}) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static bool _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    return value?.toString().toLowerCase() == 'true';
  }
}
