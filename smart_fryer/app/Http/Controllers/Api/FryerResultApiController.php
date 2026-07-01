<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\FryerLog;
use App\Models\FryerResult;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class FryerResultApiController extends Controller
{
    private const VALID_STATUSES = ['baik', 'kurang_baik', 'gosong', 'gagal'];

    /**
     * GET /api/fryer/results?device_code=FRYER-001
     */
    public function index(Request $request): JsonResponse
    {
        $deviceCode = $request->query('device_code');

        $results = FryerResult::query()
            ->when($deviceCode, fn ($q, $v) => $q->where('device_code', $v))
            ->latest()
            ->get()
            ->map(fn (FryerResult $r): array => [
                'id'                 => $r->id,
                'device_code'        => $r->device_code,
                'frying_session_id'  => $r->frying_session_id,
                'fryer_log_id'       => $r->fryer_log_id,
                'log_id'             => $r->fryer_log_id,
                'preset_id'          => $r->preset_id,
                'preset_name'        => $r->preset_name,
                'final_temperature'  => $r->final_temperature,
                'duration_seconds'   => $r->duration_seconds,
                'result_status'      => $r->result_status,
                'result_note'        => $r->result_note ?? $r->operator_note,
                'image_url'          => $r->image_url,
                'finished_at'        => $r->finished_at?->format('Y-m-d H:i:s') ?? $r->fried_at?->format('Y-m-d H:i:s'),
                'created_at'         => $r->created_at?->format('Y-m-d H:i:s'),
            ]);

        return response()->json($results);
    }

    /**
     * POST /api/fryer/results (multipart/form-data)
     */
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'device_code'        => ['required', 'string', 'max:50'],
            'frying_session_id'  => ['nullable', 'integer'],
            'fryer_log_id'       => ['nullable', 'integer'],
            'preset_id'          => ['nullable', 'integer'],
            'preset_name'        => ['nullable', 'string', 'max:255'],
            'final_temperature'  => ['nullable', 'numeric'],
            'duration_seconds'   => ['nullable', 'integer'],
            'result_status'      => ['required', 'string', Rule::in(self::VALID_STATUSES)],
            'result_note'        => ['nullable', 'string'],
            'image'              => ['required', 'image', 'mimes:jpg,jpeg,png', 'max:5120'],
        ]);

        if (! empty($data['fryer_log_id'])) {
            $log = FryerLog::find($data['fryer_log_id']);

            if ($log && ! $log->is_finished) {
                return response()->json([
                    'success' => false,
                    'message' => 'Proses penggorengan belum selesai. Upload hasil hanya bisa dilakukan setelah status SELESAI.',
                ], 422);
            }

            if ($log && FryerResult::where('fryer_log_id', $log->id)->exists()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Hasil untuk proses ini sudah pernah diupload.',
                ], 422);
            }
        }

        // Simpan gambar
        $imagePath = $request->file('image')->store('fryer-results', 'public');

        $result = FryerResult::create([
            'device_code'        => $data['device_code'],
            'frying_session_id'  => $data['frying_session_id'] ?? null,
            'fryer_log_id'       => $data['fryer_log_id'] ?? null,
            'log_id'             => $data['fryer_log_id'] ?? null,
            'preset_id'          => $data['preset_id'] ?? null,
            'preset_name'        => $data['preset_name'] ?? null,
            'final_temperature'  => $data['final_temperature'] ?? null,
            'duration_seconds'   => $data['duration_seconds'] ?? null,
            'result_status'      => $data['result_status'],
            'result_note'        => $data['result_note'] ?? null,
            'image_path'         => $imagePath,
            'result_photo'       => $imagePath,
            'finished_at'        => now(),
            'fried_at'           => now(),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Hasil penggorengan berhasil disimpan',
            'data'    => [
                'id'                => $result->id,
                'frying_session_id' => $result->frying_session_id,
                'fryer_log_id'      => $result->fryer_log_id,
                'device_code'       => $result->device_code,
                'result_status'     => $result->result_status,
                'image_url'         => $result->image_url,
                'finished_at'       => $result->finished_at?->format('Y-m-d H:i:s'),
            ],
        ], 201);
    }
}
