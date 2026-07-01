<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('fryer_presets', function (Blueprint $table): void {
            $table->integer('motor_low_step')->default(256)->after('motor_close_step');
            $table->integer('motor_medium_step')->default(512)->after('motor_low_step');
            $table->integer('motor_high_step')->default(768)->after('motor_medium_step');
        });

        DB::table('fryer_presets')->orderBy('id')->get()->each(function (object $preset): void {
            $legacyHighStep = max((int) ($preset->motor_open_step ?? 0), (int) ($preset->motor_close_step ?? 0));
            $highStep = $legacyHighStep > 0 ? $legacyHighStep : 768;
            $mediumStep = max(1, (int) round($highStep / 2));
            $lowStep = max(1, (int) round($highStep / 4));

            DB::table('fryer_presets')
                ->where('id', $preset->id)
                ->update([
                    'motor_low_step' => $lowStep,
                    'motor_medium_step' => $mediumStep,
                    'motor_high_step' => $highStep,
                ]);
        });
    }

    public function down(): void
    {
        Schema::table('fryer_presets', function (Blueprint $table): void {
            $table->dropColumn([
                'motor_low_step',
                'motor_medium_step',
                'motor_high_step',
            ]);
        });
    }
};
