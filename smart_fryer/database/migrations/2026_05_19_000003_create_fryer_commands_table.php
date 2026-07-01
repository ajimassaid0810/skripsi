<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('fryer_commands', function (Blueprint $table): void {
            $table->id();
            $table->string('device_code', 50)->index();
            $table->string('command_type', 50);
            $table->string('motor_position', 20)->nullable();
            $table->string('status', 20)->default('pending')->index();
            $table->text('result_message')->nullable();
            $table->timestamp('dispatched_at')->nullable();
            $table->timestamp('acknowledged_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('fryer_commands');
    }
};
