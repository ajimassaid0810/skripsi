<?php

use App\Models\Device;
use App\Models\FryerCommand;
use App\Models\FryerLog;
use App\Models\FryerPreset;
use App\Models\FryerResult;
use App\Models\FryingSession;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;

uses(RefreshDatabase::class);

it('returns api health status', function () {
    $this->getJson('/api/health')
        ->assertOk()
        ->assertJsonPath('status', 'ok');
});

it('returns active preset from device route', function () {
    FryerPreset::create([
        'device_code' => 'FRYER-001',
        'preset_name' => 'Ayam Crispy',
        'min_temp' => 165,
        'max_temp' => 180,
        'danger_temp' => 200,
        'duration_seconds' => 600,
        'motor_open_step' => 768,
        'motor_close_step' => 0,
        'motor_low_step' => 256,
        'motor_medium_step' => 512,
        'motor_high_step' => 768,
        'is_active' => true,
    ]);

    $this->getJson('/api/devices/FRYER-001/presets/active')
        ->assertOk()
        ->assertJsonPath('preset_name', 'Ayam Crispy')
        ->assertJsonPath('target_temperature', 172.5);
});

it('accepts initialize command in idle state', function () {
    FryerLog::create([
        'device_code' => 'FRYER-001',
        'status' => 'IDLE',
        'readiness_status' => 'IDLE',
        'motor_status' => 'OFF',
        'process_active' => false,
        'process_finished' => false,
        'waiting_confirmation' => false,
    ]);

    $this->postJson('/api/devices/FRYER-001/commands/initialize')
        ->assertCreated()
        ->assertJsonPath('command.command_type', FryerCommand::TYPE_INITIALIZE);
});

it('accepts start command and lets firmware decide readiness', function () {
    FryerLog::create([
        'device_code' => 'FRYER-001',
        'status' => 'BELUM READY',
        'readiness_status' => 'BELUM READY',
        'motor_status' => 'LOW',
        'process_active' => false,
        'process_finished' => false,
        'waiting_confirmation' => false,
    ]);

    $this->postJson('/api/devices/FRYER-001/commands/start')
        ->assertCreated()
        ->assertJsonPath('command.command_type', FryerCommand::TYPE_START);
});

it('rejects unsupported motor degree', function () {
    $this->postJson('/api/devices/FRYER-001/commands/service/motor-degree', [
        'degree' => 30,
    ])->assertStatus(422);
});

it('accepts service motor degree with mapped motor position', function () {
    FryerLog::create([
        'device_code' => 'FRYER-001',
        'status' => 'STOP MANUAL',
        'readiness_status' => 'STOP MANUAL',
        'motor_status' => 'OFF',
        'process_active' => false,
        'process_finished' => false,
        'waiting_confirmation' => false,
    ]);

    $this->postJson('/api/devices/FRYER-001/commands/service/motor-degree', [
        'degree' => 90,
    ])->assertCreated()
        ->assertJsonPath('command.command_type', FryerCommand::TYPE_SET_MOTOR)
        ->assertJsonPath('command.motor_position', 'MEDIUM')
        ->assertJsonPath('command.requested_degree', 90);
});

it('returns normalized history list and detail', function () {
    Device::create([
        'device_code' => 'FRYER-001',
        'device_name' => 'Unit 1',
        'is_active' => true,
    ]);

    $session = FryingSession::create([
        'device_code' => 'FRYER-001',
        'preset_name' => 'Ayam Goreng',
        'duration_seconds' => 420,
        'status' => FryingSession::STATUS_COMPLETED,
        'started_at' => Carbon::parse('2026-05-23 10:00:00'),
        'ended_at' => Carbon::parse('2026-05-23 10:07:00'),
    ]);

    $command = FryerCommand::create([
        'device_code' => 'FRYER-001',
        'command_type' => FryerCommand::TYPE_START,
        'status' => FryerCommand::STATUS_COMPLETED,
    ]);
    $command->forceFill([
        'created_at' => Carbon::parse('2026-05-23 10:00:05'),
        'updated_at' => Carbon::parse('2026-05-23 10:00:05'),
    ])->save();

    $readyLog = FryerLog::create([
        'device_code' => 'FRYER-001',
        'temperature' => 171.5,
        'status' => 'READY',
        'readiness_status' => 'READY',
        'motor_status' => 'OFF',
        'process_active' => false,
        'process_finished' => false,
        'waiting_confirmation' => false,
    ]);
    $readyLog->forceFill([
        'created_at' => Carbon::parse('2026-05-23 10:00:01'),
        'updated_at' => Carbon::parse('2026-05-23 10:00:01'),
    ])->save();

    $cookingLog = FryerLog::create([
        'device_code' => 'FRYER-001',
        'temperature' => 176.0,
        'status' => 'MENGGORENG',
        'readiness_status' => 'MENGGORENG',
        'motor_status' => 'HIGH',
        'process_active' => true,
        'process_finished' => false,
        'waiting_confirmation' => false,
    ]);
    $cookingLog->forceFill([
        'created_at' => Carbon::parse('2026-05-23 10:01:00'),
        'updated_at' => Carbon::parse('2026-05-23 10:01:00'),
    ])->save();

    FryerResult::create([
        'device_code' => 'FRYER-001',
        'frying_session_id' => $session->id,
        'preset_name' => 'Ayam Goreng',
        'final_temperature' => 173.4,
        'duration_seconds' => 420,
        'result_status' => 'baik',
        'result_note' => 'Matang merata',
        'image_path' => 'fryer-results/demo.jpg',
        'finished_at' => Carbon::parse('2026-05-23 10:07:05'),
        'fried_at' => Carbon::parse('2026-05-23 10:07:05'),
    ]);

    $this->getJson('/api/devices/FRYER-001/history')
        ->assertOk()
        ->assertJsonPath('0.final_state', 'FINISHED')
        ->assertJsonPath('0.duration_seconds', 420);

    $this->getJson('/api/devices/FRYER-001/history/' . $session->id)
        ->assertOk()
        ->assertJsonPath('run.id', $session->id)
        ->assertJsonCount(4, 'events');
});

