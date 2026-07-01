/// Konfigurasi API Smart Fryer
///
/// Ubah [baseUrl] sesuai environment:
///   - Android Emulator  : http://10.0.2.2:8000
///   - HP Fisik          : http://192.168.x.x:8000  (IP laptop)
///   - Web / Desktop     : http://localhost:8000
class ApiConfig {
  ApiConfig._();

  static const String defaultBaseUrl = 'http://10.83.112.1:8000';
  static const String defaultEsp32Url = 'http://192.168.4.1';
  static const String defaultDeviceCode = 'FRYER-001';

  static const Duration requestTimeout = Duration(seconds: 10);

  // SharedPreferences keys
  static const String keyBaseUrl = 'sf_base_url';
  static const String keyEsp32Url = 'sf_esp32_url';
  static const String keyDeviceCode = 'sf_device_code';

  // API paths
  static const String pathMonitoringLatest = '/api/fryer/monitoring/latest';
  static const String pathPresetsActive = '/api/fryer/presets/active';
  static const String pathPresets = '/api/fryer/presets';
  static const String pathLogs = '/api/fryer/logs';
  static const String pathCommands = '/api/fryer/commands';
  static const String pathResults = '/api/fryer/results';
}
