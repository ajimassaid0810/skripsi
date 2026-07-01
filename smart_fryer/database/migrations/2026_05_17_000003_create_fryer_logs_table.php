<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('fryer_logs', function (Blueprint $table): void {
            $table->id();
            $table->string('device_code')->index();
            $table->unsignedBigInteger('preset_id')->nullable()->index();
            $table->string('preset_name')->nullable();
            $table->decimal('temperature', 6, 2)->nullable();
            $table->string('status')->nullable()->index();
            $table->string('sensor_status')->nullable();
            $table->string('motor_status')->nullable();
            $table->string('buzzer_status')->nullable();
            $table->string('online_status')->nullable();
            $table->boolean('process_active')->default(false);
            $table->integer('remaining_time')->default(0);
            $table->decimal('min_temp', 6, 2)->nullable();
            $table->decimal('max_temp', 6, 2)->nullable();
            $table->integer('duration_seconds')->nullable();
            $table->string('readiness_status')->nullable();
            $table->boolean('can_start_process')->default(false);
            $table->boolean('is_finished')->default(false)->index();
            $table->timestamp('finished_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('fryer_logs');
    }
};
