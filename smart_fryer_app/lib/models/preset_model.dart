/// Model preset penggorengan dari backend Laravel.
class PresetModel {
  final int id;
  final String presetName;
  final double minTemp;
  final double maxTemp;
  final double dangerTemp;
  final int durationSeconds;
  final int motorOpenStep;
  final int motorCloseStep;
  final int motorLowStep;
  final int motorMediumStep;
  final int motorHighStep;
  final bool isActive;
  final String? deviceCode;

  const PresetModel({
    required this.id,
    required this.presetName,
    required this.minTemp,
    required this.maxTemp,
    required this.dangerTemp,
    required this.durationSeconds,
    required this.motorOpenStep,
    required this.motorCloseStep,
    required this.motorLowStep,
    required this.motorMediumStep,
    required this.motorHighStep,
    this.isActive = false,
    this.deviceCode,
  });

  factory PresetModel.fromJson(Map<String, dynamic> json) {
    final motorOpenStep = _parseInt(json['motor_open_step'], fallback: 768);
    final motorCloseStep = _parseInt(json['motor_close_step'], fallback: 0);
    final legacyHighStep = motorOpenStep > motorCloseStep ? motorOpenStep : motorCloseStep;
    final motorHighStep = _parseInt(
      json['motor_high_step'],
      fallback: legacyHighStep > 0 ? legacyHighStep : 768,
    );
    final motorMediumStep = _parseInt(
      json['motor_medium_step'],
      fallback: (motorHighStep / 2).round(),
    );
    final motorLowStep = _parseInt(
      json['motor_low_step'],
      fallback: (motorHighStep / 4).round(),
    );

    return PresetModel(
      id: _parseInt(json['id']),
      presetName: json['preset_name']?.toString() ?? 'Default',
      minTemp: _parseDouble(json['min_temp'], 160.0),
      maxTemp: _parseDouble(json['max_temp'], 180.0),
      dangerTemp: _parseDouble(json['danger_temp'], 200.0),
      durationSeconds: _parseInt(json['duration_seconds'], fallback: 300),
      motorOpenStep: motorOpenStep,
      motorCloseStep: motorCloseStep,
      motorLowStep: motorLowStep,
      motorMediumStep: motorMediumStep,
      motorHighStep: motorHighStep,
      isActive: _parseBool(json['is_active']),
      deviceCode: json['device_code']?.toString(),
    );
  }

  /// Preset default ketika backend tidak mengembalikan data
  static PresetModel get defaultPreset => const PresetModel(
        id: 0,
        presetName: 'Default',
        minTemp: 160,
        maxTemp: 180,
        dangerTemp: 200,
        durationSeconds: 300,
        motorOpenStep: 768,
        motorCloseStep: 0,
        motorLowStep: 256,
        motorMediumStep: 512,
        motorHighStep: 768,
      );

  static double _parseDouble(dynamic val, double fallback) {
    if (val == null) return fallback;
    if (val is double) return val;
    if (val is int) return val.toDouble();
    return double.tryParse(val.toString()) ?? fallback;
  }

  static int _parseInt(dynamic val, {int fallback = 0}) {
    if (val == null) return fallback;
    if (val is int) return val;
    return int.tryParse(val.toString()) ?? fallback;
  }

  static bool _parseBool(dynamic val) {
    if (val == null) return false;
    if (val is bool) return val;
    if (val is int) return val == 1;
    return val.toString().toLowerCase() == 'true';
  }
}
