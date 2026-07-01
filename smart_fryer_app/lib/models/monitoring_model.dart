class MonitoringModel {
  final String deviceCode;
  final int? fryingSessionId;
  final int? presetId;
  final String? presetName;
  final double? temperature;
  final double? currentTemperature;
  final double? targetTemperature;
  final double? minTemperature;
  final double? maxTemperature;
  final String? status;
  final String? readinessStatus;
  final String currentState;
  final bool canInitialize;
  final bool canStart;
  final bool canStartProcess;
  final bool canFinishConfirm;
  final bool canEnterStandby;
  final bool canManualOverride;
  final bool canEmergencyStop;
  final String? sensorStatus;
  final String? motorStatus;
  final int motorDegree;
  final int motorStepCurrent;
  final int motorStepOpen;
  final int motorStepClose;
  final int motorStepLow;
  final int motorStepMedium;
  final int motorStepHigh;
  final String? buzzerStatus;
  final String? onlineStatus;
  final String heaterStatus;
  final int? wifiRssi;
  final bool processActive;
  final bool processFinished;
  final bool waitingConfirmation;
  final String finishStandbyMode;
  final int remainingTime;
  final int timerRemaining;
  final int? durationSeconds;
  final bool isFinished;
  final bool? canUploadResultServer;
  final int? logId;
  final String? updatedAt;
  final String? lastSeen;

  const MonitoringModel({
    required this.deviceCode,
    this.fryingSessionId,
    this.presetId,
    this.presetName,
    this.temperature,
    this.currentTemperature,
    this.targetTemperature,
    this.minTemperature,
    this.maxTemperature,
    this.status,
    this.readinessStatus,
    required this.currentState,
    required this.canInitialize,
    required this.canStart,
    required this.canStartProcess,
    required this.canFinishConfirm,
    required this.canEnterStandby,
    required this.canManualOverride,
    required this.canEmergencyStop,
    this.sensorStatus,
    this.motorStatus,
    required this.motorDegree,
    required this.motorStepCurrent,
    required this.motorStepOpen,
    required this.motorStepClose,
    required this.motorStepLow,
    required this.motorStepMedium,
    required this.motorStepHigh,
    this.buzzerStatus,
    this.onlineStatus,
    required this.heaterStatus,
    this.wifiRssi,
    required this.processActive,
    required this.processFinished,
    required this.waitingConfirmation,
    required this.finishStandbyMode,
    required this.remainingTime,
    required this.timerRemaining,
    this.durationSeconds,
    required this.isFinished,
    this.canUploadResultServer,
    this.logId,
    this.updatedAt,
    this.lastSeen,
  });

  factory MonitoringModel.fromJson(Map<String, dynamic> json) {
    final remainingTime = _parseInt(json['remaining_time']);
    final timerRemaining = _parseInt(
      json['timer_remaining'],
      fallback: remainingTime,
    );
    final canStart = json.containsKey('can_start')
        ? _parseBool(json['can_start'])
        : _parseBool(json['can_start_process']);

    return MonitoringModel(
      deviceCode: json['device_code']?.toString() ?? '',
      fryingSessionId: _parseIntNullable(json['frying_session_id']),
      presetId: _parseIntNullable(json['preset_id']),
      presetName: json['preset_name']?.toString(),
      temperature: _parseDouble(json['temperature']),
      currentTemperature: _parseDouble(json['current_temperature']) ??
          _parseDouble(json['temperature']),
      targetTemperature: _parseDouble(json['target_temperature']),
      minTemperature: _parseDouble(json['min_temperature']),
      maxTemperature: _parseDouble(json['max_temperature']),
      status: json['status']?.toString(),
      readinessStatus: json['readiness_status']?.toString(),
      currentState: json['current_state']?.toString() ?? 'IDLE',
      canInitialize: _parseBool(json['can_initialize']),
      canStart: canStart,
      canStartProcess: canStart,
      canFinishConfirm: _parseBool(json['can_finish_confirm']),
      canEnterStandby: _parseBool(json['can_enter_standby']),
      canManualOverride: _parseBool(json['can_manual_override']),
      canEmergencyStop: _parseBool(json['can_emergency_stop']),
      sensorStatus: json['sensor_status']?.toString(),
      motorStatus: json['motor_status']?.toString(),
      motorDegree: _parseInt(json['motor_degree']),
      motorStepCurrent: _parseInt(json['motor_step_current']),
      motorStepOpen: _parseInt(json['motor_step_open']),
      motorStepClose: _parseInt(json['motor_step_close']),
      motorStepLow: _parseInt(json['motor_step_low']),
      motorStepMedium: _parseInt(json['motor_step_medium']),
      motorStepHigh: _parseInt(json['motor_step_high']),
      buzzerStatus: json['buzzer_status']?.toString(),
      onlineStatus: json['online_status']?.toString(),
      heaterStatus: json['heater_status']?.toString() ?? 'OFF',
      wifiRssi: _parseIntNullable(json['wifi_rssi']),
      processActive: _parseBool(json['process_active']),
      processFinished: _parseBool(json['process_finished']),
      waitingConfirmation: _parseBool(json['waiting_confirmation']),
      finishStandbyMode: json['finish_standby_mode']?.toString() ?? 'OFF',
      remainingTime: remainingTime,
      timerRemaining: timerRemaining,
      durationSeconds: _parseIntNullable(json['duration_seconds']),
      isFinished: _parseBool(json['is_finished']),
      canUploadResultServer: json.containsKey('can_upload_result')
          ? _parseBool(json['can_upload_result'])
          : null,
      logId: _parseIntNullable(json['log_id']),
      updatedAt: json['updated_at']?.toString(),
      lastSeen: json['last_seen']?.toString(),
    );
  }

  static double? _parseDouble(dynamic val) {
    if (val == null) return null;
    if (val is double) return val;
    if (val is int) return val.toDouble();
    return double.tryParse(val.toString());
  }

  static bool _parseBool(dynamic val) {
    if (val == null) return false;
    if (val is bool) return val;
    if (val is int) return val == 1;
    return val.toString().toLowerCase() == 'true';
  }

  static int _parseInt(dynamic val, {int fallback = 0}) {
    if (val == null) return fallback;
    if (val is int) return val;
    return int.tryParse(val.toString()) ?? fallback;
  }

  static int? _parseIntNullable(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    return int.tryParse(val.toString());
  }

  String get displayStatus => readinessStatus ?? status ?? currentState;

  bool get canUploadResult =>
      canUploadResultServer ?? (isFinished && !processActive);
}
