<?php

namespace App\Http\Controllers;

use App\Models\FryerLog;
use App\Models\FryerPreset;
use App\Models\FryerResult;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\Rule;

class FryerResultWebController extends Controller
{
    private const VALID_STATUSES = ['baik', 'kurang_baik', 'gosong', 'gagal'];

    /**
     * GET /fryer/results
     */
    public function index(Request $request)
    {
        $deviceCode = $request->query('device_code');

        $results = FryerResult::query()
            ->when($deviceCode, fn ($q, $v) => $q->where('device_code', $v))
            ->latest()
            ->paginate(12)
            ->withQueryString();

        return view('fryer.results.index', compact('results', 'deviceCode'));
    }

    /**
     * GET /fryer/results/create?log_id={id}
     */
    public function create(Request $request)
    {
        $logId = $request->query('log_id');
        $log   = null;

        if ($logId) {
            $log = FryerLog::find($logId);

            if ($log && ! $log->is_finished) {
                return redirect()->route('fryer.results.index')
                    ->with('error', 'Proses penggorengan belum selesai. Upload hanya bisa dilakukan setelah status SELESAI.');
            }

            if ($log && FryerResult::where('fryer_log_id', $log->id)->exists()) {
                return redirect()->route('fryer.results.index')
                    ->with('error', 'Hasil untuk proses ini sudah pernah diupload.');
            }
        }

        $statuses = self::VALID_STATUSES;

        return view('fryer.results.create', compact('log', 'statuses'));
    }

    /**
     * POST /fryer/results
     */
    public function store(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'device_code'       => ['required', 'string', 'max:50'],
            'fryer_log_id'      => ['nullable', 'integer'],
            'preset_id'         => ['nullable', 'integer'],
            'preset_name'       => ['nullable', 'string', 'max:255'],
            'final_temperature' => ['nullable', 'numeric'],
            'duration_seconds'  => ['nullable', 'integer'],
            'result_status'     => ['required', 'string', Rule::in(self::VALID_STATUSES)],
            'result_note'       => ['nullable', 'string'],
            'image'             => ['required', 'image', 'mimes:jpg,jpeg,png', 'max:5120'],
        ]);

        if (! empty($data['fryer_log_id'])) {
            $log = FryerLog::find($data['fryer_log_id']);
            if ($log && ! $log->is_finished) {
                return back()->with('error', 'Proses penggorengan belum selesai.');
            }

            if ($log && FryerResult::where('fryer_log_id', $log->id)->exists()) {
                return back()->with('error', 'Hasil untuk log ini sudah pernah diupload.');
            }
        }

        $imagePath = $request->file('image')->store('fryer-results', 'public');

        $result = FryerResult::create([
            'device_code'       => $data['device_code'],
            'fryer_log_id'      => $data['fryer_log_id'] ?? null,
            'log_id'            => $data['fryer_log_id'] ?? null,
            'preset_id'         => $data['preset_id'] ?? null,
            'preset_name'       => $data['preset_name'] ?? null,
            'final_temperature' => $data['final_temperature'] ?? null,
            'duration_seconds'  => $data['duration_seconds'] ?? null,
            'result_status'     => $data['result_status'],
            'result_note'       => $data['result_note'] ?? null,
            'operator_note'     => $data['result_note'] ?? null,
            'image_path'        => $imagePath,
            'result_photo'      => $imagePath,
            'finished_at'       => now(),
            'fried_at'          => now(),
        ]);

        return redirect()->route('fryer.results.show', $result)
            ->with('success', 'Hasil penggorengan berhasil disimpan.');
    }

    /**
     * GET /fryer/results/{id}
     */
    public function show(FryerResult $result)
    {
        $log = null;
        if ($result->fryer_log_id) {
            $log = FryerLog::find($result->fryer_log_id);
        }

        return view('fryer.results.show', compact('result', 'log'));
    }
}
