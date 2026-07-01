import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/remote/preset_remote_datasource.dart';
import '../../data/repositories/preset_repository_impl.dart';
import '../../domain/entities/device_preset.dart';
import '../../domain/repositories/preset_repository.dart';
import 'settings_provider.dart';

final presetRemoteDatasourceProvider = Provider<PresetRemoteDatasource>((ref) {
  return PresetRemoteDatasourceImpl(
    dio: ref.watch(dioProvider),
    settings: () => ref.read(appSettingsProvider),
  );
});

final presetRepositoryProvider = Provider<PresetRepository>((ref) {
  return PresetRepositoryImpl(ref.watch(presetRemoteDatasourceProvider));
});

final presetListProvider = FutureProvider<List<DevicePreset>>((ref) {
  return ref.watch(presetRepositoryProvider).getPresets();
});

final activePresetProvider = FutureProvider<DevicePreset>((ref) {
  return ref.watch(presetRepositoryProvider).getActivePreset();
});
