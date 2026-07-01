<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('fryer_commands', function (Blueprint $table): void {
            $table->string('standby_mode', 20)->nullable()->after('motor_position');
        });

        Schema::table('fryer_logs', function (Blueprint $table): void {
            $table->integer('motor_step_open')->nullable()->after('motor_step_current');
            $table->integer('motor_step_close')->nullable()->after('motor_step_open');
            $table->boolean('process_finished')->default(false)->after('process_active');
            $table->boolean('waiting_confirmation')->default(false)->after('process_finished');
            $table->string('finish_standby_mode', 20)->nullable()->after('waiting_confirmation');
        });
    }

    public function down(): void
    {
        Schema::table('fryer_logs', function (Blueprint $table): void {
            $table->dropColumn([
                'motor_step_open',
                'motor_step_close',
                'process_finished',
                'waiting_confirmation',
                'finish_standby_mode',
            ]);
        });

        Schema::table('fryer_commands', function (Blueprint $table): void {
            $table->dropColumn('standby_mode');
        });
    }
};
