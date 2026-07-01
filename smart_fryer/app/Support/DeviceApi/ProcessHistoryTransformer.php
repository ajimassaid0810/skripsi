<?php

namespace App\Support\DeviceApi;

use App\Models\FryerCommand;
use App\Models\FryerLog;
use App\Models\FryerResult;
use App\Models\FryingSession;
use Carbon\CarbonInterface;
use Illuminate\Support\Collection;
use Illuminate\Support\Str;

class ProcessHistoryTransformer
{
    public function runSummary(FryingSession $session): array
    {
        $result = $session->result;
        $startedAt = $session->started_at;
        $endedAt = $session->ended_at;

        $durationSeconds = $result?->duration_seconds
            ?? $session->duration_seconds
            ?? ($startedAt && $endedAt ? $startedAt->diffInSeconds($endedAt) : 0);

        return [
            'id' => $session->id,
            'device_code' => $session->device_code,
            'preset_id' => $session->preset_id,
            'preset_name' => $session->preset_name ?? 'Default',
            'started_at' => $startedAt?->toIso8601String(),
            'ended_at' => $endedAt?->toIso8601String(),
            'duration_seconds' => (int) $durationSeconds,
            'final_state' => $this->finalState($session),
            'result_status' => $result?->result_status,
            'result_note' => $result?->result_note ?? $result?->operator_note,
            'final_temperature' => $result?->final_temperature,
            'image_url' => $result?->image_url,
        ];
    }

    public function runSummaryFromLog(FryerLog $log): array
    {
        $result = $log->fryerResult;
        $endedAt = $log->finished_at ?? $result?->finished_at ?? $result?->fried_at ?? $log->created_at;
        $durationSeconds = $result?->duration_seconds ?? $log->duration_seconds ?? 0;
        $startedAt = $endedAt && $durationSeconds > 0
            ? $endedAt->copy()->subSeconds((int) $durationSeconds)
            : $log->created_at;

        return [
            'id' => -1 * (int) $log->id,
            'device_code' => $log->device_code,
            'preset_id' => $log->preset_id,
            'preset_name' => $log->preset_name ?? 'Default',
            'started_at' => $startedAt?->toIso8601String(),
            'ended_at' => $endedAt?->toIso8601String(),
            'duration_seconds' => (int) $durationSeconds,
            'final_state' => 'FINISHED',
            'result_status' => $result?->result_status,
            'result_note' => $result?->result_note ?? $result?->operator_note,
            'final_temperature' => $result?->final_temperature ?? $log->temperature,
            'image_url' => $result?->image_url,
        ];
    }

    public function runSummaryFromResult(FryerResult $result): array
    {
        $log = $result->fryerLog;
        $endedAt = $result->finished_at ?? $result->fried_at ?? $result->created_at;
        $durationSeconds = $result->duration_seconds ?? $log?->duration_seconds ?? 0;
        $startedAt = $endedAt && $durationSeconds > 0
            ? $endedAt->copy()->subSeconds((int) $durationSeconds)
            : ($log?->created_at ?? $result->created_at);

        return [
            'id' => -1 * (int) $result->id,
            'device_code' => $result->device_code,
            'preset_id' => $result->preset_id ?? $log?->preset_id,
            'preset_name' => $result->preset_name ?? $log?->preset_name ?? 'Default',
            'started_at' => $startedAt?->toIso8601String(),
            'ended_at' => $endedAt?->toIso8601String(),
            'duration_seconds' => (int) $durationSeconds,
            'final_state' => 'FINISHED',
            'result_status' => $result->result_status,
            'result_note' => $result->result_note ?? $result->operator_note,
            'final_temperature' => $result->final_temperature ?? $log?->temperature,
            'image_url' => $result->image_url,
        ];
    }

    public function events(FryingSession $session): array
    {
        $window = $this->timeWindow($session);
        $events = collect();

        $events = $events
            ->merge($this->commandEvents($session, $window['start'], $window['end']))
            ->merge($this->logEvents($session, $window['start'], $window['end']))
            ->merge($this->resultEvents($session));

        return $events
            ->sortBy('occurred_at')
            ->values()
            ->all();
    }

    public function eventsFromLog(FryerLog $log): array
    {
        $result = $log->fryerResult;
        $durationSeconds = $result?->duration_seconds ?? $log->duration_seconds ?? 0;
        $endedAt = $log->finished_at ?? $result?->finished_at ?? $result?->fried_at ?? $log->created_at ?? now();
        $startedAt = $durationSeconds > 0
            ? $endedAt->copy()->subSeconds((int) $durationSeconds)
            : ($log->created_at ?? $endedAt);

        $start = $startedAt->copy()->subSeconds(10);
        $end = $endedAt->copy()->addSeconds(10);

        return $this->logEventsForDevice($log->device_code, $start, $end)
            ->merge($this->resultEventsFromLog($log))
            ->sortBy('occurred_at')
            ->values()
            ->all();
    }

