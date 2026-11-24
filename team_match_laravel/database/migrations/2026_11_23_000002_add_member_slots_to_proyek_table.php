<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('proyek', function (Blueprint $table) {
            if (!Schema::hasColumn('proyek', 'member_slots')) {
                $table->integer('member_slots')->nullable();
            }
        });
    }

    public function down(): void
    {
        Schema::table('proyek', function (Blueprint $table) {
            if (Schema::hasColumn('proyek', 'member_slots')) {
                $table->dropColumn('member_slots');
            }
        });
    }
};
