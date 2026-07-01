<?php

namespace App\Http\Controllers;

use App\Models\Device;
use App\Models\FryerCommand;
use App\Models\FryerLog;
use App\Models\FryerPreset;
use App\Models\FryerResult;
use App\Services\FryerWorkflowGuardService;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class FryerDashboardController extends Controller
{
    public function sendCommand(Request $request, FryerWorkflowGuardService $workflowGuard)
    {
        $data = $request->validate([
            'device_code' => ['required', 'string', 'max:50'],
            'command_type' => ['required', 'string', Rule::in(FryerCommand::supportedTypes())],
            'motor_position' => ['nullable', 'string', Rule::in(['OFF', 'LOW', 'MEDIUM', 'HIGH'])],
            'standby_mode' => ['nullable', 'string', Rule::in(['OFF', 'LOW'])],
        ]);

        $data['command_type'] = $workflowGuard->normalizeCommandType($data['command_type']);
        $data['motor_position'] = isset($data['motor_position']) ? strtoupper($data['motor_position']) : null;
        $data['standby_mode'] = isset($data['standby_mode']) ? strtoupper($data['standby_mode']) : null;

        if ($data['command_type'] === FryerCommand::TYPE_SET_MOTOR && empty($data['motor_position'])) {
            return back()
                ->withInput()
                ->with('error', 'Motor position wajib diisi untuk command SET_MOTOR.');
        }

        if ($data['command_type'] === FryerCommand::TYPE_SET_STANDBY_MODE && empty($data['standby_mode'])) {
            return back()
                ->withInput()
                ->with('error', 'Standby mode wajib diisi untuk command SET_STANDBY_MODE.');
        }

        if ($data['command_type'] !== FryerCommand::TYPE_SET_MOTOR) {
            $data['motor_position'] = null;
        }

        if ($data['command_type'] !== FryerCommand::TYPE_SET_STANDBY_MODE) {
            $data['standby_mode'] = null;
        }

        $latestLog = FryerLog::query()
            ->where('device_code', $data['device_code'])
            ->latest()
            ->first();

        $transitionError = $workflowGuard->validate($latestLog, $data['command_type']);

        if ($transitionError !== null) {
            return back()
                ->withInput()
                ->with('error', $transitionError);
        }

        Device::firstOrCreate(
            ['device_code' => $data['device_code']],
            ['device_name' => $data['device_code'], 'is_active' => true]
        );

        FryerCommand::create([
            'device_code' => $data['device_code'],
            'command_type' => $data['command_type'],
            'motor_position' => $data['motor_position'],
            'standby_mode' => $data['standby_mode'],
            'status' => FryerCommand::STATUS_PENDING,
        ]);

        return redirect()
            ->route('fryer.dashboard', ['device_code' => $data['device_code']])
            ->with('success', "Command {$data['command_type']} berhasil dikirim ke backend.");
    }

    public function index(Request $request)
    {
        $deviceCode = $request->query('device_code', 'FRYER-001');

        $latestLog = FryerLog::where('device_code', $deviceCode)
            ->latest()
            ->first();

        $activePreset = FryerPreset::where('device_code', $deviceCode)
            ->where('is_active', true)
            ->first();

        $monitoringPayload = $latestLog
            ? $latestLog->toMonitoringPayload($activePreset)
            : FryerLog::offlineMonitoringPayload($deviceCode, $activePreset);

        $totalLogs = FryerLog::where('device_code', $deviceCode)->count();
        $completedBatches = FryerLog::where('device_code', $deviceCode)
            ->where('is_finished', true)
            ->count();
        $totalResults = FryerResult::where('device_code', $deviceCode)->count();

        $qualityStats = FryerResult::where('device_code', $deviceCode)
            ->selectRaw('result_status, count(*) as total')
            ->groupBy('result_status')
            ->pluck('total', 'result_status')
            ->toArray();

        $recentResults = FryerResult::where('device_code', $deviceCode)
            ->latest()
            ->limit(5)
            ->get();

        $recentLogs = FryerLog::where('device_code', $deviceCode)
            ->latest()
            ->limit(24)
            ->get()
            ->reverse()
            ->values();

        $finishedLogs = FryerLog::where('device_code', $deviceCode)
            ->where('is_finished', true)
            ->latest()
            ->limit(8)
            ->get();

        $resultMap = FryerResult::whereIn('fryer_log_id', $finishedLogs->pluck('id'))
            ->get()
            ->keyBy('fryer_log_id');

        $finishedHistory = $finishedLogs->map(fn (FryerLog $log): array => [
            'log' => $log,
            'result' => $resultMap->get($log->id),
        ]);

        $pendingUploadLog = FryerLog::where('device_code', $deviceCode)
            ->where('is_finished', true)
            ->whereDoesntHave('fryerResult')
            ->latest()
            ->first();

        $devices = Device::orderBy('device_code')->pluck('device_code');

        $chartLogs = $recentLogs->map(fn (FryerLog $log): array => [
            'time' => $log->created_at?->format('H:i:s'),
            'temperature' => $log->temperature,
            'remaining' => $log->remaining_time,
            'status' => $log->readiness_status ?? $log->status ?? 'OFFLINE',
        ])->toArray();

        return view('fryer.dashboard', compact(
            'deviceCode',
            'latestLog',
            'activePreset',
            'monitoringPayload',
            'totalLogs',
            'completedBatches',
            'totalResults',
            'qualityStats',
            'recentResults',
            'recentLogs',
            'finishedHistory',
            'pendingUploadLog',
            'devices',
            'chartLogs',
        ));
    }
}
