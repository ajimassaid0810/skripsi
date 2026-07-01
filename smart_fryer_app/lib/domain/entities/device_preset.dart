class DevicePreset {
  const DevicePreset({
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

  double get targetTemperature => (minTemperature + maxTemperature) / 2;
}
