<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Device;
use App\Models\FryingSession;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FryingSessionApiController extends Controller
{
    /**
     * POST /api/fryer/session/start
     */
    public function start(Request $request): JsonResponse
    {
        $data = $request->validate([
            'device_code'      => ['required', 'string', 'max:50'],
            'preset_id'        => ['nullable', 'integer'],
            'preset_name'      => ['nullable', 'string', 'max:255'],
            'target_min_temp'  => ['nullable', 'numeric'],
            'target_max_temp'  => ['nullable', 'numeric'],
            'duration_seconds' => ['nullable', 'integer'],
        ]);

        Device::firstOrCreate(
            ['device_code' => $data['device_code']],
            ['device_name' => $data['device_code'], 'is_active' => true]
        );

        // Tutup session aktif sebelumnya (failsafe)
        FryingSession::where('device_code', $data['device_code'])
            ->whereIn('status', [FryingSession::STATUS_STARTED, FryingSession::STATUS_FRYING])
            ->update(['status' => FryingSession::STATUS_CANCELLED, 'ended_at' => now()]);

        $session = FryingSession::create([
            'device_code'      => $data['device_code'],
            'preset_id'        => $data['preset_id'] ?? null,
            'preset_name'      => $data['preset_name'] ?? 'Default',
            'target_min_temp'  => $data['target_min_temp'] ?? null,
            'target_max_temp'  => $data['target_max_temp'] ?? null,
            'duration_seconds' => $data['duration_seconds'] ?? null,
            'status'           => FryingSession::STATUS_FRYING,
            'started_at'       => now(),
        ]);

        return response()->json([
            'success'           => true,
            'message'           => 'Sesi penggorengan dimulai',
            'frying_session_id' => $session->id,
            'status'            => $session->status,
        ], 201);
    }

    /**
     * POST /api/fryer/session/end
     */
    public function end(Request $request): JsonResponse
    {
        $data = $request->validate([
            'device_code'       => ['required', 'string', 'max:50'],
            'frying_session_id' => ['required', 'integer'],
            'status'            => ['required', 'string'],
        ]);

        $session = FryingSession::where('id', $data['frying_session_id'])
            ->where('device_code', $data['device_code'])
            ->first();

        if (! $session) {
            return response()->json(['success' => false, 'message' => 'Session tidak ditemukan'], 404);
        }

        $newStatus = match (strtolower($data['status'])) {
            'completed', 'selesai' => FryingSession::STATUS_COMPLETED,
            'cancelled', 'stop'    => FryingSession::STATUS_CANCELLED,
            'error'                => FryingSession::STATUS_ERROR,
            default                => FryingSession::STATUS_COMPLETED,
        };

        $session->update(['status' => $newStatus, 'ended_at' => now()]);

        return response()->json([
            'success'           => true,
            'message'           => 'Sesi selesai',
            'frying_session_id' => $session->id,
            'status'            => $session->status,
            'can_upload_result' => $session->canUploadResult(),
        ]);
    }

    /**
     * GET /api/fryer/session/active?device_code=FRYER-001
     */
    public function active(Request $request): JsonResponse
    {
        $deviceCode = $request->query('device_code');

        $session = FryingSession::where('device_code', $deviceCode)
            ->whereIn('status', [FryingSession::STATUS_STARTED, FryingSession::STATUS_FRYING])
            ->latest()
            ->first();

        if (! $session) {
            return response()->json(['active' => false]);
        }

        return response()->json([
            'active'            => true,
            'frying_session_id' => $session->id,
            'preset_id'         => $session->preset_id,
            'preset_name'       => $session->preset_name,
            'duration_seconds'  => $session->duration_seconds,
            'status'            => $session->status,
            'started_at'        => $session->started_at?->format('Y-m-d H:i:s'),
        ]);
    }
}
