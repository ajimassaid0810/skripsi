<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('fryer_results', function (Blueprint $table): void {
            if (! Schema::hasColumn('fryer_results', 'frying_session_id')) {
                $table->unsignedBigInteger('frying_session_id')
                      ->nullable()
                      ->after('id')
                      ->index();
            }
        });

        // Unique constraint: 1 session = 1 result (prevent duplicate)
        try {
            Schema::table('fryer_results', function (Blueprint $table): void {
                $table->unique('frying_session_id', 'fryer_results_session_unique');
            });
        } catch (\Exception $e) {
            // Index may already exist
        }
    }

    public function down(): void
    {
        Schema::table('fryer_results', function (Blueprint $table): void {
            try {
                $table->dropUnique('fryer_results_session_unique');
            } catch (\Exception $e) {}
            if (Schema::hasColumn('fryer_results', 'frying_session_id')) {
                $table->dropColumn('frying_session_id');
            }
        });
    }
};
