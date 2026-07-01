<?php

namespace App\Models;

use App\Enums\DeviceWorkflowState;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Support\Carbon;

class FryerLog extends Model
{
    protected $fillable = [
        'device_code',
        'preset_id',
        'preset_name',
        'temperature',
        'status',
        'sensor_status',
        'motor_status',
        'motor_step_current',
        'motor_step_open',
        'motor_step_close',
        'motor_step_low',
        'motor_step_medium',
        'motor_step_high',
        'buzzer_status',
        'online_status',
        'process_active',
        'process_finished',
        'waiting_confirmation',
        'finish_standby_mode',
        'remaining_time',
        'min_temp',
        'max_temp',
        'duration_seconds',
        'readiness_status',
        'can_start_process',
        'is_finished',
        'finished_at',
    ];

    protected $casts = [
        'temperature' => 'float',
        'min_temp' => 'float',
        'max_temp' => 'float',
        'process_active' => 'boolean',
        'process_finished' => 'boolean',
        'waiting_confirmation' => 'boolean',
        'can_start_process' => 'boolean',
        'is_finished' => 'boolean',
        'remaining_time' => 'integer',
        'duration_seconds' => 'integer',
        'motor_step_current' => 'integer',
        'motor_step_open' => 'integer',
        'motor_step_close' => 'integer',
        'motor_step_low' => 'integer',
        'motor_step_medium' => 'integer',
        'motor_step_high' => 'integer',
        'finished_at' => 'datetime',
    ];

    public function preset(): BelongsTo
    {
        return $this->belongsTo(FryerPreset::class, 'preset_id');
    }

    public function fryerResult(): HasOne
    {
        return $this->hasOne(FryerResult::class, 'fryer_log_id');
    }

    public function canUploadResult(): bool
    {
        return $this->is_finished && ! $this->fryerResult()->exists();
    }

    public function resolveWorkflowState(): DeviceWorkflowState
    {
        return DeviceWorkflowState::fromSignals(
            $this->readiness_status ?: $this->status,
            (bool) $this->process_active,
            (bool) $this->waiting_confirmation,
            (bool) $this->process_finished,
        );
    }

    public function resolveTargetTemperature(?FryerPreset $preset = null): ?float
    {
        $min = $this->min_temp ?? $preset?->min_temp;
        $max = $this->max_temp ?? $preset?->max_temp;

        if ($min === null || $max === null) {
            return null;
        }

        return round(($min + $max) / 2, 1);
    }

    public function resolveMotorDegree(?FryerPreset $preset = null): int
    {
        $closeStep = $this->motor_step_close ?? $preset?->motor_close_step ?? 0;
        $lowStep = $this->motor_step_low ?? $preset?->motor_low_step ?? 256;
        $mediumStep = $this->motor_step_medium ?? $preset?->motor_medium_step ?? 512;
        $legacyHighStep = max((int) ($preset?->motor_open_step ?? 0), (int) ($preset?->motor_close_step ?? 0));
        $highStep = $this->motor_step_high ?? $preset?->motor_high_step ?? ($legacyHighStep > 0 ? $legacyHighStep : 768);
        $openStep = $this->motor_step_open ?? $preset?->motor_open_step ?? $highStep;

        $status = strtoupper(trim((string) ($this->motor_status ?? '')));

        if (in_array($status, ['OFF', 'CLOSE', 'CLOSED'], true)) {
            return 0;
        }

        if ($status === 'LOW') {
            return 45;
        }

        if (in_array($status, ['MED', 'MID', 'MEDIUM'], true)) {
            return 90;
        }

        if (in_array($status, ['HIGH', 'OPEN'], true)) {
            return 135;
        }

        $candidates = [
            0 => $closeStep,
            45 => $lowStep,
            90 => $mediumStep,
            135 => max($highStep, $openStep),
        ];

        $current = $this->motor_step_current ?? 0;
        $closestDegree = 0;
        $closestDistance = PHP_INT_MAX;

        foreach ($candidates as $degree => $step) {
            $distance = abs((int) $step - (int) $current);
            if ($distance < $closestDistance) {
                $closestDistance = $distance;
                $closestDegree = $degree;
            }
        }

        return $closestDegree;
    }

