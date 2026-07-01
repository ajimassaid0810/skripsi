<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\FryerLog;
use App\Models\FryerPreset;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;

class FryerMonitoringApiController extends Controller
{
    private const HEARTBEAT_CACHE_TTL_SECONDS = 120;
    private const HEARTBEAT_FRESH_SECONDS = 15;

    /**
     * GET /api/fryer/monitoring/latest?device_code=FRYER-001
     */
    public function latest(Request $request): JsonResponse
    {
        $deviceCode = $request->query('device_code');

        if (! $deviceCode) {
            return response()->json(['error' => 'device_code wajib diisi'], 422);
        }

        $preset = FryerPreset::where('device_code', $deviceCode)
            ->where('is_active', true)
            ->first();

        $heartbeat = $this->getFreshHeartbeat($deviceCode);

        if ($heartbeat !== null) {
            return response()->json(FryerLog::monitoringPayloadFromRuntime($heartbeat, $preset));
        }

        $log = FryerLog::where('device_code', $deviceCode)->latest()->first();

        if ($log) {
            return response()->json($log->toMonitoringPayload($preset));
        }

        return response()->json(FryerLog::offlineMonitoringPayload($deviceCode, $preset));
    }

    /**
     * POST /api/fryer/monitoring/heartbeat
     */
    public function heartbeat(Request $request): JsonResponse
    {
        $data = $request->validate([
            'device_code' => ['required', 'string', 'max:50'],
            'preset_id' => ['nullable', 'integer'],
            'preset_name' => ['nullable', 'string', 'max:255'],
            'temperature' => ['nullable', 'numeric'],
            'current_temperature' => ['nullable', 'numeric'],
            'target_temperature' => ['nullable', 'numeric'],
            'min_temperature' => ['nullable', 'numeric'],
            'max_temperature' => ['nullable', 'numeric'],
            'current_state' => ['nullable', 'string', 'max:50'],
            'status' => ['nullable', 'string', 'max:50'],
            'sensor_status' => ['nullable', 'string', 'max:50'],
            'motor_status' => ['nullable', 'string', 'max:50'],
            'motor_degree' => ['nullable', 'integer', 'min:0'],
            'motor_step_current' => ['nullable', 'integer', 'min:0'],
            'motor_step_open' => ['nullable', 'integer', 'min:0'],
            'motor_step_close' => ['nullable', 'integer', 'min:0'],
            'motor_step_low' => ['nullable', 'integer', 'min:0'],
            'motor_step_medium' => ['nullable', 'integer', 'min:0'],
            'motor_step_high' => ['nullable', 'integer', 'min:0'],
            'buzzer_status' => ['nullable', 'string', 'max:50'],
            'online_status' => ['nullable', 'string', 'max:50'],
            'heater_status' => ['nullable', 'string', 'max:20'],
            'wifi_rssi' => ['nullable', 'integer'],
            'process_active' => ['nullable', 'boolean'],
            'process_finished' => ['nullable', 'boolean'],
            'waiting_confirmation' => ['nullable', 'boolean'],
            'finish_standby_mode' => ['nullable', 'string', 'max:20'],
            'remaining_time' => ['nullable', 'integer'],
            'timer_remaining' => ['nullable', 'integer'],
            'min_temp' => ['nullable', 'numeric'],
            'max_temp' => ['nullable', 'numeric'],
            'duration_seconds' => ['nullable', 'integer'],
        ]);

        $payload = array_merge($data, [
            'updated_at' => now()->toIso8601String(),
        ]);

        Cache::store('file')->put(
            $this->heartbeatCacheKey($data['device_code']),
            $payload,
            now()->addSeconds(self::HEARTBEAT_CACHE_TTL_SECONDS),
        );

        return response()->json([
            'success' => true,
            'message' => 'Heartbeat monitoring diterima',
        ]);
    }

    private function getFreshHeartbeat(string $deviceCode): ?array
    {
        $payload = Cache::store('file')->get($this->heartbeatCacheKey($deviceCode));

        if (! is_array($payload) || empty($payload['updated_at'])) {
            return null;
        }

        $updatedAt = strtotime((string) $payload['updated_at']);

        if ($updatedAt === false) {
            return null;
        }

        if ((time() - $updatedAt) > self::HEARTBEAT_FRESH_SECONDS) {
            return null;
        }

        return $payload;
    }

    private function heartbeatCacheKey(string $deviceCode): string
    {
        return 'fryer:monitoring:heartbeat:' . $deviceCode;
    }
}
