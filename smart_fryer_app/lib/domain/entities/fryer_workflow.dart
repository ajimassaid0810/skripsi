import '../../core/constants/device_state.dart';
import '../../core/network/ws_connection_status.dart';
import 'monitoring_snapshot.dart';

enum FryerWorkflowPhase {
  uninitialized,
  initializing,
  heating,
  ready,
  cooking,
  finished,
  systemError,
  overheat,
  offline,
  sensorError,
}

enum FryerIssueSeverity { info, warning, critical }

class FryerIssue {
  const FryerIssue({
    required this.code,
    required this.message,
    required this.severity,
  });

  final String code;
  final String message;
  final FryerIssueSeverity severity;
}

class FryerWorkflow {
  const FryerWorkflow({
    required this.phase,
    required this.headline,
    required this.hint,
    required this.canInitialize,
    required this.canStartCooking,
    required this.canFinishConfirm,
    required this.canStandby,
    required this.canEmergencyStop,
    required this.heatingProgress,
    required this.issues,
  });

  final FryerWorkflowPhase phase;
  final String headline;
  final String hint;
  final bool canInitialize;
  final bool canStartCooking;
  final bool canFinishConfirm;
  final bool canStandby;
  final bool canEmergencyStop;
  final double heatingProgress;
  final List<FryerIssue> issues;

  bool get isCritical =>
      issues.any((issue) => issue.severity == FryerIssueSeverity.critical);

  static FryerWorkflow evaluate({
    required MonitoringSnapshot? snapshot,
    required WsConnectionStatus wsStatus,
    required DateTime? lastUpdateAt,
  }) {
    final issues = <FryerIssue>[];
    final now = DateTime.now();
    final stale = lastUpdateAt == null ||
        now.difference(lastUpdateAt) > const Duration(seconds: 5);

    if (wsStatus == WsConnectionStatus.connecting) {
      issues.add(
        const FryerIssue(
          code: 'WS_RECONNECTING',
          message: 'WebSocket reconnecting',
          severity: FryerIssueSeverity.warning,
        ),
      );
    }

    if (snapshot == null) {
      issues.add(
        const FryerIssue(
          code: 'DEVICE_OFFLINE',
          message: 'ESP32 offline or not responding',
          severity: FryerIssueSeverity.critical,
        ),
      );
      return FryerWorkflow._offline(issues);
    }

    final connectionLost = wsStatus == WsConnectionStatus.error ||
        wsStatus == WsConnectionStatus.disconnected;

    if (connectionLost) {
      issues.add(
        const FryerIssue(
          code: 'DEVICE_OFFLINE',
          message: 'ESP32 offline or not responding',
          severity: FryerIssueSeverity.critical,
        ),
      );
    }

    if (stale) {
      issues.add(
        const FryerIssue(
          code: 'DEVICE_TIMEOUT',
          message: 'Last realtime packet is stale',
          severity: FryerIssueSeverity.warning,
        ),
      );
    }

    if (snapshot.currentTemperature <= -100 ||
        snapshot.lastErrorCode == 'SENSOR_ERROR') {
      issues.add(
        const FryerIssue(
          code: 'SENSOR_DISCONNECTED',
          message: 'Thermocouple sensor disconnected',
          severity: FryerIssueSeverity.critical,
        ),
      );
      return FryerWorkflow._sensorError(snapshot, issues);
    }

    if (snapshot.currentTemperature.isNaN ||
        snapshot.currentTemperature.isInfinite ||
        snapshot.currentTemperature < -20 ||
        snapshot.currentTemperature > 350) {
      issues.add(
        const FryerIssue(
          code: 'INVALID_TEMPERATURE',
          message: 'Invalid temperature packet received',
          severity: FryerIssueSeverity.critical,
        ),
      );
      return FryerWorkflow._sensorError(snapshot, issues);
    }

    if (snapshot.isDangerZone || snapshot.lastErrorCode == 'OVERHEAT_DANGER') {
      issues.add(
        const FryerIssue(
          code: 'OVERHEAT',
          message: 'Oil temperature is above safe limit',
          severity: FryerIssueSeverity.critical,
        ),
      );
      return FryerWorkflow._overheat(snapshot, issues);
    }

    if (connectionLost) {
      return FryerWorkflow._offline(issues);
    }

    final heatingProgress = _heatingProgress(snapshot);

    if (snapshot.currentState == DeviceState.error) {
      issues.add(
        const FryerIssue(
          code: 'SYSTEM_ERROR',
          message: 'System stopped or entered error state',
          severity: FryerIssueSeverity.critical,
        ),
      );
      return FryerWorkflow._systemError(snapshot, issues);
    }

    if (snapshot.currentState == DeviceState.idle ||
        snapshot.currentState == DeviceState.standby) {
      return FryerWorkflow(
        phase: FryerWorkflowPhase.uninitialized,
        headline: 'UNINITIALIZED',
        hint: 'Initialize system before heating or cooking',
        canInitialize: true,
        canStartCooking: false,
        canFinishConfirm: false,
        canStandby: false,
        canEmergencyStop: false,
        heatingProgress: heatingProgress,
        issues: issues,
      );
    }

    if (snapshot.currentState == DeviceState.initializing) {
      return FryerWorkflow(
        phase: FryerWorkflowPhase.initializing,
        headline: 'INITIALIZING',
        hint: 'Checking sensor, relay, ESP32, and realtime link',
        canInitialize: false,
        canStartCooking: false,
        canFinishConfirm: false,
        canStandby: false,
        canEmergencyStop: true,
        heatingProgress: heatingProgress,
        issues: issues,
      );
    }

    if (snapshot.currentState == DeviceState.cooking || snapshot.processActive) {
      return FryerWorkflow(
        phase: FryerWorkflowPhase.cooking,
        headline: 'COOKING',
        hint: 'Frying session active',
        canInitialize: false,
        canStartCooking: false,
        canFinishConfirm: false,
        canStandby: false,
        canEmergencyStop: true,
        heatingProgress: heatingProgress,
        issues: issues,
      );
    }

    if (snapshot.currentState == DeviceState.waitingConfirmation ||
        snapshot.currentState == DeviceState.finished ||
        snapshot.processFinished ||
        snapshot.waitingConfirmation) {
      return FryerWorkflow(
        phase: FryerWorkflowPhase.finished,
        headline: 'FINISHED',
        hint: 'Batch complete, operator confirmation required',
        canInitialize: false,
        canStartCooking: false,
        canFinishConfirm: snapshot.waitingConfirmation ||
            snapshot.currentState == DeviceState.waitingConfirmation,
        canStandby: !snapshot.waitingConfirmation,
        canEmergencyStop: false,
        heatingProgress: heatingProgress,
        issues: issues,
      );
    }

    if (snapshot.currentState == DeviceState.ready) {
      return FryerWorkflow(
        phase: FryerWorkflowPhase.ready,
        headline: 'READY',
        hint: 'Oil is inside ideal frying range',
        canInitialize: false,
        canStartCooking: snapshot.currentState == DeviceState.ready,
        canFinishConfirm: false,
        canStandby: true,
        canEmergencyStop: false,
        heatingProgress: 1,
        issues: issues,
      );
    }

    if (snapshot.currentState == DeviceState.preheating) {
      return FryerWorkflow(
        phase: FryerWorkflowPhase.heating,
        headline: 'HEATING',
        hint: 'Heating oil to ready temperature',
        canInitialize: false,
        canStartCooking: false,
        canFinishConfirm: false,
        canStandby: false,
        canEmergencyStop: snapshot.currentState == DeviceState.preheating,
        heatingProgress: heatingProgress,
        issues: issues,
      );
    }

    return FryerWorkflow(
      phase: FryerWorkflowPhase.uninitialized,
      headline: 'UNINITIALIZED',
      hint: 'Initialize system before heating or cooking',
      canInitialize: true,
      canStartCooking: false,
      canFinishConfirm: false,
      canStandby: false,
      canEmergencyStop: false,
      heatingProgress: heatingProgress,
      issues: issues,
    );
  }