    public function eventsFromResult(FryerResult $result): array
    {
        if ($result->fryerLog instanceof FryerLog) {
            return $this->eventsFromLog($result->fryerLog);
        }

        return $this->resultEventsFromResult($result)
            ->sortBy('occurred_at')
            ->values()
            ->all();
    }

    private function finalState(FryingSession $session): string
    {
        return match ($session->status) {
            FryingSession::STATUS_COMPLETED,
            FryingSession::STATUS_RESULT_UPLOADED => 'FINISHED',
            default => 'ABORTED',
        };
    }

    private function timeWindow(FryingSession $session): array
    {
        $start = $session->started_at ?? $session->created_at ?? now()->subHour();
        $end = $session->ended_at ?? $session->updated_at ?? now();

        return [
            'start' => $start->copy()->subSeconds(10),
            'end' => $end->copy()->addSeconds(10),
        ];
    }

    private function commandEvents(
        FryingSession $session,
        CarbonInterface $start,
        CarbonInterface $end
    ): Collection
    {
        return FryerCommand::query()
            ->where('device_code', $session->device_code)
            ->whereBetween('created_at', [$start, $end])
            ->orderBy('created_at')
            ->get()
            ->map(function (FryerCommand $command): array {
                $label = Str::headline(strtolower(str_replace('_', ' ', $command->command_type)));
                $description = $command->result_message ?: 'Command dikirim ke backend.';

                if ($command->motor_position) {
                    $description .= ' Posisi motor: ' . $command->motor_position . '.';
                }

                return [
                    'id' => 'command-' . $command->id,
                    'type' => 'COMMAND',
                    'title' => $label,
                    'description' => trim($description),
                    'state' => null,
                    'occurred_at' => $command->created_at?->toIso8601String(),
                ];
            });
    }

    private function logEvents(
        FryingSession $session,
        CarbonInterface $start,
        CarbonInterface $end
    ): Collection
    {
        $logs = FryerLog::query()
            ->where('device_code', $session->device_code)
            ->whereBetween('created_at', [$start, $end])
            ->orderBy('created_at')
            ->get();

        return $this->logEventsFromCollection($logs);
    }

    private function logEventsForDevice(
        string $deviceCode,
        CarbonInterface $start,
        CarbonInterface $end
    ): Collection
    {
        $logs = FryerLog::query()
            ->where('device_code', $deviceCode)
            ->whereBetween('created_at', [$start, $end])
            ->orderBy('created_at')
            ->get();

        return $this->logEventsFromCollection($logs);
    }

    private function logEventsFromCollection(Collection $logs): Collection
    {
        $events = collect();
        $lastState = null;

        foreach ($logs as $log) {
            $state = $log->resolveWorkflowState()->value;

            if ($state === $lastState && ! $log->waiting_confirmation && ! $log->process_finished) {
                continue;
            }

            $events->push([
                'id' => 'log-' . $log->id,
                'type' => 'STATE',
                'title' => 'State ' . $state,
                'description' => trim(implode(' | ', array_filter([
                    $log->temperature !== null ? 'Suhu ' . number_format((float) $log->temperature, 1) . ' C' : null,
                    'Heater ' . $log->resolveHeaterStatus(),
                    $log->waiting_confirmation ? 'Menunggu konfirmasi operator' : null,
                    $log->process_finished ? 'Proses selesai' : null,
                ]))),
                'state' => $state,
                'occurred_at' => $log->created_at?->toIso8601String(),
            ]);

            $lastState = $state;
        }

        return $events;
    }

    private function resultEvents(FryingSession $session): Collection
    {
        $result = $session->result;

        if (! $result instanceof FryerResult) {
            return collect();
        }

        return collect([[
            'id' => 'result-' . $result->id,
            'type' => 'RESULT',
            'title' => 'Hasil batch disimpan',
            'description' => trim(implode(' | ', array_filter([
                $result->result_status ? 'Status: ' . strtoupper($result->result_status) : null,
                $result->final_temperature !== null ? 'Suhu akhir ' . number_format((float) $result->final_temperature, 1) . ' C' : null,
                $result->result_note ?? null,
            ]))),
            'state' => $this->finalState($session),
            'occurred_at' => ($result->finished_at ?? $result->created_at)?->toIso8601String(),
        ]]);
    }

    private function resultEventsFromLog(FryerLog $log): Collection
    {
        $result = $log->fryerResult;

        if (! $result instanceof FryerResult) {
            return collect();
        }

        return $this->resultEventsFromResult($result);
    }

    private function resultEventsFromResult(FryerResult $result): Collection
    {
        return collect([[
            'id' => 'result-' . $result->id,
            'type' => 'RESULT',
            'title' => 'Hasil batch disimpan',
            'description' => trim(implode(' | ', array_filter([
                $result->result_status ? 'Status: ' . strtoupper($result->result_status) : null,
                $result->final_temperature !== null ? 'Suhu akhir ' . number_format((float) $result->final_temperature, 1) . ' C' : null,
                $result->result_note ?? null,
            ]))),
            'state' => 'FINISHED',
            'occurred_at' => ($result->finished_at ?? $result->created_at)?->toIso8601String(),
        ]]);
    }
}
