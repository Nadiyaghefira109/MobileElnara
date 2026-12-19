<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('pendaftarans', function (Blueprint $table) {
            $table->string('lokasi_tindakan', 80)->default('Di Klinik');
            $table->string('patokan_lokasi')->nullable();
            $table->string('kategori_khusus')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('pendaftarans', function (Blueprint $table) {
            $table->dropColumn(['lokasi_tindakan', 'patokan_lokasi', 'kategori_khusus']);
        });
    }
};
