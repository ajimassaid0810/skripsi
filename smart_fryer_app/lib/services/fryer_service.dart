import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config/api_config.dart';
import '../models/fryer_result_model.dart';
import '../models/monitoring_model.dart';
import '../models/preset_model.dart';

/// Service utama untuk komunikasi dengan backend Laravel.
class FryerService {
  FryerService._();

  // ─────────────────────────────────────────────
  // GET: Monitoring terbaru
  // GET {baseUrl}/api/fryer/monitoring/latest?device_code=...
  // ─────────────────────────────────────────────
  static Future<MonitoringModel?> getLatestMonitoring({
    required String baseUrl,
    required String deviceCode,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl${ApiConfig.pathMonitoringLatest}')
          .replace(queryParameters: {'device_code': deviceCode});

      final response = await http
          .get(uri, headers: _jsonHeaders())
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return MonitoringModel.fromJson(data);
      }
      return null;
    } on SocketException {
      throw FryerServiceException(
        'Tidak dapat terhubung ke server. Pastikan Laravel berjalan dan Base URL benar.',
      );
    } on TimeoutException {
      throw FryerServiceException('Koneksi timeout. Periksa jaringan dan Base URL.');
    } catch (e) {
      throw FryerServiceException('Error: ${e.toString()}');
    }
  }

  // ─────────────────────────────────────────────
  // GET: Preset aktif
  // GET {baseUrl}/api/fryer/presets/active?device_code=...
  // ─────────────────────────────────────────────
  static Future<PresetModel> getActivePreset({
    required String baseUrl,
    required String deviceCode,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl${ApiConfig.pathPresetsActive}')
          .replace(queryParameters: {'device_code': deviceCode});

      final response = await http
          .get(uri, headers: _jsonHeaders())
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return PresetModel.fromJson(data);
      }
      return PresetModel.defaultPreset;
    } on SocketException {
      throw FryerServiceException('Tidak dapat terhubung ke server.');
    } on TimeoutException {
      throw FryerServiceException('Koneksi timeout.');
    } catch (_) {
      return PresetModel.defaultPreset;
    }
  }

  // ─────────────────────────────────────────────
  // GET: Daftar preset
  // GET {baseUrl}/api/fryer/presets?device_code=...
  // ─────────────────────────────────────────────
  static Future<List<PresetModel>> getPresets({
    required String baseUrl,
    required String deviceCode,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl${ApiConfig.pathPresets}')
          .replace(queryParameters: {'device_code': deviceCode});

      final response = await http
          .get(uri, headers: _jsonHeaders())
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        return list
            .map((e) => PresetModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on SocketException {
      throw FryerServiceException('Tidak dapat terhubung ke server.');
    } on TimeoutException {
      throw FryerServiceException('Koneksi timeout.');
    } catch (e) {
      throw FryerServiceException('Error: ${e.toString()}');
    }
  }

  static Future<PresetModel> createPreset({
    required String baseUrl,
    required String deviceCode,
    required String presetName,
    required double minTemp,
    required double maxTemp,
    required double dangerTemp,
    required int durationSeconds,
    required int motorLowStep,
    required int motorMediumStep,
    required int motorHighStep,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl${ApiConfig.pathPresets}');
      final response = await http
          .post(
            uri,
            headers: _jsonHeaders(),
            body: jsonEncode({
              'device_code': deviceCode,
              'preset_name': presetName,
              'min_temp': minTemp,
              'max_temp': maxTemp,
              'danger_temp': dangerTemp,
              'duration_seconds': durationSeconds,
              'motor_low_step': motorLowStep,
              'motor_medium_step': motorMediumStep,
              'motor_high_step': motorHighStep,
            }),
          )
          .timeout(ApiConfig.requestTimeout);

      return _parsePresetResponse(response, successStatusCodes: {200, 201});
    } on FryerServiceException {
      rethrow;
    } on SocketException {
      throw FryerServiceException('Tidak dapat terhubung ke server.');
    } on TimeoutException {
      throw FryerServiceException('Koneksi timeout.');
    } catch (e) {
      throw FryerServiceException('Error: ${e.toString()}');
    }
  }

  static Future<PresetModel> updatePreset({
    required String baseUrl,
    required int presetId,
    required String deviceCode,
    required String presetName,
    required double minTemp,
    required double maxTemp,
    required double dangerTemp,
    required int durationSeconds,
    required int motorLowStep,
    required int motorMediumStep,
    required int motorHighStep,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl${ApiConfig.pathPresets}/$presetId');
      final response = await http
          .put(
            uri,
            headers: _jsonHeaders(),
            body: jsonEncode({
              'device_code': deviceCode,
              'preset_name': presetName,
              'min_temp': minTemp,
              'max_temp': maxTemp,
              'danger_temp': dangerTemp,
              'duration_seconds': durationSeconds,
              'motor_low_step': motorLowStep,
              'motor_medium_step': motorMediumStep,
              'motor_high_step': motorHighStep,
            }),
          )
          .timeout(ApiConfig.requestTimeout);

      return _parsePresetResponse(response, successStatusCodes: {200});
    } on FryerServiceException {
      rethrow;
    } on SocketException {
      throw FryerServiceException('Tidak dapat terhubung ke server.');
    } on TimeoutException {
      throw FryerServiceException('Koneksi timeout.');
    } catch (e) {
      throw FryerServiceException('Error: ${e.toString()}');
    }
  }

  static Future<void> deletePreset({
    required String baseUrl,
    required int presetId,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl${ApiConfig.pathPresets}/$presetId');
      final response = await http
          .delete(uri, headers: _jsonHeaders())
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode != 200) {
        throw FryerServiceException(_extractErrorMessage(response));
      }
    } on FryerServiceException {
      rethrow;
    } on SocketException {
      throw FryerServiceException('Tidak dapat terhubung ke server.');
    } on TimeoutException {
      throw FryerServiceException('Koneksi timeout.');
    } catch (e) {
      throw FryerServiceException('Error: ${e.toString()}');
    }
  }

  static Future<void> setActivePreset({
    required String baseUrl,
    required int presetId,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl${ApiConfig.pathPresets}/$presetId/set-active');
      final response = await http
          .post(uri, headers: _jsonHeaders(), body: jsonEncode({}))
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode != 200) {
        throw FryerServiceException(_extractErrorMessage(response));
      }
    } on FryerServiceException {
      rethrow;
    } on SocketException {
      throw FryerServiceException('Tidak dapat terhubung ke server.');
    } on TimeoutException {
      throw FryerServiceException('Koneksi timeout.');
    } catch (e) {
      throw FryerServiceException('Error: ${e.toString()}');
    }
  }

  // ─────────────────────────────────────────────
  // GET: Riwayat hasil penggorengan
  // GET {baseUrl}/api/fryer/results?device_code=...
  // ─────────────────────────────────────────────
  static Future<List<FryerResultModel>> getResults({
    required String baseUrl,
    required String deviceCode,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl${ApiConfig.pathResults}')
          .replace(queryParameters: {'device_code': deviceCode});

      final response = await http
          .get(uri, headers: _jsonHeaders())
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        return list
            .map((e) => FryerResultModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on SocketException {
      throw FryerServiceException('Tidak dapat terhubung ke server.');
    } on TimeoutException {
      throw FryerServiceException('Koneksi timeout.');
    } catch (e) {
      throw FryerServiceException('Error: ${e.toString()}');
    }
  }

  // ─────────────────────────────────────────────
  // POST: Upload hasil penggorengan (multipart/form-data)
  // POST {baseUrl}/api/fryer/results
  // ─────────────────────────────────────────────
  static Future<bool> uploadResult({
    required String baseUrl,
    required String deviceCode,
    int? fryingSessionId,
    int? fryerLogId,
    int? presetId,
    String? presetName,
    double? finalTemperature,
    int? durationSeconds,
    required String resultStatus,
    String? resultNote,
    required File imageFile,
  }) async {
    // Cek ukuran file (max 5MB)
    final fileSize = await imageFile.length();
    if (fileSize > 5 * 1024 * 1024) {
      throw FryerServiceException(
        'Ukuran gambar terlalu besar. Gunakan gambar maksimal 5MB.',
      );
    }

    try {
      final uri = Uri.parse('$baseUrl${ApiConfig.pathResults}');
      final request = http.MultipartRequest('POST', uri)
        ..headers['Accept'] = 'application/json';

      // Field wajib
      request.fields['device_code'] = deviceCode;
      request.fields['result_status'] = resultStatus;

      // Field opsional
      if (fryingSessionId != null) request.fields['frying_session_id'] = '$fryingSessionId';
      if (fryerLogId != null) request.fields['fryer_log_id'] = '$fryerLogId';
      if (presetId != null) request.fields['preset_id'] = '$presetId';
      if (presetName != null) request.fields['preset_name'] = presetName;
      if (finalTemperature != null) {
        request.fields['final_temperature'] = finalTemperature.toStringAsFixed(1);
      }
      if (durationSeconds != null) {
        request.fields['duration_seconds'] = '$durationSeconds';
      }
      if (resultNote != null && resultNote.isNotEmpty) {
        request.fields['result_note'] = resultNote;
      }

      // Tentukan MIME type dari ekstensi path
      final lowerPath = imageFile.path.toLowerCase();
      final mimeType = lowerPath.endsWith('.png')
          ? MediaType('image', 'png')
          : MediaType('image', 'jpeg');

      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: mimeType,
        ),
      );

      final streamed = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      }

      // Parse error dari Laravel
      String errorMsg = 'Upload gagal (${response.statusCode})';
      try {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        errorMsg = body['message'] as String? ??
            body['error'] as String? ??
            errorMsg;
      } catch (_) {}
      throw FryerServiceException(errorMsg);
    } on FryerServiceException {
      rethrow;
    } on SocketException {
      throw FryerServiceException('Tidak dapat terhubung ke server.');
    } on TimeoutException {
      throw FryerServiceException('Koneksi timeout saat upload.');
    } catch (e) {
      throw FryerServiceException('Error upload: ${e.toString()}');
    }
  }

  // ─────────────────────────────────────────────
  // Test koneksi
  // ─────────────────────────────────────────────
  static Future<String> testConnection({
    required String baseUrl,
    required String deviceCode,
  }) async {
    try {
      await getLatestMonitoring(baseUrl: baseUrl, deviceCode: deviceCode);
      return 'Koneksi berhasil! Backend Laravel merespons.';
    } on FryerServiceException catch (e) {
      return 'Gagal: ${e.message}';
    } catch (e) {
      return 'Gagal: ${e.toString()}';
    }
  }

  static Future<void> sendBackendCommand({
    required String baseUrl,
    required String deviceCode,
    required String commandType,
    String? motorPosition,
    String? standbyMode,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl${ApiConfig.pathCommands}');
      final response = await http
          .post(
            uri,
            headers: _jsonHeaders(),
            body: jsonEncode({
              'device_code': deviceCode,
              'command_type': commandType,
              if (motorPosition != null) 'motor_position': motorPosition,
              if (standbyMode != null) 'standby_mode': standbyMode,
            }),
          )
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw FryerServiceException(_extractErrorMessage(response));
      }
    } on FryerServiceException {
      rethrow;
    } on SocketException {
      throw FryerServiceException('Tidak dapat terhubung ke backend.');
    } on TimeoutException {
      throw FryerServiceException('Koneksi timeout saat mengirim perintah.');
    } catch (e) {
      throw FryerServiceException('Error command backend: ${e.toString()}');
    }
  }

  static Future<void> sendEsp32Command({
    required String esp32BaseUrl,
    required String path,
    Map<String, String>? queryParameters,
  }) async {
    try {
      final uri = Uri.parse('$esp32BaseUrl$path').replace(
        queryParameters: queryParameters,
      );

      final response = await http
          .get(uri, headers: {'Accept': 'text/html,application/json'})
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 400) {
        throw FryerServiceException(
          'Perintah ke ESP32 gagal (${response.statusCode}).',
        );
      }
    } on FryerServiceException {
      rethrow;
    } on SocketException {
      throw FryerServiceException(
        'Tidak dapat terhubung ke ESP32. Pastikan HP satu jaringan dengan ESP32.',
      );
    } on TimeoutException {
      throw FryerServiceException('Koneksi ke ESP32 timeout.');
    } catch (e) {
      throw FryerServiceException('Error ESP32: ${e.toString()}');
    }
  }

  static Future<String> testEsp32Connection({
    required String esp32BaseUrl,
  }) async {
    try {
      final uri = Uri.parse('$esp32BaseUrl/json');
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode == 200) {
        return 'Koneksi berhasil! ESP32 merespons.';
      }

      return 'Gagal: ESP32 merespons ${response.statusCode}.';
    } on FryerServiceException catch (e) {
      return 'Gagal: ${e.message}';
    } on SocketException {
      return 'Gagal: Tidak dapat terhubung ke ESP32.';
    } on TimeoutException {
      return 'Gagal: Koneksi ke ESP32 timeout.';
    } catch (e) {
      return 'Gagal: ${e.toString()}';
    }
  }

  static Map<String, String> _jsonHeaders() => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  static PresetModel _parsePresetResponse(
    http.Response response, {
    required Set<int> successStatusCodes,
  }) {
    if (successStatusCodes.contains(response.statusCode)) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return PresetModel.fromJson(data);
    }

    throw FryerServiceException(_extractErrorMessage(response));
  }

  static String _extractErrorMessage(http.Response response) {
    try {
      final body = jsonDecode(response.body);

      if (body is Map<String, dynamic>) {
        if (body['message'] is String && (body['message'] as String).isNotEmpty) {
          return body['message'] as String;
        }

        if (body['errors'] is Map<String, dynamic>) {
          final errors = body['errors'] as Map<String, dynamic>;
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            return firstError.first.toString();
          }
        }
      }
    } catch (_) {}

    return 'Request gagal (${response.statusCode}).';
  }
}

/// Exception khusus untuk error dari FryerService
class FryerServiceException implements Exception {
  final String message;
  const FryerServiceException(this.message);

  @override
  String toString() => message;
}
