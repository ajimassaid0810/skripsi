import 'package:dio/dio.dart';

import '../../../core/config/app_settings.dart';
import '../../../core/error/failures.dart';
import '../../dto/command_response_dto.dart';

abstract class CommandRemoteDatasource {
  Future<void> sendInitialize();
  Future<void> sendStart();
  Future<void> sendFinishConfirm();
  Future<void> sendEnterStandby();
  Future<void> sendEmergencyStop();
  Future<void> sendSetMotorDegree(int degree);
}

class CommandRemoteDatasourceImpl implements CommandRemoteDatasource {
  CommandRemoteDatasourceImpl({
    required Dio dio,
    required AppSettings Function() settings,
  }) : _dio = dio,
       _settings = settings;

  final Dio _dio;
  final AppSettings Function() _settings;

  @override
  Future<void> sendEmergencyStop() => _post('emergency-stop');

  @override
  Future<void> sendEnterStandby() => _post('enter-standby');

  @override
  Future<void> sendFinishConfirm() => _post('finish-confirm');

  @override
  Future<void> sendInitialize() => _post('initialize');

  @override
  Future<void> sendSetMotorDegree(int degree) =>
      _post('service/motor-degree', data: {'degree': degree});

  @override
  Future<void> sendStart() => _post('start');

  Future<void> _post(String suffix, {Map<String, dynamic>? data}) async {
    final settings = _settings();
    final url =
        '${settings.apiBaseUrl}/devices/${settings.deviceCode}/commands/$suffix';

    try {
      final response = await _dio.post<Map<String, dynamic>>(url, data: data);
      CommandResponseDto.fromJson(response.data ?? const {});
    } on DioException catch (error) {
      final message = error.response?.data is Map<String, dynamic>
          ? (error.response?.data['message']?.toString() ?? '')
          : '';

      if (error.response?.statusCode == 422) {
        throw CommandValidationException(
          message.isNotEmpty ? message : 'Command tidak valid.',
        );
      }

      throw NetworkException(
        message.isNotEmpty
            ? message
            : 'Gagal terhubung ke server. Periksa koneksi WiFi.',
      );
    }
  }
}
