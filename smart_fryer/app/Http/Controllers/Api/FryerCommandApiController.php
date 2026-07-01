<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Device;
use App\Models\FryerCommand;
use App\Models\FryerLog;
use App\Services\FryerWorkflowGuardService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Validation\Rule;

class FryerCommandApiController extends Controller
{
    public function store(Request $request, FryerWorkflowGuardService $workflowGuard): JsonResponse
    {
        if ($request->filled('command_type')) {
            $request->merge([
                'command_type' => $workflowGuard->normalizeCommandType((string) $request->input('command_type')),
            ]);
        }

        if ($request->filled('motor_position')) {
            $request->merge([
                'motor_position' => strtoupper((string) $request->input('motor_position')),
            ]);
        }

        if ($request->filled('standby_mode')) {
            $request->merge([
                'standby_mode' => strtoupper((string) $request->input('standby_mode')),
            ]);
        }

        $data = $request->validate([
            'device_code' => ['required', 'string', 'max:50'],
            'command_type' => ['required', 'string', Rule::in(FryerCommand::supportedTypes())],
            'motor_position' => ['nullable', 'string', Rule::in(['OFF', 'LOW', 'MEDIUM', 'HIGH'])],
            'standby_mode' => ['nullable', 'string', Rule::in(['OFF', 'LOW'])],
        ]);

        if ($data['command_type'] === FryerCommand::TYPE_SET_MOTOR && empty($data['motor_position'])) {
            return response()->json([
                'message' => 'motor_position wajib diisi untuk command SET_MOTOR.',
            ], 422);
        }

        if ($data['command_type'] !== FryerCommand::TYPE_SET_MOTOR) {
            $data['motor_position'] = null;
        }

        if ($data['command_type'] === FryerCommand::TYPE_SET_STANDBY_MODE && empty($data['standby_mode'])) {
            return response()->json([
                'message' => 'standby_mode wajib diisi untuk command SET_STANDBY_MODE.',
            ], 422);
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
            return response()->json([
                'message' => $transitionError,
            ], 422);
        }

        Device::firstOrCreate(
            ['device_code' => $data['device_code']],
            ['device_name' => $data['device_code'], 'is_active' => true]
        );

        $command = FryerCommand::create([
            'device_code' => $data['device_code'],
            'command_type' => $data['command_type'],
            'motor_position' => $data['motor_position'] ?? null,
            'standby_mode' => $data['standby_mode'] ?? null,
            'status' => FryerCommand::STATUS_PENDING,
        ]);

        return response()->json([
            'message' => 'Perintah berhasil disimpan ke backend.',
            'command' => $command->toDevicePayload(),
        ], 201);
    }

    public function pending(Request $request): JsonResponse
    {
        $data = $request->validate([
            'device_code' => ['required', 'string', 'max:50'],
        ]);

        $staleAt = Carbon::now()->subSeconds(30);

        $command = FryerCommand::query()
            ->where('device_code', $data['device_code'])
            ->where(function ($query) use ($staleAt): void {
                $query->where('status', FryerCommand::STATUS_PENDING)
                    ->orWhere(function ($retryQuery) use ($staleAt): void {
                        $retryQuery->where('status', FryerCommand::STATUS_DISPATCHED)
                            ->where('dispatched_at', '<=', $staleAt);
                    });
            })
            ->oldest('id')
            ->first();

        if (! $command) {
            return response()->json([
                'has_command' => 0,
                'device_code' => $data['device_code'],
            ]);
        }

        $command->update([
            'status' => FryerCommand::STATUS_DISPATCHED,
            'dispatched_at' => Carbon::now(),
        ]);

        return response()->json($command->fresh()->toDevicePayload());
    }

    public function acknowledge(Request $request, FryerCommand $command): JsonResponse
    {
        $data = $request->validate([
            'device_code' => ['required', 'string', 'max:50'],
            'status' => ['required', 'string', Rule::in([
                FryerCommand::STATUS_COMPLETED,
                FryerCommand::STATUS_FAILED,
            ])],
            'result_message' => ['nullable', 'string', 'max:1000'],
        ]);

        if ($command->device_code !== $data['device_code']) {
            return response()->json([
                'message' => 'device_code command tidak cocok.',
            ], 422);
        }

        $command->update([
            'status' => $data['status'],
            'result_message' => $data['result_message'] ?? null,
            'acknowledged_at' => Carbon::now(),
        ]);

        return response()->json([
            'message' => 'Command berhasil di-acknowledge.',
            'command' => $command->fresh()->toDevicePayload(),
        ]);
    }
}
