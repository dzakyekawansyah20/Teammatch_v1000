<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        if (Schema::hasTable('proyek') && !Schema::hasColumn('proyek', 'preset_rekomendasi')) {
            Schema::table('proyek', function (Blueprint $table) {
                $table->string('preset_rekomendasi', 50)->default('Standar Berimbang')->nullable();
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        if (Schema::hasTable('proyek') && Schema::hasColumn('proyek', 'preset_rekomendasi')) {
            Schema::table('proyek', function (Blueprint $table) {
                $table->dropColumn('preset_rekomendasi');
            });
        }
    }
};
