import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../../../core/config/app_settings.dart';
import '../../../core/error/failures.dart';
import '../../../core/network/backend_url_resolver.dart';
import '../../dto/process_run_dto.dart';
import 'api_payload_parser.dart';

abstract class HistoryRemoteDatasource {
  Future<List<ProcessRunDto>> getHistory();
  Future<ProcessRunDto> getHistoryDetail(int sessionId);
}

class HistoryRemoteDatasourceImpl implements HistoryRemoteDatasource {
  HistoryRemoteDatasourceImpl({
    required Dio dio,
    required AppSettings Function() settings,
  }) : _dio = dio,
       _settings = settings;

  final Dio _dio;
  final AppSettings Function() _settings;

  @override
  Future<List<ProcessRunDto>> getHistory() async {
    final settings = _settings();
    final apiBaseUrl = await resolveReachableApiBaseUrl(
      dio: _dio,
      settings: settings,
    );
    final url = '$apiBaseUrl/devices/${settings.deviceCode}/history';

    try {
      final response = await _dio.get<dynamic>(url);
      _logResponse('GET history', url, response);

      try {
        final list = asListPayload(
          response.data,
          keys: const ['history', 'runs', 'sessions'],
        );
        return list
            .map((item) => ProcessRunDto.fromJson(asStringKeyMap(item)))
            .toList();
      } catch (error, stackTrace) {
        _logParseError('GET history', url, response.data, error, stackTrace);
        throw NetworkException(
          'Format history proses tidak valid. Detail: ${_shortError(error)}',
        );
      }
    } on DioException catch (error, stackTrace) {
      _logDioError('GET history', url, error, stackTrace);
      throw NetworkException(
        'Gagal memuat history proses. ${_dioErrorDetail(error)}',
      );
    }
  }

  @override
  Future<ProcessRunDto> getHistoryDetail(int sessionId) async {
    final settings = _settings();
    final apiBaseUrl = await resolveReachableApiBaseUrl(
      dio: _dio,
      settings: settings,
    );
    final url = '$apiBaseUrl/devices/${settings.deviceCode}/history/$sessionId';

    try {
      final response = await _dio.get<dynamic>(url);
      _logResponse('GET history detail', url, response);

      try {
        final payload = asObjectPayload(response.data);
        final run = asObjectPayload(payload['run'] ?? payload);
        final events = asListPayload(
          payload['events'] ?? payload,
          keys: const ['events'],
        );
        return ProcessRunDto.fromJson({...run, 'events': events});
      } catch (error, stackTrace) {
        _logParseError(
          'GET history detail',
          url,
          response.data,
          error,
          stackTrace,
        );
        throw NetworkException(
          'Format detail history tidak valid. Detail: ${_shortError(error)}',
        );
      }
    } on DioException catch (error, stackTrace) {
      _logDioError('GET history detail', url, error, stackTrace);
      throw NetworkException(
        'Gagal memuat detail history. ${_dioErrorDetail(error)}',
      );
    }
  }

  void _logResponse(String action, String url, Response<dynamic> response) {
    developer.log(
      '$action OK ${response.statusCode} $url\nbody: ${_compact(response.data)}',
      name: 'SmartFryer.History',
    );
  }

  void _logDioError(
    String action,
    String url,
    DioException error,
    StackTrace stackTrace,
  ) {
    developer.log(
      '$action DioException $url\n'
      'type: ${error.type}\n'
      'message: ${error.message}\n'
      'status: ${error.response?.statusCode}\n'
      'body: ${_compact(error.response?.data)}',
      name: 'SmartFryer.History',
      error: error,
      stackTrace: stackTrace,
    );
  }

  void _logParseError(
    String action,
    String url,
    dynamic payload,
    Object error,
    StackTrace stackTrace,
  ) {
    developer.log(
      '$action parse error $url\nbody: ${_compact(payload)}',
      name: 'SmartFryer.History',
      error: error,
      stackTrace: stackTrace,
    );
  }

  String _dioErrorDetail(DioException error) {
    final status = error.response?.statusCode;
    final body = _compact(error.response?.data);

    if (status != null) {
      return 'Status: $status. Body: $body';
    }

    return 'Detail: ${error.message ?? error.type.name}';
  }

  String _shortError(Object error) {
    final text = error.toString();
    return text.length <= 160 ? text : '${text.substring(0, 160)}...';
  }

  String _compact(dynamic value) {
    final text = value?.toString() ?? 'null';
    final normalized = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return normalized.length <= 600
        ? normalized
        : '${normalized.substring(0, 600)}...';
  }
}