    public function resolveHeaterStatus(?FryerPreset $preset = null): string
    {
        return match ($this->resolveWorkflowState()) {
            DeviceWorkflowState::IDLE, DeviceWorkflowState::ERROR => 'OFF',
            DeviceWorkflowState::INITIALIZING, DeviceWorkflowState::PREHEATING, DeviceWorkflowState::COOKING => 'ON',
            DeviceWorkflowState::READY, DeviceWorkflowState::WAITING_CONFIRMATION, DeviceWorkflowState::FINISHED, DeviceWorkflowState::STANDBY => 'HOLD',
        };
    }

    public function buildCommandAvailability(?FryerPreset $preset = null): array
    {
        $state = $this->resolveWorkflowState();

        $canInitialize = in_array($state, [
            DeviceWorkflowState::IDLE,
            DeviceWorkflowState::ERROR,
            DeviceWorkflowState::STANDBY,
            DeviceWorkflowState::FINISHED,
        ], true);

        $canStart = $state === DeviceWorkflowState::READY;
        $canFinishConfirm = $state === DeviceWorkflowState::WAITING_CONFIRMATION;
        $canEnterStandby = in_array($state, [DeviceWorkflowState::READY, DeviceWorkflowState::FINISHED], true);
        $canManualOverride = $state->allowsManualOverride();
        $canEmergencyStop = $state->allowsEmergencyStop();

        return [
            'can_initialize' => $canInitialize,
            'can_start' => $canStart,
            'can_start_process' => $canStart,
            'can_finish_confirm' => $canFinishConfirm,
            'can_enter_standby' => $canEnterStandby,
            'can_manual_override' => $canManualOverride,
            'can_emergency_stop' => $canEmergencyStop,
        ];
    }

    public function toMonitoringPayload(?FryerPreset $preset = null): array
    {
        $displayStatus = $this->readiness_status ?: ($this->status ?: 'OFFLINE');
        $legacyHighStep = max((int) ($preset?->motor_open_step ?? 0), (int) ($preset?->motor_close_step ?? 0));
        $openStep = $this->motor_step_open ?? $preset?->motor_open_step ?? 768;
        $closeStep = $this->motor_step_close ?? $preset?->motor_close_step ?? 0;
        $highStep = $this->motor_step_high ?? $preset?->motor_high_step ?? ($legacyHighStep > 0 ? $legacyHighStep : 768);
        $mediumStep = $this->motor_step_medium ?? $preset?->motor_medium_step ?? max(1, (int) round($highStep / 2));
        $lowStep = $this->motor_step_low ?? $preset?->motor_low_step ?? max(1, (int) round($highStep / 4));
        $targetTemperature = $this->resolveTargetTemperature($preset);
        $currentState = $this->resolveWorkflowState();
        $commandAvailability = $this->buildCommandAvailability($preset);
        $processFinished = (bool) $this->process_finished;
        $waitingConfirmation = (bool) $this->waiting_confirmation;

        return array_merge([
            'device_code' => $this->device_code,
            'frying_session_id' => null,
            'preset_id' => $this->preset_id ?? $preset?->id,
            'preset_name' => $this->preset_name ?? $preset?->preset_name ?? 'Default',
            'temperature' => $this->temperature,
            'current_temperature' => $this->temperature,
            'target_temperature' => $targetTemperature,
            'min_temperature' => $this->min_temp ?? $preset?->min_temp,
            'max_temperature' => $this->max_temp ?? $preset?->max_temp,
            'status' => $this->status ?? $displayStatus,
            'readiness_status' => $displayStatus,
            'current_state' => $currentState->value,
            'sensor_status' => $this->sensor_status,
            'motor_status' => $this->motor_status ?? 'OFF',
            'motor_degree' => $this->resolveMotorDegree($preset),
            'motor_step_current' => $this->motor_step_current ?? 0,
            'motor_step_open' => $openStep,
            'motor_step_close' => $closeStep,
            'motor_step_low' => $lowStep,
            'motor_step_medium' => $mediumStep,
            'motor_step_high' => $highStep,
            'buzzer_status' => $this->buzzer_status,
            'online_status' => $this->online_status ?? 'OFFLINE',
            'heater_status' => $this->resolveHeaterStatus($preset),
            'wifi_rssi' => null,
            'process_active' => (bool) $this->process_active,
            'process_finished' => $processFinished,
            'waiting_confirmation' => $waitingConfirmation,
            'finish_standby_mode' => $this->finish_standby_mode ?? 'OFF',
            'remaining_time' => $this->remaining_time ?? 0,
            'timer_remaining' => $this->remaining_time ?? 0,
            'duration_seconds' => $this->duration_seconds ?? $preset?->duration_seconds,
            'is_finished' => (bool) ($this->is_finished || ($processFinished && ! $waitingConfirmation)),
            'can_upload_result' => $this->canUploadResult(),
            'log_id' => $this->id,
            'updated_at' => $this->updated_at?->format('Y-m-d H:i:s'),
            'last_seen' => $this->updated_at?->toIso8601String(),
        ], $commandAvailability);
    }

