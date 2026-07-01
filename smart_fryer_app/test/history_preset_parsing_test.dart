import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_fryer_app/core/config/app_settings.dart';
import 'package:smart_fryer_app/core/network/backend_url_resolver.dart';
import 'package:smart_fryer_app/data/datasources/remote/history_remote_datasource.dart';
import 'package:smart_fryer_app/data/datasources/remote/preset_remote_datasource.dart';
import 'package:smart_fryer_app/data/dto/preset_dto.dart';
import 'package:smart_fryer_app/data/dto/process_run_dto.dart';

void main() {
  test('app settings accepts backend url with or without api suffix', () {
    const plain = AppSettings(
      espIp: '192.168.1.50',
      backendBaseUrl: 'http://192.168.1.100:8000',
      deviceCode: 'FRYER-001',
    );
    const withApi = AppSettings(
      espIp: '192.168.1.50',
      backendBaseUrl: 'http://192.168.1.100:8000/api/',
      deviceCode: 'FRYER-001',
    );

    expect(plain.apiBaseUrl, 'http://192.168.1.100:8000/api');
    expect(withApi.apiBaseUrl, 'http://192.168.1.100:8000/api');
  });

  test('backend candidates include ESP32 AP client addresses', () {
    const settings = AppSettings(
      espIp: '192.168.4.1',
      backendBaseUrl: 'http://192.168.4.2:8000/api',
      deviceCode: 'FRYER-001',
    );

    final candidates = backendApiBaseUrlCandidates(settings);

    expect(candidates.first, 'http://192.168.4.2:8000/api');
    expect(candidates, contains('http://192.168.4.3:8000/api'));
    expect(candidates, contains('http://192.168.4.10:8000/api'));
  });

  test('backend resolver selects reachable AP backend host', () async {
    const settings = AppSettings(
      espIp: '192.168.4.1',
      backendBaseUrl: 'http://192.168.4.2:8000/api',
      deviceCode: 'FRYER-001',
    );

    final resolved = await resolveReachableApiBaseUrl(
      dio: _dioWithReachableBackendHost('192.168.4.3'),
      settings: settings,
    );

    expect(resolved, 'http://192.168.4.3:8000/api');
  });

  test('preset dto parses string values from backend', () {
    final dto = PresetDto.fromJson({
      'id': '7',
      'device_code': 'FRYER-001',
      'preset_name': 'Ayam Crispy',
      'min_temp': '160.5',
      'max_temp': '180',
      'danger_temp': '200',
      'duration_seconds': '600',
      'is_active': 'true',
    });

    expect(dto.id, 7);
    expect(dto.minTemperature, 160.5);
    expect(dto.durationSeconds, 600);
    expect(dto.isActive, isTrue);
  });

  test('process run dto does not crash on sparse history payload', () {
    final dto = ProcessRunDto.fromJson({
      'id': '12',
      'device_code': 'FRYER-001',
      'preset_name': 'Default',
      'started_at': null,
      'created_at': '2026-06-12T08:15:00+07:00',
      'duration_seconds': '300',
      'final_temperature': '172.3',
      'result_note': 'Matang merata',
      'image_url': 'http://example.test/storage/fryer-results/demo.jpg',
      'events': [
        {
          'id': 'event-1',
          'type': '',
          'title': null,
          'description': null,
          'occurred_at': null,
        },
      ],
    });

    expect(dto.id, 12);
    expect(dto.startedAt.year, 2026);
    expect(dto.finalTemperature, 172.3);
    expect(dto.resultNote, 'Matang merata');
    expect(dto.imageUrl, 'http://example.test/storage/fryer-results/demo.jpg');
    expect(dto.events.single.title, '');
  });

  test('preset datasource parses wrapped json string list payload', () async {
    final datasource = PresetRemoteDatasourceImpl(
      dio: _dioWithPayload(
        jsonEncode({
          'data': {
            'presets': [
              {
                'id': '9',
                'device_code': 'FRYER-001',
                'preset_name': 'Kentang',
                'min_temp': '150',
                'max_temp': '175',
                'danger_temp': '205',
                'duration_seconds': '420',
                'is_active': 1,
              },
            ],
          },
        }),
      ),
      settings: () => _settings,
    );

    final presets = await datasource.getPresets();

    expect(presets, hasLength(1));
    expect(presets.single.id, 9);
    expect(presets.single.presetName, 'Kentang');
    expect(presets.single.isActive, isTrue);
  });

  test('history datasource parses wrapped map payload', () async {
    final datasource = HistoryRemoteDatasourceImpl(
      dio: _dioWithPayload({
        'data': {
          'history': [
            <dynamic, dynamic>{
              'id': '12',
              'device_code': 'FRYER-001',
              'preset_name': 'Ayam',
              'started_at': '2026-06-12T08:15:00+07:00',
              'duration_seconds': '300',
              'final_state': 'FINISHED',
            },
          ],
        },
      }),
      settings: () => _settings,
    );

    final runs = await datasource.getHistory();

    expect(runs, hasLength(1));
    expect(runs.single.id, 12);
    expect(runs.single.finalState, 'FINISHED');
  });
}

const _settings = AppSettings(
  espIp: '192.168.1.50',
  backendBaseUrl: 'http://192.168.1.100:8000',
  deviceCode: 'FRYER-001',
);

Dio _dioWithPayload(dynamic payload) {
  final dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            data: payload,
            statusCode: 200,
          ),
        );
      },
    ),
  );

  return dio;
}

Dio _dioWithReachableBackendHost(String host) {
  final dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final isHealth = options.uri.path.endsWith('/api/health');
        if (isHealth && options.uri.host == host) {
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              data: const {'status': 'ok'},
              statusCode: 200,
            ),
          );
          return;
        }

        handler.reject(
          DioException.connectionError(
            requestOptions: options,
            reason: 'unreachable',
          ),
        );
      },
    ),
  );

  return dio;
}
