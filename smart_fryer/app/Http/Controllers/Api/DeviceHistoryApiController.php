<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\FryerLog;
use App\Models\FryerResult;
use App\Models\FryingSession;
use App\Support\DeviceApi\ProcessHistoryTransformer;
use Illuminate\Http\JsonResponse;

class DeviceHistoryApiController extends Controller
{
    public function __construct(
        private readonly ProcessHistoryTransformer $transformer
    ) {
    }

    public function index(string $deviceCode): JsonResponse
    {
        $sessions = FryingSession::query()
            ->where('device_code', $deviceCode)
            ->whereNotNull('ended_at')
            ->latest('started_at')
            ->with('result')
            ->get();

        if ($sessions->isNotEmpty()) {
            $runs = $sessions
                ->map(fn (FryingSession $session): array => $this->transformer->runSummary($session))
                ->values();

            return response()->json($runs);
        }

        $results = FryerResult::query()
            ->where('device_code', $deviceCode)
            ->latest('finished_at')
            ->latest('fried_at')
            ->latest()
            ->with('fryerLog')
            ->get();

        if ($results->isNotEmpty()) {
            $runs = $results
                ->map(fn (FryerResult $result): array => $this->transformer->runSummaryFromResult($result))
                ->values();

            return response()->json($runs);
        }

        $runs = FryerLog::query()
            ->where('device_code', $deviceCode)
            ->where('is_finished', true)
            ->latest('finished_at')
            ->latest()
            ->with('fryerResult')
            ->get()
            ->map(fn (FryerLog $log): array => $this->transformer->runSummaryFromLog($log))
            ->values();

        return response()->json($runs);
    }

    public function show(string $deviceCode, string $session): JsonResponse
    {
        $historyId = (int) $session;

        if ($historyId > 0) {
            $fryingSession = FryingSession::query()
                ->whereKey($historyId)
                ->where('device_code', $deviceCode)
                ->with('result')
                ->first();

            if ($fryingSession instanceof FryingSession) {
                return response()->json([
                    'run' => $this->transformer->runSummary($fryingSession),
                    'events' => $this->transformer->events($fryingSession),
                ]);
            }
        }

        $logId = abs($historyId);

        $result = FryerResult::query()
            ->whereKey($logId)
            ->where('device_code', $deviceCode)
            ->with('fryerLog')
            ->first();

        if ($result instanceof FryerResult) {
            return response()->json([
                'run' => $this->transformer->runSummaryFromResult($result),
                'events' => $this->transformer->eventsFromResult($result),
            ]);
        }

        $log = FryerLog::query()
            ->whereKey($logId)
            ->where('device_code', $deviceCode)
            ->where('is_finished', true)
            ->with('fryerResult')
            ->firstOrFail();

        return response()->json([
            'run' => $this->transformer->runSummaryFromLog($log),
            'events' => $this->transformer->eventsFromLog($log),
        ]);
    }
}
