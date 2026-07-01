<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\FryerPreset;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FryerPresetApiController extends Controller
{
    private const DEFAULT_PRESET = [
        'id' => 0,
        'preset_name' => 'Default',
        'min_temp' => 160,
        'max_temp' => 180,
        'danger_temp' => 200,
        'duration_seconds' => 300,
        'motor_open_step' => 768,
        'motor_close_step' => 768,
        'motor_low_step' => 256,
        'motor_medium_step' => 512,
        'motor_high_step' => 768,
    ];

    public function active(Request $request): JsonResponse
    {
        $deviceCode = $request->query('device_code');

        if (! $deviceCode) {
            return response()->json(self::DEFAULT_PRESET);
        }

        $preset = FryerPreset::where('device_code', $deviceCode)
            ->where('is_active', true)
            ->first();

        if (! $preset) {
            return response()->json(self::DEFAULT_PRESET);
        }

        return response()->json($this->serializePreset($preset));
    }

    public function index(Request $request): JsonResponse
    {
        $deviceCode = $request->query('device_code');

        $presets = FryerPreset::query()
            ->when($deviceCode, fn ($q, $v) => $q->where('device_code', $v))
            ->orderByDesc('is_active')
            ->orderBy('preset_name')
            ->get()
            ->map(fn (FryerPreset $preset): array => $this->serializePreset($preset))
            ->values();

        return response()->json($presets);
    }

    public function store(Request $request): JsonResponse
    {
        $preset = FryerPreset::create($this->validatedData($request));

        return response()->json($this->serializePreset($preset), 201);
    }

    public function update(Request $request, FryerPreset $preset): JsonResponse
    {
        $preset->update($this->validatedData($request));

        return response()->json($this->serializePreset($preset->fresh()));
    }

    public function destroy(FryerPreset $preset): JsonResponse
    {
        $preset->delete();

        return response()->json([
            'success' => true,
            'message' => 'Preset berhasil dihapus.',
        ]);
    }

    public function setActive(FryerPreset $preset): JsonResponse
    {
        FryerPreset::where('device_code', $preset->device_code)
            ->update(['is_active' => false]);

        $preset->update(['is_active' => true]);

        return response()->json([
            'success' => true,
            'message' => "Preset {$preset->preset_name} sekarang aktif.",
            'preset' => $this->serializePreset($preset->fresh()),
        ]);
    }

    private function validatedData(Request $request): array
    {
        $data = $request->validate([
            'device_code' => ['required', 'string', 'max:50'],
            'preset_name' => ['required', 'string', 'max:255'],
            'min_temp' => ['required', 'numeric'],
            'max_temp' => ['required', 'numeric', 'gt:min_temp'],
            'danger_temp' => ['required', 'numeric', 'gt:max_temp'],
            'duration_seconds' => ['required', 'integer', 'min:1'],
            'motor_low_step' => ['required', 'integer', 'min:1'],
            'motor_medium_step' => ['required', 'integer', 'gt:motor_low_step'],
            'motor_high_step' => ['required', 'integer', 'gt:motor_medium_step'],
        ]);

        $data['motor_open_step'] = $data['motor_high_step'];
        $data['motor_close_step'] = $data['motor_high_step'];

        return $data;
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
