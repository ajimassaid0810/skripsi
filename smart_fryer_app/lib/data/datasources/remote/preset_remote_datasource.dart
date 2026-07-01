import 'package:dio/dio.dart';

import '../../../core/config/app_settings.dart';
import '../../../core/error/failures.dart';
import '../../../core/network/backend_url_resolver.dart';
import '../../dto/preset_dto.dart';
import 'api_payload_parser.dart';

abstract class PresetRemoteDatasource {
  Future<List<PresetDto>> getPresets();
  Future<PresetDto> getActivePreset();
}

class PresetRemoteDatasourceImpl implements PresetRemoteDatasource {
  PresetRemoteDatasourceImpl({
    required Dio dio,
    required AppSettings Function() settings,
  }) : _dio = dio,
       _settings = settings;

  final Dio _dio;
  final AppSettings Function() _settings;

  @override
  Future<PresetDto> getActivePreset() async {
    final settings = _settings();
    final apiBaseUrl = await resolveReachableApiBaseUrl(
      dio: _dio,
      settings: settings,
    );
    final url = '$apiBaseUrl/devices/${settings.deviceCode}/presets/active';

    try {
      final response = await _dio.get<dynamic>(url);
      return PresetDto.fromJson(
        asObjectPayload(response.data, keys: const ['preset']),
      );
    } on DioException {
      throw const NetworkException('Gagal memuat preset aktif.');
    } catch (_) {
      throw const NetworkException('Format preset aktif tidak valid.');
    }
  }

  @override
  Future<List<PresetDto>> getPresets() async {
    final settings = _settings();
    final apiBaseUrl = await resolveReachableApiBaseUrl(
      dio: _dio,
      settings: settings,
    );
    final url = '$apiBaseUrl/devices/${settings.deviceCode}/presets';

    try {
      final response = await _dio.get<dynamic>(url);
      final list = asListPayload(response.data, keys: const ['presets']);
      return list
          .map((item) => PresetDto.fromJson(asStringKeyMap(item)))
          .toList();
    } on DioException {
      throw const NetworkException('Gagal memuat daftar preset.');
    } catch (_) {
      throw const NetworkException('Format daftar preset tidak valid.');
    }
  }
}
