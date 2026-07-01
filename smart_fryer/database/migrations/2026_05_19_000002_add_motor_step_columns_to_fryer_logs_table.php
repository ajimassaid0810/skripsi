<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('fryer_logs', function (Blueprint $table): void {
            $table->integer('motor_step_current')->nullable()->after('motor_status');
            $table->integer('motor_step_low')->nullable()->after('motor_step_current');
            $table->integer('motor_step_medium')->nullable()->after('motor_step_low');
            $table->integer('motor_step_high')->nullable()->after('motor_step_medium');
        });

        DB::table('fryer_logs')->orderBy('id')->get()->each(function (object $log): void {
            $preset = null;
            if ($log->preset_id !== null) {
                $preset = DB::table('fryer_presets')
                    ->select('motor_low_step', 'motor_medium_step', 'motor_high_step', 'motor_open_step', 'motor_close_step')
                    ->where('id', $log->preset_id)
                    ->first();
            }

            $legacyHighStep = max((int) ($preset?->motor_open_step ?? 0), (int) ($preset?->motor_close_step ?? 0));
            $highStep = (int) ($preset?->motor_high_step ?? ($legacyHighStep > 0 ? $legacyHighStep : 768));
            $mediumStep = (int) ($preset?->motor_medium_step ?? max(1, (int) round($highStep / 2)));
            $lowStep = (int) ($preset?->motor_low_step ?? max(1, (int) round($highStep / 4)));
            $motorStatus = strtoupper((string) ($log->motor_status ?? 'OFF'));

            $currentStep = match ($motorStatus) {
                'LOW' => $lowStep,
                'MEDIUM' => $mediumStep,
                'HIGH' => $highStep,
                default => 0,
            };

            DB::table('fryer_logs')
                ->where('id', $log->id)
                ->update([
                    'motor_step_current' => $currentStep,
                    'motor_step_low' => $lowStep,
                    'motor_step_medium' => $mediumStep,
                    'motor_step_high' => $highStep,
                ]);
        });
    }

    public function down(): void
    {
        Schema::table('fryer_logs', function (Blueprint $table): void {
            $table->dropColumn([
                'motor_step_current',
                'motor_step_low',
                'motor_step_medium',
                'motor_step_high',
            ]);
        });
    }
};
