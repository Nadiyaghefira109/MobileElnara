<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('paket_sunats', function (Blueprint $table) {
            $table->id();
            $table->string('nama_paket');
            $table->string('metode');
            $table->integer('harga');
            $table->text('deskripsi');
            $table->text('benefit'); // disimpan sebagai text / list
            $table->string('badge')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('paket_sunats');
    }
};
