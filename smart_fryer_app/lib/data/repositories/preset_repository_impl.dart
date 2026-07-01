import '../../domain/entities/device_preset.dart';
import '../../domain/repositories/preset_repository.dart';
import '../datasources/remote/preset_remote_datasource.dart';

class PresetRepositoryImpl implements PresetRepository {
  const PresetRepositoryImpl(this.datasource);

  final PresetRemoteDatasource datasource;

  @override
  Future<DevicePreset> getActivePreset() async {
    return (await datasource.getActivePreset()).toEntity();
  }

  @override
  Future<List<DevicePreset>> getPresets() async {
    final presets = await datasource.getPresets();
    return presets.map((preset) => preset.toEntity()).toList();
  }
}