    public static function offlineMonitoringPayload(string $deviceCode, ?FryerPreset $preset = null): array
    {
        $targetTemperature = $preset ? $preset->targetTemperature() : 170.0;

        return [
            'device_code' => $deviceCode,
            'frying_session_id' => null,
            'preset_id' => $preset?->id ?? 0,
            'preset_name' => $preset?->preset_name ?? 'Default',
            'temperature' => null,
            'current_temperature' => null,
            'target_temperature' => $targetTemperature,
            'min_temperature' => $preset?->min_temp ?? 160.0,
            'max_temperature' => $preset?->max_temp ?? 180.0,
            'status' => 'OFFLINE',
            'readiness_status' => 'OFFLINE',
            'current_state' => DeviceWorkflowState::IDLE->value,
            'can_initialize' => true,
            'can_start' => false,
            'can_start_process' => false,
            'can_finish_confirm' => false,
            'can_enter_standby' => false,
            'can_manual_override' => true,
            'can_emergency_stop' => false,
            'sensor_status' => 'BELUM DIBACA',
            'motor_status' => 'OFF',
            'motor_degree' => 0,
            'motor_step_current' => 0,
            'motor_step_open' => $preset?->motor_open_step ?? 768,
            'motor_step_close' => $preset?->motor_close_step ?? 0,
            'motor_step_low' => $preset?->motor_low_step ?? 256,
            'motor_step_medium' => $preset?->motor_medium_step ?? 512,
            'motor_step_high' => $preset?->motor_high_step ?? 768,
            'buzzer_status' => 'OFF',
            'online_status' => 'OFFLINE',
            'heater_status' => 'OFF',
            'wifi_rssi' => null,
            'process_active' => false,
            'process_finished' => false,
            'waiting_confirmation' => false,
            'finish_standby_mode' => 'OFF',
            'remaining_time' => 0,
            'timer_remaining' => 0,
            'duration_seconds' => $preset?->duration_seconds ?? 300,
            'is_finished' => false,
            'can_upload_result' => false,
            'log_id' => null,
            'updated_at' => null,
            'last_seen' => null,
        ];
    }

    public static function monitoringPayloadFromRuntime(array $data, ?FryerPreset $preset = null): array
    {
        $temperature = $data['temperature'] ?? $data['current_temperature'] ?? null;
        $minTemp = $data['min_temp'] ?? $data['min_temperature'] ?? null;
        $maxTemp = $data['max_temp'] ?? $data['max_temperature'] ?? null;
        $systemStatus = $data['status'] ?? $data['system_status'] ?? $data['current_state'] ?? null;
        $processActive = (bool) ($data['process_active'] ?? false);
        $waitingConfirmation = (bool) ($data['waiting_confirmation'] ?? false);
        $processFinished = (bool) ($data['process_finished'] ?? false);
        $normalizedStatus = strtoupper(trim((string) $systemStatus));

        if (! $waitingConfirmation && $normalizedStatus === 'MENUNGGU KONFIRMASI') {
            $waitingConfirmation = true;
        }

        if (! $processFinished && in_array($normalizedStatus, ['MENUNGGU KONFIRMASI', 'SELESAI DIKONFIRMASI', 'SELESAI'], true)) {
            $processFinished = true;
        }

        $readiness = self::calculateReadiness(
            sensorStatus: $data['sensor_status'] ?? null,
            temperature: isset($temperature) ? (float) $temperature : null,
            minTemp: isset($minTemp) ? (float) $minTemp : null,
            maxTemp: isset($maxTemp) ? (float) $maxTemp : null,
            dangerTemp: null,
            processActive: $processActive,
            systemStatus: $systemStatus,
        );

        $log = new self();
        $log->forceFill([
            'device_code' => $data['device_code'] ?? '',
            'preset_id' => $data['preset_id'] ?? null,
            'preset_name' => $data['preset_name'] ?? 'Default',
            'temperature' => $temperature,
            'status' => $systemStatus,
            'sensor_status' => $data['sensor_status'] ?? null,
            'motor_status' => $data['motor_status'] ?? null,
            'motor_step_current' => $data['motor_step_current'] ?? 0,
            'motor_step_open' => $data['motor_step_open'] ?? null,
            'motor_step_close' => $data['motor_step_close'] ?? null,
            'motor_step_low' => $data['motor_step_low'] ?? null,
            'motor_step_medium' => $data['motor_step_medium'] ?? null,
            'motor_step_high' => $data['motor_step_high'] ?? null,
            'buzzer_status' => $data['buzzer_status'] ?? null,
            'online_status' => $data['online_status'] ?? null,
            'process_active' => $processActive,
            'process_finished' => $processFinished,
            'waiting_confirmation' => $waitingConfirmation,
            'finish_standby_mode' => $data['finish_standby_mode'] ?? 'OFF',
            'remaining_time' => $data['remaining_time'] ?? $data['timer_remaining'] ?? 0,
            'min_temp' => $minTemp,
            'max_temp' => $maxTemp,
            'duration_seconds' => $data['duration_seconds'] ?? null,
            'readiness_status' => $readiness['readiness_status'],
            'can_start_process' => $readiness['can_start_process'],
            'is_finished' => $processFinished && ! $waitingConfirmation,
        ]);

        $log->updated_at = isset($data['updated_at'])
            ? Carbon::parse($data['updated_at'])
            : Carbon::now();

        $payload = $log->toMonitoringPayload($preset);
        $payload['can_upload_result'] = false;
        $payload['log_id'] = null;

        return $payload;
    }

