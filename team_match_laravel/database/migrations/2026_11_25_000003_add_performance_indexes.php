<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasTable('pengajuan')) {
            Schema::table('pengajuan', function (Blueprint $table) {
                $table->index(['proyek_id', 'user_id', 'status'], 'idx_pengajuan_proyek_user_status');
                $table->index(['proyek_id', 'jenis_pengajuan', 'status'], 'idx_pengajuan_proyek_jenis_status');
                $table->index(['user_id', 'jenis_pengajuan', 'status'], 'idx_pengajuan_user_jenis_status');
            });
        }

        if (Schema::hasTable('chat')) {
            Schema::table('chat', function (Blueprint $table) {
                $table->index(['pengirim_id', 'penerima_id', 'dibaca'], 'idx_chat_pair_dibaca');
                $table->index(['penerima_id', 'dibaca'], 'idx_chat_penerima_dibaca');
            });
        }

        if (Schema::hasTable('proyek')) {
            Schema::table('proyek', function (Blueprint $table) {
                $table->index(['pembuat_id'], 'idx_proyek_pembuat');
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasTable('pengajuan')) {
            Schema::table('pengajuan', function (Blueprint $table) {
                $table->dropIndex('idx_pengajuan_proyek_user_status');
                $table->dropIndex('idx_pengajuan_proyek_jenis_status');
                $table->dropIndex('idx_pengajuan_user_jenis_status');
            });
        }

        if (Schema::hasTable('chat')) {
            Schema::table('chat', function (Blueprint $table) {
                $table->dropIndex('idx_chat_pair_dibaca');
                $table->dropIndex('idx_chat_penerima_dibaca');
            });
        }

        if (Schema::hasTable('proyek')) {
            Schema::table('proyek', function (Blueprint $table) {
                $table->dropIndex('idx_proyek_pembuat');
            });
        }
    }
};
