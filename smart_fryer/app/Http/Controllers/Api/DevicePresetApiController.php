<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\FryerPreset;
use Illuminate\Http\JsonResponse;

class DevicePresetApiController extends Controller
{
    private const DEFAULT_PRESET = [
        'id' => 0,
        'preset_name' => 'Default',
        'min_temp' => 160.0,
        'max_temp' => 180.0,
        'danger_temp' => 200.0,
        'duration_seconds' => 300,
        'motor_open_step' => 768,
        'motor_close_step' => 0,
        'motor_low_step' => 256,
        'motor_medium_step' => 512,
        'motor_high_step' => 768,
        'is_active' => true,
    ];

    public function index(string $deviceCode): JsonResponse
    {
        $presets = FryerPreset::query()
            ->where('device_code', $deviceCode)
            ->orderByDesc('is_active')
            ->orderBy('preset_name')
            ->get()
            ->map(fn (FryerPreset $preset): array => $this->serializePreset($preset))
            ->values();

        return response()->json($presets);
    }

    public function active(string $deviceCode): JsonResponse
    {
        $preset = FryerPreset::query()
            ->where('device_code', $deviceCode)
            ->where('is_active', true)
            ->first();

        if (! $preset) {
            return response()->json(array_merge(self::DEFAULT_PRESET, [
                'device_code' => $deviceCode,
                'target_temperature' => 170.0,
            ]));
        }

        return response()->json($this->serializePreset($preset));
    }

    private function serializePreset(FryerPreset $preset): array
    {
        return [
            'id' => $preset->id,
            'device_code' => $preset->device_code,
            'preset_name' => $preset->preset_name,
            'min_temp' => $preset->min_temp,
            'max_temp' => $preset->max_temp,
            'danger_temp' => $preset->danger_temp,
            'target_temperature' => $preset->targetTemperature(),
            'duration_seconds' => $preset->duration_seconds,
            'motor_open_step' => $preset->motor_open_step,
            'motor_close_step' => $preset->motor_close_step,
            'motor_low_step' => $preset->motor_low_step,
            'motor_medium_step' => $preset->motor_medium_step,
            'motor_high_step' => $preset->motor_high_step,
            'is_active' => (bool) $preset->is_active,
        ];
    }
}