it('returns fryer results as history when sessions are empty', function () {
    Device::create([
        'device_code' => 'FRYER-001',
        'device_name' => 'Unit 1',
        'is_active' => true,
    ]);

    $readyLog = FryerLog::create([
        'device_code' => 'FRYER-001',
        'preset_name' => 'Ayam Goreng',
        'temperature' => 170.5,
        'status' => 'READY',
        'readiness_status' => 'READY',
        'motor_status' => 'OFF',
        'process_active' => false,
        'process_finished' => false,
        'waiting_confirmation' => false,
        'is_finished' => false,
        'duration_seconds' => 300,
    ]);
    $readyLog->forceFill([
        'created_at' => Carbon::parse('2026-05-23 10:00:00'),
        'updated_at' => Carbon::parse('2026-05-23 10:00:00'),
    ])->save();

    $finishedLog = FryerLog::create([
        'device_code' => 'FRYER-001',
        'preset_name' => 'Ayam Goreng',
        'temperature' => 174.2,
        'status' => 'SELESAI',
        'readiness_status' => 'SELESAI',
        'motor_status' => 'OFF',
        'process_active' => false,
        'process_finished' => true,
        'waiting_confirmation' => false,
        'is_finished' => true,
        'duration_seconds' => 300,
        'finished_at' => Carbon::parse('2026-05-23 10:05:00'),
    ]);
    $finishedLog->forceFill([
        'created_at' => Carbon::parse('2026-05-23 10:05:00'),
        'updated_at' => Carbon::parse('2026-05-23 10:05:00'),
    ])->save();

    FryerResult::create([
        'device_code' => 'FRYER-001',
        'fryer_log_id' => $finishedLog->id,
        'preset_name' => 'Ayam Goreng',
        'final_temperature' => 174.2,
        'duration_seconds' => 300,
        'result_status' => 'baik',
        'result_note' => 'Matang merata',
        'image_path' => 'fryer-results/demo.jpg',
        'finished_at' => Carbon::parse('2026-05-23 10:05:05'),
        'fried_at' => Carbon::parse('2026-05-23 10:05:05'),
    ]);

    $result = FryerResult::firstOrFail();
    $historyId = -1 * $result->id;

    $this->getJson('/api/devices/FRYER-001/history')
        ->assertOk()
        ->assertJsonCount(1)
        ->assertJsonPath('0.id', $historyId)
        ->assertJsonPath('0.final_state', 'FINISHED')
        ->assertJsonPath('0.result_status', 'baik')
        ->assertJsonPath('0.final_temperature', 174.2)
        ->assertJsonPath('0.image_url', url('/storage/fryer-results/demo.jpg'));

    $this->getJson('/api/devices/FRYER-001/history/' . $historyId)
        ->assertOk()
        ->assertJsonPath('run.id', $historyId)
        ->assertJsonPath('run.preset_name', 'Ayam Goreng')
        ->assertJsonPath('run.result_status', 'baik')
        ->assertJsonPath('run.image_url', url('/storage/fryer-results/demo.jpg'));
});

it('falls back to finished fryer logs when sessions and results are empty', function () {
    Device::create([
        'device_code' => 'FRYER-001',
        'device_name' => 'Unit 1',
        'is_active' => true,
    ]);

    $finishedLog = FryerLog::create([
        'device_code' => 'FRYER-001',
        'preset_name' => 'Ayam Goreng',
        'temperature' => 174.2,
        'status' => 'SELESAI',
        'readiness_status' => 'SELESAI',
        'motor_status' => 'OFF',
        'process_active' => false,
        'process_finished' => true,
        'waiting_confirmation' => false,
        'is_finished' => true,
        'duration_seconds' => 300,
        'finished_at' => Carbon::parse('2026-05-23 10:05:00'),
    ]);
    $finishedLog->forceFill([
        'created_at' => Carbon::parse('2026-05-23 10:05:00'),
        'updated_at' => Carbon::parse('2026-05-23 10:05:00'),
    ])->save();

    $historyId = -1 * $finishedLog->id;

    $this->getJson('/api/devices/FRYER-001/history')
        ->assertOk()
        ->assertJsonCount(1)
        ->assertJsonPath('0.id', $historyId)
        ->assertJsonPath('0.final_state', 'FINISHED')
        ->assertJsonPath('0.final_temperature', 174.2);

    $this->getJson('/api/devices/FRYER-001/history/' . $historyId)
        ->assertOk()
        ->assertJsonPath('run.id', $historyId)
        ->assertJsonPath('run.preset_name', 'Ayam Goreng');
});
