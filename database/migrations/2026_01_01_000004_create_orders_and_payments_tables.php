<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pendaftaran_id')->constrained('pendaftarans')->cascadeOnDelete();
            $table->string('order_number', 50)->unique();
            $table->string('customer_name', 150);
            $table->string('customer_phone', 25);
            $table->integer('total_amount');
            $table->string('order_status', 30)->default('pending');
            $table->timestamps();
        });

        Schema::create('order_items', function (Blueprint $table) {
            $table->id();
            $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
            $table->string('product_name', 150);
            $table->integer('quantity')->default(1);
            $table->integer('price');
            $table->integer('subtotal');
            $table->timestamps();
        });

        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
            $table->string('reference_id', 64)->unique();
            $table->string('provider', 30)->default('xendit');
            $table->string('payment_method', 30); // virtual_account, ewallet, qris, cod
            $table->string('channel_code', 30); // BCA, BRI, MANDIRI, DANA, QRIS, COD
            $table->string('provider_payment_id', 100)->nullable();
            $table->string('virtual_account', 50)->nullable();
            $table->text('qr_string')->nullable();
            $table->text('checkout_url')->nullable();
            $table->integer('amount');
            $table->string('payment_status', 30)->default('pending'); // pending, paid, failed, expired, unpaid
            $table->timestamp('expired_at')->nullable();
            $table->timestamp('paid_at')->nullable();
            $table->timestamps();
        });

        Schema::create('payment_logs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('payment_id')->nullable()->constrained('payments')->nullOnDelete();
            $table->string('event_type', 100);
            $table->string('event_id', 100)->nullable();
            $table->longText('payload');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payment_logs');
        Schema::dropIfExists('payments');
        Schema::dropIfExists('order_items');
        Schema::dropIfExists('orders');
    }
};
