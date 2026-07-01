<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

class SmartFryerDemoSeeder extends Seeder
{
    public function run(): void
    {
        $this->command->info('Mengosongkan data demo lama...');

        DB::table('fryer_results')->delete();
        DB::table('fryer_temperature_logs')->delete();
        DB::table('frying_sessions')->delete();
        DB::table('fryer_logs')->delete();
        DB::table('fryer_presets')->delete();
        DB::table('devices')->delete();

        DB::table('devices')->insert([
            'device_code' => 'FRYER-001',
            'device_name' => 'Smart Fryer Unit 1',
            'is_active' => true,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        DB::table('fryer_presets')->insert([
            [
                'device_code' => 'FRYER-001',
                'preset_name' => 'Ayam Goreng Biasa',
                'min_temp' => 160.0,
                'max_temp' => 175.0,
                'danger_temp' => 200.0,
                'duration_seconds' => 900,
                'motor_open_step' => 512,
                'motor_close_step' => 512,
                'motor_low_step' => 128,
                'motor_medium_step' => 256,
                'motor_high_step' => 512,
                'is_active' => true,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'device_code' => 'FRYER-001',
                'preset_name' => 'Ayam Katsu',
                'min_temp' => 170.0,
                'max_temp' => 185.0,
                'danger_temp' => 205.0,
                'duration_seconds' => 300,
                'motor_open_step' => 512,
                'motor_close_step' => 512,
                'motor_low_step' => 128,
                'motor_medium_step' => 256,
                'motor_high_step' => 512,
                'is_active' => false,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'device_code' => 'FRYER-001',
                'preset_name' => 'Ayam Crispy',
                'min_temp' => 165.0,
                'max_temp' => 180.0,
                'danger_temp' => 200.0,
                'duration_seconds' => 600,
                'motor_open_step' => 512,
                'motor_close_step' => 512,
                'motor_low_step' => 128,
                'motor_medium_step' => 256,
                'motor_high_step' => 512,
                'is_active' => false,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'device_code' => 'FRYER-001',
                'preset_name' => 'Kentang Goreng',
                'min_temp' => 170.0,
                'max_temp' => 190.0,
                'danger_temp' => 210.0,
                'duration_seconds' => 480,
                'motor_open_step' => 512,
                'motor_close_step' => 512,
                'motor_low_step' => 128,
                'motor_medium_step' => 256,
                'motor_high_step' => 512,
                'is_active' => false,
                'created_at' => now(),
                'updated_at' => now(),
            ],
        ]);

        $presets = DB::table('fryer_presets')
            ->where('device_code', 'FRYER-001')
            ->get()
            ->keyBy('preset_name');

        $this->createCompletedBatch(
            preset: $presets['Ayam Goreng Biasa'],
            startedAt: Carbon::now()->subHours(5),
            resultStatus: 'baik',
            resultNote: 'Matang merata, warna keemasan, tekstur stabil.',
            finalTemperature: 171.5,
        );

        $this->createCompletedBatch(
            preset: $presets['Ayam Katsu'],
            startedAt: Carbon::now()->subHours(3),
            resultStatus: 'baik',
            resultNote: 'Lapisan luar renyah dan suhu akhir sesuai target.',
            finalTemperature: 179.0,
        );

        $this->createCompletedBatch(
            preset: $presets['Ayam Crispy'],
            startedAt: Carbon::now()->subHours(2),
            resultStatus: 'kurang_baik',
            resultNote: 'Hasil cukup matang tetapi masih sedikit berminyak.',
            finalTemperature: 173.0,
        );

        $this->createCompletedBatch(
            preset: $presets['Kentang Goreng'],
            startedAt: Carbon::now()->subHour(),
            resultStatus: 'gosong',
            resultNote: 'Suhu terlalu tinggi di akhir proses.',
            finalTemperature: 191.0,
            tempBias: 4.5,
        );

        $this->createCompletedBatch(
            preset: $presets['Ayam Goreng Biasa'],
            startedAt: Carbon::now()->subMinutes(25),
            resultStatus: null,
            resultNote: null,
            finalTemperature: 169.5,
        );

        $this->createIdleLogs(
            preset: $presets['Ayam Goreng Biasa'],
            baseTime: Carbon::now()->subMinutes(2),
        );

        $this->command->info('Demo Smart Fryer selesai dibuat.');
        $this->command->info('Konsep data: preset aktif + fryer_logs periodik + hasil upload berbasis finished log.');
    }

    private function createCompletedBatch(
        object $preset,
        Carbon $startedAt,
        ?string $resultStatus,
        ?string $resultNote,
        float $finalTemperature,
        float $tempBias = 0.0,
    ): void {
        $this->insertLog($preset, $startedAt->copy()->subMinutes(3), [
            'temperature' => $preset->min_temp - 8,
            'status' => 'BELUM READY',
            'sensor_status' => 'NORMAL',
            'motor_status' => 'OFF',
            'motor_step_current' => 0,
            'motor_step_low' => $preset->motor_low_step,
            'motor_step_medium' => $preset->motor_medium_step,
            'motor_step_high' => $preset->motor_high_step,
            'buzzer_status' => 'OFF',
            'online_status' => 'ONLINE',
            'process_active' => false,
            'remaining_time' => 0,
            'min_temp' => $preset->min_temp,
            'max_temp' => $preset->max_temp,
            'duration_seconds' => $preset->duration_seconds,
            'readiness_status' => 'BELUM READY',
            'can_start_process' => false,
            'is_finished' => false,
            'finished_at' => null,
        ]);

        $this->insertLog($preset, $startedAt->copy()->subSeconds(30), [
            'temperature' => $preset->min_temp + 2,
            'status' => 'READY',
            'sensor_status' => 'NORMAL',
            'motor_status' => 'OFF',
            'motor_step_current' => 0,
            'motor_step_low' => $preset->motor_low_step,
            'motor_step_medium' => $preset->motor_medium_step,
            'motor_step_high' => $preset->motor_high_step,
            'buzzer_status' => 'OFF',
            'online_status' => 'ONLINE',
            'process_active' => false,
            'remaining_time' => 0,
            'min_temp' => $preset->min_temp,
            'max_temp' => $preset->max_temp,
            'duration_seconds' => $preset->duration_seconds,
            'readiness_status' => 'READY',
            'can_start_process' => true,
            'is_finished' => false,
            'finished_at' => null,
        ]);

        $duration = (int) $preset->duration_seconds;
        $interval = 30;
        $steps = max(2, (int) ceil($duration / $interval));
        $target = (($preset->min_temp + $preset->max_temp) / 2) + $tempBias;

        for ($step = 0; $step < $steps; $step++) {
            $remaining = max(0, $duration - ($step * $interval));
            $temperature = $target + sin($step / 2) * 1.4;

            $this->insertLog($preset, $startedAt->copy()->addSeconds($step * $interval), [
                'temperature' => round($temperature, 1),
                'status' => 'MENGGORENG',
                'sensor_status' => 'NORMAL',
                'motor_status' => 'HIGH',
                'motor_step_current' => $preset->motor_high_step,
                'motor_step_low' => $preset->motor_low_step,
                'motor_step_medium' => $preset->motor_medium_step,
                'motor_step_high' => $preset->motor_high_step,
                'buzzer_status' => 'OFF',
                'online_status' => 'ONLINE',
                'process_active' => true,
                'remaining_time' => $remaining,
                'min_temp' => $preset->min_temp,
                'max_temp' => $preset->max_temp,
                'duration_seconds' => $duration,
                'readiness_status' => 'MENGGORENG',
                'can_start_process' => false,
                'is_finished' => false,
                'finished_at' => null,
            ]);
        }

        $finishedAt = $startedAt->copy()->addSeconds($duration);
        $finishedLogId = $this->insertLog($preset, $finishedAt, [
            'temperature' => $finalTemperature,
            'status' => 'SELESAI',
            'sensor_status' => 'NORMAL',
            'motor_status' => 'OFF',
            'motor_step_current' => 0,
            'motor_step_low' => $preset->motor_low_step,
            'motor_step_medium' => $preset->motor_medium_step,
            'motor_step_high' => $preset->motor_high_step,
            'buzzer_status' => 'OFF',
            'online_status' => 'ONLINE',
            'process_active' => false,
            'remaining_time' => 0,
            'min_temp' => $preset->min_temp,
            'max_temp' => $preset->max_temp,
            'duration_seconds' => $duration,
            'readiness_status' => 'SELESAI',
            'can_start_process' => false,
            'is_finished' => true,
            'finished_at' => $finishedAt,
        ]);

        if ($resultStatus !== null) {
            DB::table('fryer_results')->insert([
                'device_code' => 'FRYER-001',
                'fryer_log_id' => $finishedLogId,
                'log_id' => $finishedLogId,
                'preset_id' => $preset->id,
                'preset_name' => $preset->preset_name,
                'final_temperature' => $finalTemperature,
                'duration_seconds' => $duration,
                'result_status' => $resultStatus,
                'result_note' => $resultNote,
                'operator_note' => $resultNote,
                'image_path' => null,
                'result_photo' => null,
                'finished_at' => $finishedAt,
                'fried_at' => $finishedAt,
                'created_at' => $finishedAt,
                'updated_at' => $finishedAt,
            ]);
        }
    }

    private function createIdleLogs(object $preset, Carbon $baseTime): void
    {
        $this->insertLog($preset, $baseTime->copy()->subMinute(), [
            'temperature' => $preset->min_temp - 4,
            'status' => 'BELUM READY',
            'sensor_status' => 'NORMAL',
            'motor_status' => 'OFF',
            'motor_step_current' => 0,
            'motor_step_low' => $preset->motor_low_step,
            'motor_step_medium' => $preset->motor_medium_step,
            'motor_step_high' => $preset->motor_high_step,
            'buzzer_status' => 'OFF',
            'online_status' => 'ONLINE',
            'process_active' => false,
            'remaining_time' => 0,
            'min_temp' => $preset->min_temp,
            'max_temp' => $preset->max_temp,
            'duration_seconds' => $preset->duration_seconds,
            'readiness_status' => 'BELUM READY',
            'can_start_process' => false,
            'is_finished' => false,
            'finished_at' => null,
        ]);

        $this->insertLog($preset, $baseTime, [
            'temperature' => $preset->min_temp + 4,
            'status' => 'READY',
            'sensor_status' => 'NORMAL',
            'motor_status' => 'OFF',
            'motor_step_current' => 0,
            'motor_step_low' => $preset->motor_low_step,
            'motor_step_medium' => $preset->motor_medium_step,
            'motor_step_high' => $preset->motor_high_step,
            'buzzer_status' => 'OFF',
            'online_status' => 'ONLINE',
            'process_active' => false,
            'remaining_time' => 0,
            'min_temp' => $preset->min_temp,
            'max_temp' => $preset->max_temp,
            'duration_seconds' => $preset->duration_seconds,
            'readiness_status' => 'READY',
            'can_start_process' => true,
            'is_finished' => false,
            'finished_at' => null,
        ]);
    }

    private function insertLog(object $preset, Carbon $timestamp, array $payload): int
    {
        return DB::table('fryer_logs')->insertGetId([
            'device_code' => 'FRYER-001',
            'preset_id' => $preset->id,
            'preset_name' => $preset->preset_name,
            'temperature' => $payload['temperature'],
            'status' => $payload['status'],
            'sensor_status' => $payload['sensor_status'],
            'motor_status' => $payload['motor_status'],
            'motor_step_current' => $payload['motor_step_current'],
            'motor_step_low' => $payload['motor_step_low'],
            'motor_step_medium' => $payload['motor_step_medium'],
            'motor_step_high' => $payload['motor_step_high'],
            'buzzer_status' => $payload['buzzer_status'],
            'online_status' => $payload['online_status'],
            'process_active' => $payload['process_active'],
            'remaining_time' => $payload['remaining_time'],
            'min_temp' => $payload['min_temp'],
            'max_temp' => $payload['max_temp'],
            'duration_seconds' => $payload['duration_seconds'],
            'readiness_status' => $payload['readiness_status'],
            'can_start_process' => $payload['can_start_process'],
            'is_finished' => $payload['is_finished'],
            'finished_at' => $payload['finished_at'],
            'created_at' => $timestamp,
            'updated_at' => $timestamp,
        ]);
    }
}
