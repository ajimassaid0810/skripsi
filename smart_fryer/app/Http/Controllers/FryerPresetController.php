<?php

namespace App\Http\Controllers;

use App\Models\Device;
use App\Models\FryerPreset;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;

class FryerPresetController extends Controller
{
    /**
     * GET /fryer/presets
     */
    public function index(Request $request)
    {
        $deviceCode = $request->query('device_code');

        $presets = FryerPreset::query()
            ->when($deviceCode, fn ($q, $v) => $q->where('device_code', $v))
            ->orderByDesc('is_active')
            ->orderBy('preset_name')
            ->get();

        $devices = Device::orderBy('device_code')->get();

        return view('fryer.presets.index', compact('presets', 'devices', 'deviceCode'));
    }

    /**
     * GET /fryer/presets/create
     */
    public function create()
    {
        $devices = Device::orderBy('device_code')->get();

        return view('fryer.presets.create', compact('devices'));
    }

    /**
     * POST /fryer/presets
     */
    public function store(Request $request): RedirectResponse
    {
        $data = $this->validatedData($request);

        FryerPreset::create($data);

        return redirect()->route('fryer.presets.index')
            ->with('success', 'Preset berhasil ditambahkan.');
    }

    /**
     * GET /fryer/presets/{id}/edit
     */
    public function edit(FryerPreset $preset)
    {
        $devices = Device::orderBy('device_code')->get();

        return view('fryer.presets.edit', compact('preset', 'devices'));
    }

    /**
     * PUT /fryer/presets/{id}
     */
    public function update(Request $request, FryerPreset $preset): RedirectResponse
    {
        $data = $this->validatedData($request);
        $preset->update($data);

        return redirect()->route('fryer.presets.index')
            ->with('success', 'Preset berhasil diperbarui.');
    }

    /**
     * DELETE /fryer/presets/{id}
     */
    public function destroy(FryerPreset $preset): RedirectResponse
    {
        $preset->delete();

        return redirect()->route('fryer.presets.index')
            ->with('success', 'Preset berhasil dihapus.');
    }

    /**
     * POST /fryer/presets/{id}/set-active
     * Set satu preset aktif, nonaktifkan preset lain dengan device_code sama.
     */
    public function setActive(FryerPreset $preset): RedirectResponse
    {
        // Nonaktifkan semua preset dengan device_code yang sama
        FryerPreset::where('device_code', $preset->device_code)
            ->update(['is_active' => false]);

        $preset->update(['is_active' => true]);

        return redirect()->route('fryer.presets.index')
            ->with('success', "Preset \"{$preset->preset_name}\" sekarang aktif.");
    }

    protected function validatedData(Request $request): array
    {
        $data = $request->validate([
            'device_code'      => ['required', 'string', 'max:50'],
            'preset_name'      => ['required', 'string', 'max:255'],
            'min_temp'         => ['required', 'numeric'],
            'max_temp'         => ['required', 'numeric', 'gt:min_temp'],
            'danger_temp'      => ['required', 'numeric', 'gt:max_temp'],
            'duration_seconds' => ['required', 'integer', 'min:1'],
            'motor_low_step'   => ['required', 'integer', 'min:1'],
            'motor_medium_step'=> ['required', 'integer', 'gt:motor_low_step'],
            'motor_high_step'  => ['required', 'integer', 'gt:motor_medium_step'],
        ]);

        $data['motor_open_step'] = $data['motor_high_step'];
        $data['motor_close_step'] = $data['motor_high_step'];

        return $data;
    }
}
