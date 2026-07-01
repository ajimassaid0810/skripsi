<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('fryer_results', function (Blueprint $table): void {
            // Kolom tambahan sesuai spec sistem Smart Fryer
            $table->unsignedBigInteger('fryer_log_id')->nullable()->after('id');
            $table->decimal('final_temperature', 6, 2)->nullable()->after('preset_name');
            $table->integer('duration_seconds')->nullable()->after('final_temperature');
            $table->string('result_note')->nullable()->after('operator_note');
            $table->string('image_path')->nullable()->after('result_note');
            $table->timestamp('finished_at')->nullable()->after('image_path');
        });
    }

    public function down(): void
    {
        Schema::table('fryer_results', function (Blueprint $table): void {
            $table->dropColumn([
                'fryer_log_id',
                'final_temperature',
                'duration_seconds',
                'result_note',
                'image_path',
                'finished_at',
            ]);
        });
    }
};
