import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_settings.dart';
import '../../core/config/settings_storage.dart';
import '../../core/network/dio_client.dart';

class SettingsController extends StateNotifier<AppSettings> {
  SettingsController(this._storage) : super(AppSettings.defaults()) {
    load();
  }

  final SettingsStorage _storage;

  Future<void> load() async {
    state = await _storage.load();
  }

  Future<void> save({
    required String espIp,
    required String backendBaseUrl,
  }) async {
    final next = state.copyWith(
      espIp: AppSettings.normalizeEspAddress(espIp),
      backendBaseUrl: backendBaseUrl.trim(),
    );
    state = next;
    await _storage.save(next);
  }
}

class AppLifecycleController extends StateNotifier<bool> {
  AppLifecycleController() : super(true);

  void setForeground(bool value) => state = value;
}

final settingsStorageProvider = Provider<SettingsStorage>((ref) {
  return SharedPreferencesSettingsStorage();
});

final dioProvider = Provider<Dio>((ref) {
  return DioClient().dio;
});

final appSettingsProvider =
    StateNotifierProvider<SettingsController, AppSettings>((ref) {
      return SettingsController(ref.watch(settingsStorageProvider));
    });

final appLifecycleProvider =
    StateNotifierProvider<AppLifecycleController, bool>((ref) {
      return AppLifecycleController();
    });

final backendHealthProvider = FutureProvider<bool>((ref) async {
  final settings = ref.watch(appSettingsProvider);
  final dio = ref.watch(dioProvider);

  try {
    final response = await dio.get<Map<String, dynamic>>(
      '${settings.apiBaseUrl}/health',
    );
    return response.data?['status'] == 'ok';
  } on DioException {
    return false;
  }
});
