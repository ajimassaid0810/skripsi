<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('fryer_temperature_logs', function (Blueprint $table): void {
            $table->id();
            $table->unsignedBigInteger('frying_session_id')->index();
            $table->string('device_code', 50)->index();
            $table->decimal('temperature', 6, 2)->nullable();
            $table->string('sensor_status', 50)->nullable();
            $table->string('motor_status', 50)->nullable();
            $table->string('buzzer_status', 50)->nullable();
            $table->string('system_status', 50)->nullable();
            $table->boolean('process_active')->default(false);
            $table->integer('remaining_time')->default(0);
            $table->timestamps();

            $table->foreign('frying_session_id')
                  ->references('id')
                  ->on('frying_sessions')
                  ->onDelete('cascade');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('fryer_temperature_logs');
    }
};
