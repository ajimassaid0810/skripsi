<?php

namespace App\Http\Controllers;

use App\Models\FryerLog;
use App\Models\FryerPreset;
use Illuminate\Http\Request;

class FryerMonitoringController extends Controller
{
    /**
     * GET /fryer/monitoring
     */
    public function index(Request $request)
    {
        $deviceCode = $request->query('device_code', 'FRYER-001');

        [
            'latestLog' => $latestLog,
            'activePreset' => $activePreset,
            'monitoringPayload' => $monitoringPayload,
            'recentLogs' => $recentLogs,
            'canUploadResult' => $canUploadResult,
            'finishedLogId' => $finishedLogId,
        ] = $this->monitoringState($deviceCode);

        return view('fryer.monitoring', compact(
            'deviceCode',
            'latestLog',
            'activePreset',
            'monitoringPayload',
            'recentLogs',
            'canUploadResult',
            'finishedLogId'
        ));
    }

    private function monitoringState(string $deviceCode): array
    {
        $latestLog = FryerLog::where('device_code', $deviceCode)
            ->latest()
            ->first();

        $activePreset = FryerPreset::where('device_code', $deviceCode)
            ->where('is_active', true)
            ->first();

        $monitoringPayload = $latestLog
            ? $latestLog->toMonitoringPayload($activePreset)
            : FryerLog::offlineMonitoringPayload($deviceCode, $activePreset);

        $recentLogs = FryerLog::where('device_code', $deviceCode)
            ->latest()
            ->limit(20)
            ->get();

        $pendingUploadLog = FryerLog::where('device_code', $deviceCode)
            ->where('is_finished', true)
            ->whereDoesntHave('fryerResult')
            ->latest()
            ->first();

        return [
            'latestLog' => $latestLog,
            'activePreset' => $activePreset,
            'monitoringPayload' => $monitoringPayload,
            'recentLogs' => $recentLogs,
            'canUploadResult' => $pendingUploadLog !== null,
            'finishedLogId' => $pendingUploadLog?->id,
        ];
    }
}
