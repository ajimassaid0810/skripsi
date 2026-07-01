import 'package:flutter_test/flutter_test.dart';
import 'package:smart_fryer_app/core/config/app_settings.dart';

void main() {
  test('normalizes ESP32 address before building WebSocket URL', () {
    const backendUrl = 'http://192.168.4.2:8000/api';

    expect(
      const AppSettings(
        espIp: '192.168.4.1',
        backendBaseUrl: backendUrl,
        deviceCode: 'FRYER-001',
      ).wsUrl,
      'ws://192.168.4.1:81',
    );

    expect(
      const AppSettings(
        espIp: 'http://192.168.4.1/',
        backendBaseUrl: backendUrl,
        deviceCode: 'FRYER-001',
      ).wsUrl,
      'ws://192.168.4.1:81',
    );

    expect(
      const AppSettings(
        espIp: 'ws://192.168.4.1:81',
        backendBaseUrl: backendUrl,
        deviceCode: 'FRYER-001',
      ).wsUrl,
      'ws://192.168.4.1:81',
    );
  });
}