    /**
     * Gunakan status ESP32 sebagai sumber utama. Jika kosong, baru hitung fallback.
     */
    public static function calculateReadiness(
        ?string $sensorStatus,
        ?float $temperature,
        ?float $minTemp,
        ?float $maxTemp,
        ?float $dangerTemp,
        bool $processActive,
        ?string $systemStatus = null
    ): array {
        $normalizedStatus = self::normalizeSystemStatus($systemStatus);

        if ($normalizedStatus !== null) {
            $state = DeviceWorkflowState::fromSignals($normalizedStatus, $processActive);

            return [
                'readiness_status' => $normalizedStatus,
                'can_start_process' => $state === DeviceWorkflowState::READY && ! $processActive,
            ];
        }

        if ($processActive) {
            return [
                'readiness_status' => 'MENGGORENG',
                'can_start_process' => false,
            ];
        }

        if ($sensorStatus !== 'NORMAL') {
            return [
                'readiness_status' => 'SENSOR ERROR',
                'can_start_process' => false,
            ];
        }

        if ($temperature === null || $minTemp === null || $maxTemp === null) {
            return [
                'readiness_status' => 'SENSOR ERROR',
                'can_start_process' => false,
            ];
        }

        if ($dangerTemp !== null && $temperature >= $dangerTemp) {
            return [
                'readiness_status' => 'BAHAYA PANAS',
                'can_start_process' => false,
            ];
        }

        if ($temperature < $minTemp) {
            return [
                'readiness_status' => 'BELUM READY',
                'can_start_process' => false,
            ];
        }

        if ($temperature >= $minTemp && $temperature <= $maxTemp) {
            return [
                'readiness_status' => 'READY',
                'can_start_process' => true,
            ];
        }

        if ($temperature > $maxTemp && ($dangerTemp === null || $temperature < $dangerTemp)) {
            return [
                'readiness_status' => 'TERLALU PANAS',
                'can_start_process' => false,
            ];
        }

        return [
            'readiness_status' => 'OFFLINE',
            'can_start_process' => false,
        ];
    }

    private static function normalizeSystemStatus(?string $systemStatus): ?string
    {
        if ($systemStatus === null) {
            return null;
        }

        $status = strtoupper(trim($systemStatus));

        if ($status === '') {
            return null;
        }

        return match ($status) {
            'INIT',
            'INITIALIZING',
            'PREHEATING',
            'READY',
            'BELUM READY',
            'BELUM SESUAI',
            'MENGGORENG',
            'COOKING',
            'MENUNGGU KONFIRMASI',
            'WAITING_CONFIRMATION',
            'SELESAI',
            'SELESAI DIKONFIRMASI',
            'FINISHED',
            'STANDBY',
            'STOP MANUAL',
            'EMERGENCY STOP',
            'TERLALU PANAS',
            'BAHAYA PANAS',
            'SENSOR ERROR',
            'GAGAL SENSOR',
            'ERROR',
            'OFFLINE',
            'ONLINE' => $status,
            default => $status,
        };
    }
}
