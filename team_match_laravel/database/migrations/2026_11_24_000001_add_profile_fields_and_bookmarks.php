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
        // 1. Tambahkan field profil mahasiswa pada tabel 'profil' jika belum ada
        Schema::table('profil', function (Blueprint $table) {
            if (!Schema::hasColumn('profil', 'ketersediaan')) {
                $table->string('ketersediaan', 20)->default('tersedia')->nullable();
            }
            if (!Schema::hasColumn('profil', 'ipk')) {
                $table->decimal('ipk', 3, 2)->default(3.50)->nullable();
            }
            if (!Schema::hasColumn('profil', 'minat')) {
                $table->text('minat')->nullable();
            }
            if (!Schema::hasColumn('profil', 'tautan')) {
                $table->text('tautan')->nullable();
            }
        });

        // 2. Buat tabel simpan proyek / bookmarks mahasiswa jika belum ada
        if (!Schema::hasTable('student_bookmarks')) {
            Schema::create('student_bookmarks', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('user_id');
                $table->unsignedBigInteger('proyek_id');
                $table->timestamps();

                $table->foreign('user_id')->references('id')->on('users')->onDelete('cascade');
                $table->foreign('proyek_id')->references('id')->on('proyek')->onDelete('cascade');
                $table->unique(['user_id', 'proyek_id']);
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('student_bookmarks');

        Schema::table('profil', function (Blueprint $table) {
            if (Schema::hasColumn('profil', 'tautan')) {
                $table->dropColumn('tautan');
            }
            if (Schema::hasColumn('profil', 'minat')) {
                $table->dropColumn('minat');
            }
            if (Schema::hasColumn('profil', 'ipk')) {
                $table->dropColumn('ipk');
            }
            if (Schema::hasColumn('profil', 'ketersediaan')) {
                $table->dropColumn('ketersediaan');
            }
        });
    }
};
