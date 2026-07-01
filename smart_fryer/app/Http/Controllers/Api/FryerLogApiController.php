<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Device;
use App\Models\FryerLog;
use App\Models\FryerTemperatureLog;
use App\Models\FryingSession;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;

class FryerLogApiController extends Controller
{
    /**
     * POST /api/fryer/log
     * Temperature log dari ESP32 — disimpan ke fryer_temperature_logs.
     */
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'device_code'        => ['required', 'string', 'max:50'],
            'frying_session_id'  => ['nullable', 'integer'],
            'preset_id'          => ['nullable', 'integer'],
            'preset_name'        => ['nullable', 'string', 'max:255'],
            'temperature'        => ['nullable', 'numeric'],
            'current_temperature'=> ['nullable', 'numeric'],
            'target_temperature' => ['nullable', 'numeric'],
            'min_temperature'    => ['nullable', 'numeric'],
            'max_temperature'    => ['nullable', 'numeric'],
            'current_state'      => ['nullable', 'string', 'max:50'],
            'status'             => ['nullable', 'string', 'max:50'],
            'sensor_status'      => ['nullable', 'string', 'max:50'],
            'motor_status'       => ['nullable', 'string', 'max:50'],
            'motor_degree'       => ['nullable', 'integer', 'min:0'],
            'motor_step_current' => ['nullable', 'integer', 'min:0'],
            'motor_step_open'    => ['nullable', 'integer', 'min:0'],
            'motor_step_close'   => ['nullable', 'integer', 'min:0'],
            'motor_step_low'     => ['nullable', 'integer', 'min:0'],
            'motor_step_medium'  => ['nullable', 'integer', 'min:0'],
            'motor_step_high'    => ['nullable', 'integer', 'min:0'],
            'buzzer_status'      => ['nullable', 'string', 'max:50'],
            'system_status'      => ['nullable', 'string', 'max:50'],
            'online_status'      => ['nullable', 'string', 'max:50'],
            'heater_status'      => ['nullable', 'string', 'max:20'],
            'wifi_rssi'          => ['nullable', 'integer'],
            'process_active'     => ['nullable', 'boolean'],
            'process_finished'   => ['nullable', 'boolean'],
            'waiting_confirmation' => ['nullable', 'boolean'],
            'finish_standby_mode' => ['nullable', 'string', 'max:20'],
            'remaining_time'     => ['nullable', 'integer'],
            'timer_remaining'    => ['nullable', 'integer'],
            'min_temp'           => ['nullable', 'numeric'],
            'max_temp'           => ['nullable', 'numeric'],
            'duration_seconds'   => ['nullable', 'integer'],
        ]);

        // Auto-create device
        Device::firstOrCreate(
            ['device_code' => $data['device_code']],
            ['device_name' => $data['device_code'], 'is_active' => true]
        );

        $sessionId = $data['frying_session_id'] ?? null;
        $temperature = $data['temperature'] ?? $data['current_temperature'] ?? null;
        $minTemp = $data['min_temp'] ?? $data['min_temperature'] ?? null;
        $maxTemp = $data['max_temp'] ?? $data['max_temperature'] ?? null;

        // Jika ada session_id → simpan temperature log
        if ($sessionId && FryingSession::find($sessionId)) {
            FryerTemperatureLog::create([
                'frying_session_id' => $sessionId,
                'device_code'       => $data['device_code'],
                'temperature'       => $temperature,
                'sensor_status'     => $data['sensor_status'] ?? null,
                'motor_status'      => $data['motor_status'] ?? null,
                'buzzer_status'     => $data['buzzer_status'] ?? null,
                'system_status'     => $data['system_status'] ?? $data['status'] ?? null,
                'process_active'    => (bool) ($data['process_active'] ?? false),
                'remaining_time'    => $data['remaining_time'] ?? 0,
            ]);
        }

        $systemStatus = $data['status'] ?? $data['system_status'] ?? $data['current_state'] ?? null;

        // Sumber utama status adalah firmware ESP32.
        $readiness = FryerLog::calculateReadiness(
            sensorStatus:  $data['sensor_status'] ?? null,
            temperature:   isset($temperature) ? (float) $temperature : null,
            minTemp:       isset($minTemp) ? (float) $minTemp : null,
            maxTemp:       isset($maxTemp) ? (float) $maxTemp : null,
            dangerTemp:    null,
            processActive: (bool) ($data['process_active'] ?? false),
            systemStatus:  $systemStatus,
        );

        $status = $systemStatus;
        $waitingConfirmation = (bool) ($data['waiting_confirmation'] ?? false);
        $processFinished = (bool) ($data['process_finished'] ?? false);
        $normalizedStatus = strtoupper(trim((string) $status));

        if (! $waitingConfirmation && $normalizedStatus === 'MENUNGGU KONFIRMASI') {
            $waitingConfirmation = true;
        }

        if (! $processFinished && in_array($normalizedStatus, ['MENUNGGU KONFIRMASI', 'SELESAI DIKONFIRMASI', 'SELESAI'], true)) {
            $processFinished = true;
        }

        $isFinished = $processFinished && ! $waitingConfirmation;
        $finishedAt = $isFinished ? Carbon::now() : null;

        $log = FryerLog::create([
            'device_code'       => $data['device_code'],
            'preset_id'         => $data['preset_id'] ?? null,
            'preset_name'       => $data['preset_name'] ?? 'Default',
            'temperature'       => $temperature,
            'status'            => $status,
            'sensor_status'     => $data['sensor_status'] ?? null,
            'motor_status'      => $data['motor_status'] ?? null,
            'motor_step_current'=> $data['motor_step_current'] ?? 0,
            'motor_step_open'   => $data['motor_step_open'] ?? null,
            'motor_step_close'  => $data['motor_step_close'] ?? null,
            'motor_step_low'    => $data['motor_step_low'] ?? null,
            'motor_step_medium' => $data['motor_step_medium'] ?? null,
            'motor_step_high'   => $data['motor_step_high'] ?? null,
            'buzzer_status'     => $data['buzzer_status'] ?? null,
            'online_status'     => $data['online_status'] ?? null,
            'process_active'    => (bool) ($data['process_active'] ?? false),
            'process_finished'  => $processFinished,
            'waiting_confirmation' => $waitingConfirmation,
            'finish_standby_mode' => $data['finish_standby_mode'] ?? 'OFF',
            'remaining_time'    => $data['remaining_time'] ?? 0,
            'min_temp'          => $minTemp,
            'max_temp'          => $maxTemp,
            'duration_seconds'  => $data['duration_seconds'] ?? null,
            'readiness_status'  => $readiness['readiness_status'],
            'can_start_process' => $readiness['can_start_process'],
            'is_finished'       => $isFinished,
            'finished_at'       => $finishedAt,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Log berhasil disimpan',
            'log_id'  => $log->id,
        ], 201);
    }
}
