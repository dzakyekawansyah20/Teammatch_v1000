<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('notifikasi', function (Blueprint $table) {
            if (!Schema::hasColumn('notifikasi', 'judul')) {
                $table->string('judul', 255)->nullable();
            }
            if (!Schema::hasColumn('notifikasi', 'kategori')) {
                $table->string('kategori', 50)->nullable();
            }
            if (!Schema::hasColumn('notifikasi', 'relasi_id')) {
                $table->string('relasi_id', 150)->nullable()->index();
            }
            if (!Schema::hasColumn('notifikasi', 'data')) {
                $table->json('data')->nullable();
            }
            if (!Schema::hasColumn('notifikasi', 'is_admin')) {
                $table->boolean('is_admin')->default(false)->index();
            }
        });
    }

    public function down(): void
    {
        Schema::table('notifikasi', function (Blueprint $table) {
            $table->dropColumn(['judul', 'kategori', 'relasi_id', 'data', 'is_admin']);
        });
    }
};
