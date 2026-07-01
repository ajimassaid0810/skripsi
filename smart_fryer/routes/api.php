<?php

use App\Http\Controllers\Api\FryerCommandApiController;
use App\Http\Controllers\Api\FryerLogApiController;
use App\Http\Controllers\Api\FryerMonitoringApiController;
use App\Http\Controllers\Api\FryerPresetApiController;
use App\Http\Controllers\Api\FryerResultApiController;
use App\Http\Controllers\Api\FryingSessionApiController;
use App\Http\Controllers\Api\DeviceCommandApiController;
use App\Http\Controllers\Api\DeviceHealthApiController;
use App\Http\Controllers\Api\DeviceHistoryApiController;
use App\Http\Controllers\Api\DevicePresetApiController;
use Illuminate\Support\Facades\Route;

Route::get('health', DeviceHealthApiController::class);

Route::prefix('devices/{deviceCode}')->group(function (): void {
    Route::get('presets', [DevicePresetApiController::class, 'index']);
    Route::get('presets/active', [DevicePresetApiController::class, 'active']);

    Route::post('commands/initialize', [DeviceCommandApiController::class, 'initialize']);
    Route::post('commands/start', [DeviceCommandApiController::class, 'start']);
    Route::post('commands/finish-confirm', [DeviceCommandApiController::class, 'finishConfirm']);
    Route::post('commands/enter-standby', [DeviceCommandApiController::class, 'enterStandby']);
    Route::post('commands/emergency-stop', [DeviceCommandApiController::class, 'emergencyStop']);
    Route::post('commands/service/motor-degree', [DeviceCommandApiController::class, 'serviceMotorDegree']);

    Route::get('history', [DeviceHistoryApiController::class, 'index']);
    Route::get('history/{session}', [DeviceHistoryApiController::class, 'show']);
});

Route::prefix('fryer')->group(function (): void {
    Route::get('presets/active', [FryerPresetApiController::class, 'active']);
    Route::get('presets', [FryerPresetApiController::class, 'index']);
    Route::post('presets', [FryerPresetApiController::class, 'store']);
    Route::put('presets/{preset}', [FryerPresetApiController::class, 'update']);
    Route::delete('presets/{preset}', [FryerPresetApiController::class, 'destroy']);
    Route::post('presets/{preset}/set-active', [FryerPresetApiController::class, 'setActive']);

    Route::post('session/start', [FryingSessionApiController::class, 'start']);
    Route::post('session/end', [FryingSessionApiController::class, 'end']);
    Route::get('session/active', [FryingSessionApiController::class, 'active']);

    Route::post('log', [FryerLogApiController::class, 'store']);
    Route::post('logs', [FryerLogApiController::class, 'store']);
    Route::post('commands', [FryerCommandApiController::class, 'store']);
    Route::get('commands/pending', [FryerCommandApiController::class, 'pending']);
    Route::post('commands/{command}/ack', [FryerCommandApiController::class, 'acknowledge']);

    Route::get('monitoring/latest', [FryerMonitoringApiController::class, 'latest']);
    Route::post('monitoring/heartbeat', [FryerMonitoringApiController::class, 'heartbeat']);

    Route::get('results', [FryerResultApiController::class, 'index']);
    Route::post('results', [FryerResultApiController::class, 'store']);
});
