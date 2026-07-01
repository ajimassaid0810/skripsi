import 'package:shared_preferences/shared_preferences.dart';

import 'app_settings.dart';

abstract class SettingsStorage {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

class SharedPreferencesSettingsStorage implements SettingsStorage {
  @override
  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings.fromJson({
      'esp_ip': prefs.getString('esp_ip'),
      'backend_base_url': prefs.getString('backend_base_url'),
      'device_code': prefs.getString('device_code'),
    });
  }

  @override
  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('esp_ip', settings.espIp);
    await prefs.setString('backend_base_url', settings.backendBaseUrl);
    await prefs.setString('device_code', settings.deviceCode);
  }
}
