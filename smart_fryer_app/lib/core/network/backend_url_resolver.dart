import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../config/app_settings.dart';

final Map<String, String> _reachableApiBaseUrlCache = {};

Future<String> resolveReachableApiBaseUrl({
  required Dio dio,
  required AppSettings settings,
}) async {
  final cacheKey = '${settings.apiBaseUrl}|${settings.espHost}';
  final cached = _reachableApiBaseUrlCache[cacheKey];
  if (cached != null) return cached;

  for (final candidate in backendApiBaseUrlCandidates(settings)) {
    if (await _canReachBackendHealth(dio, candidate)) {
      _reachableApiBaseUrlCache[cacheKey] = candidate;
      return candidate;
    }
  }

  return settings.apiBaseUrl;
}

List<String> backendApiBaseUrlCandidates(AppSettings settings) {
  final candidates = <String>[];

  void add(String url) {
    if (url.isNotEmpty && !candidates.contains(url)) {
      candidates.add(url);
    }
  }

  add(settings.apiBaseUrl);

  final configuredUri = Uri.tryParse(settings.apiBaseUrl);
  final configuredUsesApNetwork =
      configuredUri?.host.startsWith('192.168.4.') ?? false;
  final espUsesDefaultAp = settings.espHost == AppConfig.defaultEspIp;

  if (configuredUsesApNetwork || espUsesDefaultAp) {
    final scheme = configuredUri?.scheme.isNotEmpty == true
        ? configuredUri!.scheme
        : 'http';
    final port = configuredUri?.hasPort == true ? configuredUri!.port : 8000;

    for (var host = 2; host <= 10; host++) {
      add('$scheme://192.168.4.$host:$port/api');
    }
  }

  return candidates;
}

Future<bool> _canReachBackendHealth(Dio dio, String apiBaseUrl) async {
  try {
    final response = await dio.get<dynamic>(
      '$apiBaseUrl/health',
      options: Options(
        connectTimeout: const Duration(milliseconds: 700),
        receiveTimeout: const Duration(milliseconds: 700),
        sendTimeout: const Duration(milliseconds: 700),
      ),
    );

    return response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300;
  } on DioException {
    return false;
  }
}

String resolveBackendAssetUrl(String? assetUrl, String apiBaseUrl) {
  final raw = assetUrl?.trim();
  if (raw == null || raw.isEmpty) return '';

  final baseUri = Uri.tryParse(apiBaseUrl);
  if (baseUri == null || !baseUri.hasScheme || baseUri.host.isEmpty) {
    return raw;
  }

  final assetUri = Uri.tryParse(raw);
  final backendOrigin = _origin(baseUri);

  if (assetUri == null || !assetUri.hasScheme) {
    final path = raw.startsWith('/') ? raw : '/$raw';
    return '$backendOrigin$path';
  }

  if (_isLoopbackHost(assetUri.host)) {
    return Uri(
      scheme: baseUri.scheme,
      host: baseUri.host,
      port: baseUri.hasPort ? baseUri.port : null,
      path: assetUri.path,
      query: assetUri.query,
      fragment: assetUri.fragment,
    ).toString();
  }

  return raw;
}

String _origin(Uri uri) {
  final port = uri.hasPort ? ':${uri.port}' : '';
  return '${uri.scheme}://${uri.host}$port';
}

bool _isLoopbackHost(String host) {
  final normalized = host.toLowerCase();
  return normalized == 'localhost' ||
      normalized == '127.0.0.1' ||
      normalized == '10.0.2.2';
}
