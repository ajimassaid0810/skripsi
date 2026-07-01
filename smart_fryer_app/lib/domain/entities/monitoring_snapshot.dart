import '../../core/constants/device_state.dart';

class MonitoringSnapshot {
  const MonitoringSnapshot({
    required this.deviceCode,
    required this.currentState,
    required this.currentTemperature,
    required this.targetTemperature,
    required this.minTemperature,
    required this.maxTemperature,
    required this.motorDegree,
    this.motorStatus = 'OFF',
    required this.heaterStatus,
    required this.timerRemaining,
    required this.waitingConfirmation,
    required this.processFinished,
    required this.processActive,
    required this.onlineStatus,
    required this.wifiRssi,
    required this.lastErrorCode,
    required this.uptimeSeconds,
    this.warningOverheat = false,
    this.warningMessage = '',
  });

  final String deviceCode;
  final String currentState;
  final double currentTemperature;
  final double targetTemperature;
  final double minTemperature;
  final double maxTemperature;
  final int motorDegree;
  final String motorStatus;
  final String heaterStatus;
  final int timerRemaining;
  final bool waitingConfirmation;
  final bool processFinished;
  final bool processActive;
  final String onlineStatus;
  final int wifiRssi;
  final String lastErrorCode;
  final int uptimeSeconds;
  final bool warningOverheat;
  final String warningMessage;

  bool get isIdle => currentState == DeviceState.idle;
  bool get isInitializing => currentState == DeviceState.initializing;
  bool get isPreheating => currentState == DeviceState.preheating;
  bool get isReady => currentState == DeviceState.ready;
  bool get isCooking => currentState == DeviceState.cooking;
  bool get isWaitingConfirmation =>
      currentState == DeviceState.waitingConfirmation;
  bool get isFinished => currentState == DeviceState.finished;
  bool get isStandby => currentState == DeviceState.standby;
  bool get isError => currentState == DeviceState.error;

  bool get isActiveProcess =>
      isCooking || isPreheating || isWaitingConfirmation || isInitializing;

  bool get canInitialize => isIdle || isError || isStandby;
  bool get canStart => isReady;
  bool get canFinishConfirm => isWaitingConfirmation;
  bool get canEnterStandby => isFinished || isReady;
  bool get canEmergencyStop => isActiveProcess;

  bool get isOverheatWarning =>
      warningOverheat || currentTemperature > maxTemperature;

  bool get isColdZone => currentTemperature < 120;
  bool get isHeatingZone =>
      currentTemperature >= 120 && currentTemperature < 150;
  bool get isIdealZone =>
      currentTemperature >= 150 && currentTemperature <= 175;
  bool get isHeavyLoadZone =>
      currentTemperature > 175 && currentTemperature <= 185;
  bool get isDangerZone => currentTemperature > 185;

  String get operatorHeadline {
    if (isDangerZone || isError) return 'OVERHEAT';
    if (isWaitingConfirmation || waitingConfirmation) return 'SELESAI';
    if (isCooking || processActive || isHeavyLoadZone) return 'MENGGORENG';
    if (isReady || isIdealZone) return 'READY';
    if (isInitializing || isPreheating || isHeatingZone) return 'PEMANASAN';
    return 'BELUM READY';
  }

  String get operatorHint {
    if (isDangerZone || isError) return 'Minyak terlalu panas';
    if (isWaitingConfirmation || waitingConfirmation) {
      return 'Konfirmasi operator dibutuhkan';
    }
    if (isCooking || processActive) return 'Proses sedang berjalan';
    if (isReady || isIdealZone) return 'Zona goreng ideal';
    if (isInitializing || isPreheating || isHeatingZone) {
      return 'Tunggu suhu naik';
    }
    return 'Minyak belum siap';
  }

  String get timerDisplay {
    final minutes = timerRemaining ~/ 60;
    final seconds = timerRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double get tempProgress {
    if (maxTemperature <= minTemperature) return 0;
    return ((currentTemperature - minTemperature) /
            (maxTemperature - minTemperature))
        .clamp(0.0, 1.0);
  }

  String get motorPositionLabel {
    final normalized = motorStatus.trim().toUpperCase();
    if (normalized == 'MID') return 'MEDIUM';
    if (normalized == 'OFF' ||
        normalized == 'LOW' ||
        normalized == 'MEDIUM' ||
        normalized == 'HIGH') {
      return normalized;
    }

    if (motorDegree <= 0) return 'OFF';
    if (motorDegree <= 45) return 'LOW';
    if (motorDegree <= 90) return 'MEDIUM';
    return 'HIGH';
  }

  double get motorProgress => (motorDegree / 135).clamp(0.0, 1.0).toDouble();

  static const empty = MonitoringSnapshot(
    deviceCode: '',
    currentState: DeviceState.idle,
    currentTemperature: 0,
    targetTemperature: 0,
    minTemperature: 0,
    maxTemperature: 0,
    motorDegree: 0,
    heaterStatus: 'OFF',
    timerRemaining: 0,
    waitingConfirmation: false,
    processFinished: false,
    processActive: false,
    onlineStatus: 'OFFLINE',
    wifiRssi: 0,
    lastErrorCode: '',
    uptimeSeconds: 0,
  );
}
