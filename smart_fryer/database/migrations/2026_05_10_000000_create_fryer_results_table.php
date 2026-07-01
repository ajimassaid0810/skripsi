<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('fryer_results', function (Blueprint $table): void {
            $table->id();
            $table->string('device_code')->index();
            $table->unsignedBigInteger('log_id')->nullable()->index();
            $table->unsignedBigInteger('preset_id')->nullable()->index();
            $table->string('preset_name')->nullable();
            $table->string('result_photo')->nullable();
            $table->string('result_status')->nullable()->index();
            $table->string('color_result')->nullable();
            $table->string('texture_result')->nullable();
            $table->text('taste_note')->nullable();
            $table->text('operator_note')->nullable();
            $table->dateTime('fried_at')->nullable()->index();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('fryer_results');
    }
};
