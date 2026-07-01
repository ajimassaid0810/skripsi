<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Device;
use App\Models\FryerCommand;
use App\Models\FryerLog;
use App\Services\FryerWorkflowGuardService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DeviceCommandApiController extends Controller
{
    public function initialize(string $deviceCode, FryerWorkflowGuardService $workflowGuard): JsonResponse
    {
        return $this->dispatch($deviceCode, FryerCommand::TYPE_INITIALIZE, $workflowGuard);
    }

    public function start(string $deviceCode, FryerWorkflowGuardService $workflowGuard): JsonResponse
    {
        return $this->dispatch($deviceCode, FryerCommand::TYPE_START, $workflowGuard);
    }

    public function finishConfirm(string $deviceCode, FryerWorkflowGuardService $workflowGuard): JsonResponse
    {
        return $this->dispatch($deviceCode, FryerCommand::TYPE_FINISH, $workflowGuard);
    }

    public function enterStandby(string $deviceCode, FryerWorkflowGuardService $workflowGuard): JsonResponse
    {
        return $this->dispatch($deviceCode, FryerCommand::TYPE_ENTER_STANDBY, $workflowGuard);
    }

    public function emergencyStop(string $deviceCode, FryerWorkflowGuardService $workflowGuard): JsonResponse
    {
        return $this->dispatch($deviceCode, FryerCommand::TYPE_EMERGENCY_STOP, $workflowGuard);
    }

    public function serviceMotorDegree(
        Request $request,
        string $deviceCode,
        FryerWorkflowGuardService $workflowGuard
    ): JsonResponse {
        $data = $request->validate([
            'degree' => ['required', 'integer', 'in:0,45,90,135'],
        ]);

        $motorPosition = match ((int) $data['degree']) {
            0 => 'OFF',
            45 => 'LOW',
            90 => 'MEDIUM',
            135 => 'HIGH',
        };

        return $this->dispatch(
            $deviceCode,
            FryerCommand::TYPE_SET_MOTOR,
            $workflowGuard,
            motorPosition: $motorPosition,
            meta: ['requested_degree' => (int) $data['degree']]
        );
    }

    private function dispatch(
        string $deviceCode,
        string $commandType,
        FryerWorkflowGuardService $workflowGuard,
        ?string $motorPosition = null,
        array $meta = []
    ): JsonResponse {
        $latestLog = FryerLog::query()
            ->where('device_code', $deviceCode)
            ->latest()
            ->first();

        $transitionError = $workflowGuard->validate($latestLog, $commandType);

        if ($transitionError !== null) {
            return response()->json([
                'message' => $transitionError,
            ], 422);
        }

        Device::firstOrCreate(
            ['device_code' => $deviceCode],
            ['device_name' => $deviceCode, 'is_active' => true]
        );

        $command = FryerCommand::create([
            'device_code' => $deviceCode,
            'command_type' => $commandType,
            'motor_position' => $motorPosition,
            'status' => FryerCommand::STATUS_PENDING,
        ]);

        return response()->json([
            'message' => 'Perintah berhasil disimpan ke backend.',
            'device_code' => $deviceCode,
            'command' => array_merge($command->toDevicePayload(), $meta),
        ], 201);
    }
}