  static FryerWorkflow _offline(List<FryerIssue> issues) {
    return FryerWorkflow(
      phase: FryerWorkflowPhase.offline,
      headline: 'OFFLINE',
      hint: 'Waiting for ESP32 realtime connection',
      canInitialize: false,
      canStartCooking: false,
      canFinishConfirm: false,
      canStandby: false,
      canEmergencyStop: false,
      heatingProgress: 0,
      issues: issues,
    );
  }

  static FryerWorkflow _sensorError(
    MonitoringSnapshot snapshot,
    List<FryerIssue> issues,
  ) {
    return FryerWorkflow(
      phase: FryerWorkflowPhase.sensorError,
      headline: 'SENSOR ERROR',
      hint: 'Check thermocouple and MAX6675 wiring',
      canInitialize: false,
      canStartCooking: false,
      canFinishConfirm: false,
      canStandby: false,
      canEmergencyStop: snapshot.isActiveProcess,
      heatingProgress: _heatingProgress(snapshot),
      issues: issues,
    );
  }

  static FryerWorkflow _overheat(
    MonitoringSnapshot snapshot,
    List<FryerIssue> issues,
  ) {
    return FryerWorkflow(
      phase: FryerWorkflowPhase.overheat,
      headline: 'OVERHEAT',
      hint: 'Heater must be off, stop operation immediately',
      canInitialize: false,
      canStartCooking: false,
      canFinishConfirm: false,
      canStandby: false,
      canEmergencyStop: snapshot.isActiveProcess || snapshot.isError,
      heatingProgress: 1,
      issues: issues,
    );
  }

  static FryerWorkflow _systemError(
    MonitoringSnapshot snapshot,
    List<FryerIssue> issues,
  ) {
    return FryerWorkflow(
      phase: FryerWorkflowPhase.systemError,
      headline: 'SYSTEM ERROR',
      hint: 'Check fryer condition, then initialize again',
      canInitialize: true,
      canStartCooking: false,
      canFinishConfirm: false,
      canStandby: false,
      canEmergencyStop: false,
      heatingProgress: _heatingProgress(snapshot),
      issues: issues,
    );
  }

  static double _heatingProgress(MonitoringSnapshot snapshot) {
    const readyTemperature = 150.0;
    return (snapshot.currentTemperature / readyTemperature)
        .clamp(0.0, 1.0)
        .toDouble();
  }
}
