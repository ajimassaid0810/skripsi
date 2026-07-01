import '../entities/device_preset.dart';

abstract class PresetRepository {
  Future<List<DevicePreset>> getPresets();
  Future<DevicePreset> getActivePreset();
}
