import 'app_config.dart';

class AppSettings {
  const AppSettings({
    required this.espIp,
    required this.backendBaseUrl,
    required this.deviceCode,
  });

  final String espIp;
  final String backendBaseUrl;
  final String deviceCode;

  String get espHost => normalizeEspAddress(espIp);

  String get wsUrl => 'ws://$espHost:${AppConfig.espWsPort}';

  String get apiBaseUrl {
    final trimmed = backendBaseUrl.trim();
    final normalized = trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;

    if (normalized.endsWith('/api')) {
      return normalized;
    }

    return '$normalized/api';
  }

  AppSettings copyWith({
    String? espIp,
    String? backendBaseUrl,
    String? deviceCode,
  }) {
    return AppSettings(
      espIp: espIp ?? this.espIp,
      backendBaseUrl: backendBaseUrl ?? this.backendBaseUrl,
      deviceCode: deviceCode ?? this.deviceCode,
    );
  }

  Map<String, String> toJson() => {
    'esp_ip': espHost,
    'backend_base_url': backendBaseUrl,
    'device_code': deviceCode,
  };

  static AppSettings defaults() => const AppSettings(
    espIp: AppConfig.defaultEspIp,
    backendBaseUrl: AppConfig.defaultBackendBaseUrl,
    deviceCode: AppConfig.deviceCode,
  );

  factory AppSettings.fromJson(Map<String, String?> json) {
    return AppSettings(
      espIp: json['esp_ip']?.trim().isNotEmpty == true
          ? normalizeEspAddress(json['esp_ip']!)
          : AppConfig.defaultEspIp,
      backendBaseUrl: json['backend_base_url']?.trim().isNotEmpty == true
          ? json['backend_base_url']!.trim()
          : AppConfig.defaultBackendBaseUrl,
      deviceCode: json['device_code']?.trim().isNotEmpty == true
          ? json['device_code']!.trim()
          : AppConfig.deviceCode,
    );
  }

  static String normalizeEspAddress(String value) {
    var input = value.trim();
    if (input.isEmpty) return AppConfig.defaultEspIp;

    input = input.replaceAll('\\', '/');

    final hasScheme = input.contains('://');
    final uri = Uri.tryParse(hasScheme ? input : 'http://$input');
    final host = uri?.host.trim();
    if (host != null && host.isNotEmpty) {
      return host;
    }

    final withoutPath = input.split('/').first;
    final withoutPort = withoutPath.split(':').first.trim();
    return withoutPort.isNotEmpty ? withoutPort : AppConfig.defaultEspIp;
  }
}
