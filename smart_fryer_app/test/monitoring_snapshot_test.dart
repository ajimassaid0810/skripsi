import 'package:flutter_test/flutter_test.dart';
import 'package:smart_fryer_app/core/constants/device_state.dart';
import 'package:smart_fryer_app/domain/entities/monitoring_snapshot.dart';

void main() {
  test('monitoring snapshot exposes command gating helpers', () {
    const snapshot = MonitoringSnapshot(
      deviceCode: 'FRYER-001',
      currentState: DeviceState.ready,
      currentTemperature: 170,
      targetTemperature: 170,
      minTemperature: 160,
      maxTemperature: 180,
      motorDegree: 90,
      heaterStatus: 'HOLD',
      timerRemaining: 0,
      waitingConfirmation: false,
      processFinished: false,
      processActive: false,
      onlineStatus: 'ONLINE',
      wifiRssi: -45,
      lastErrorCode: '',
      uptimeSeconds: 42,
    );

    expect(snapshot.canInitialize, isFalse);
    expect(snapshot.canStart, isTrue);
    expect(snapshot.canFinishConfirm, isFalse);
    expect(snapshot.canEnterStandby, isTrue);
    expect(snapshot.canEmergencyStop, isFalse);
  });

  test('monitoring snapshot overheat warning uses max temperature', () {
    const snapshot = MonitoringSnapshot(
      deviceCode: 'FRYER-001',
      currentState: DeviceState.cooking,
      currentTemperature: 181,
      targetTemperature: 170,
      minTemperature: 160,
      maxTemperature: 180,
      motorDegree: 135,
      heaterStatus: 'ON',
      timerRemaining: 60,
      waitingConfirmation: false,
      processFinished: false,
      processActive: true,
      onlineStatus: 'ONLINE',
      wifiRssi: -40,
      lastErrorCode: '',
      uptimeSeconds: 120,
    );

    expect(snapshot.isOverheatWarning, isTrue);
  });

  test('monitoring snapshot exposes normalized motor position', () {
    const snapshot = MonitoringSnapshot(
      deviceCode: 'FRYER-001',
      currentState: DeviceState.cooking,
      currentTemperature: 170,
      targetTemperature: 170,
      minTemperature: 160,
      maxTemperature: 180,
      motorDegree: 88,
      motorStatus: 'mid',
      heaterStatus: 'ON',
      timerRemaining: 60,
      waitingConfirmation: false,
      processFinished: false,
      processActive: true,
      onlineStatus: 'ONLINE',
      wifiRssi: -40,
      lastErrorCode: '',
      uptimeSeconds: 120,
    );

    expect(snapshot.motorPositionLabel, 'MEDIUM');
    expect(snapshot.motorProgress, closeTo(0.65, 0.01));
  });
}
