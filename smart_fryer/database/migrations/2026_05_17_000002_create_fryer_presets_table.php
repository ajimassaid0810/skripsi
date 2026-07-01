<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('fryer_presets', function (Blueprint $table): void {
            $table->id();
            $table->unsignedBigInteger('device_id')->nullable()->index();
            $table->string('device_code')->nullable()->index();
            $table->string('preset_name');
            $table->decimal('min_temp', 6, 2);
            $table->decimal('max_temp', 6, 2);
            $table->decimal('danger_temp', 6, 2);
            $table->integer('duration_seconds');
            $table->integer('motor_open_step')->default(512);
            $table->integer('motor_close_step')->default(512);
            $table->boolean('is_active')->default(false)->index();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('fryer_presets');
    }
};
