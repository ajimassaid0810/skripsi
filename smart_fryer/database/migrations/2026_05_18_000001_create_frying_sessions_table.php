<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('frying_sessions', function (Blueprint $table): void {
            $table->id();
            $table->string('device_code', 50)->index();
            $table->unsignedBigInteger('preset_id')->nullable()->index();
            $table->string('preset_name')->nullable();
            $table->decimal('target_min_temp', 6, 2)->nullable();
            $table->decimal('target_max_temp', 6, 2)->nullable();
            $table->integer('duration_seconds')->nullable();
            $table->string('status', 30)->default('started')->index();
            // status: started, frying, completed, result_uploaded, cancelled, error
            $table->timestamp('started_at')->nullable();
            $table->timestamp('ended_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('frying_sessions');
    }
};
