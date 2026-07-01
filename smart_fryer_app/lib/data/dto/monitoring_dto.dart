import '../../domain/entities/monitoring_snapshot.dart';

class MonitoringDto {
  const MonitoringDto({
    required this.deviceCode,
    required this.currentState,
    required this.currentTemperature,
    required this.targetTemperature,
    required this.minTemperature,
    required this.maxTemperature,
    required this.motorDegree,
    required this.motorStatus,
    required this.heaterStatus,
    required this.timerRemaining,
    required this.waitingConfirmation,
    required this.processFinished,
    required this.processActive,
    required this.onlineStatus,
    required this.wifiRssi,
    required this.lastErrorCode,
    required this.uptimeSeconds,
    required this.warningOverheat,
    required this.warningMessage,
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

  factory MonitoringDto.fromJson(Map<String, dynamic> json) {
    double asDouble(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse('$value') ?? 0;
    }

    int asInt(dynamic value) {
      if (value is num) return value.toInt();
      return int.tryParse('$value') ?? 0;
    }

    bool asBool(dynamic value) {
      if (value is bool) return value;
      if (value is num) return value != 0;
      return '$value'.toLowerCase() == 'true';
    }

    return MonitoringDto(
      deviceCode: json['device_code']?.toString() ?? '',
      currentState: json['current_state']?.toString() ?? 'IDLE',
      currentTemperature: asDouble(json['current_temperature']),
      targetTemperature: asDouble(json['target_temperature']),
      minTemperature: asDouble(json['min_temperature']),
      maxTemperature: asDouble(json['max_temperature']),
      motorDegree: asInt(json['motor_degree']),
      motorStatus: json['motor_status']?.toString() ?? '',
      heaterStatus: json['heater_status']?.toString() ?? 'OFF',
      timerRemaining: asInt(json['timer_remaining']),
      waitingConfirmation: asBool(json['waiting_confirmation']),
      processFinished: asBool(json['process_finished']),
      processActive: asBool(json['process_active']),
      onlineStatus: json['online_status']?.toString() ?? 'OFFLINE',
      wifiRssi: asInt(json['wifi_rssi']),
      lastErrorCode: json['last_error_code']?.toString() ?? '',
      uptimeSeconds: asInt(json['uptime_seconds']),
      warningOverheat: asBool(json['warning_overheat']),
      warningMessage: json['warning_message']?.toString() ?? '',
    );
  }

  MonitoringSnapshot toEntity() {
    return MonitoringSnapshot(
      deviceCode: deviceCode,
      currentState: currentState,
      currentTemperature: currentTemperature,
      targetTemperature: targetTemperature,
      minTemperature: minTemperature,
      maxTemperature: maxTemperature,
      motorDegree: motorDegree,
      motorStatus: motorStatus,
      heaterStatus: heaterStatus,
      timerRemaining: timerRemaining,
      waitingConfirmation: waitingConfirmation,
      processFinished: processFinished,
      processActive: processActive,
      onlineStatus: onlineStatus,
      wifiRssi: wifiRssi,
      lastErrorCode: lastErrorCode,
      uptimeSeconds: uptimeSeconds,
      warningOverheat: warningOverheat,
      warningMessage: warningMessage,
    );
  }
}
