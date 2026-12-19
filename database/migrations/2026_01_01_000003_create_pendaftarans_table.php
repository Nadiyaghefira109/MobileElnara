<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pendaftarans', function (Blueprint $table) {
            $table->id();
            $table->string('no_pendaftaran', 50)->unique();
            $table->string('no_antrean', 10);
            $table->foreignId('paket_sunat_id')->constrained('paket_sunats')->cascadeOnDelete();
            $table->foreignId('dokter_id')->constrained('dokters')->cascadeOnDelete();
            $table->string('nama_anak', 150);
            $table->string('nik_anak', 20)->nullable();
            $table->date('tanggal_lahir');
            $table->integer('usia_tahun');
            $table->integer('usia_bulan')->default(0);
            $table->string('nama_orang_tua', 150);
            $table->string('no_whatsapp', 25);
            $table->string('email', 100)->nullable();
            $table->text('alamat');
            $table->text('catatan_medis')->nullable();
            $table->date('tanggal_tindakan');
            $table->string('sesi_waktu', 50); // Sesi Pagi (08:00) / Sore (15:00)
            $table->string('status', 30)->default('pending'); // pending, dikonfirmasi, selesai, batal
            $table->string('status_pembayaran', 30)->default('belum_bayar'); // belum_bayar, lunas, dibatalkan
            $table->integer('total_biaya');
            $table->string('token', 64)->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pendaftarans');
    }
};
