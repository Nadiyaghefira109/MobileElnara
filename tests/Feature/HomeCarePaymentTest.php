<?php

namespace Tests\Feature;

use App\Models\Dokter;
use App\Models\Order;
use App\Models\PaketSunat;
use App\Models\Payment;
use App\Models\Pendaftaran;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class HomeCarePaymentTest extends TestCase
{
    use RefreshDatabase;

    public function test_home_care_registration_form_has_no_doctor_or_online_payment_choices(): void
    {
        $this->get(route('mobile.pendaftaran.paket-khusus'))
            ->assertOk()
            ->assertDontSee('name="dokter_id"', false)
            ->assertDontSee('name="payment_method"', false)
            ->assertDontSee('Virtual Account')
            ->assertDontSee('QRIS')
            ->assertSee('Bayar di Tempat');
    }

    public function test_home_care_registration_assigns_active_doctor_and_forces_cash_on_delivery(): void
    {
        [$doctor] = $this->createCatalog();
        $response = $this->post(route('mobile.pendaftaran.store'), $this->registrationData([
            'dokter_id' => 999,
            'payment_method' => 'qris',
            'bank_channel' => 'bni',
        ]));

        $registration = Pendaftaran::firstOrFail();
        $payment = Payment::firstOrFail();

        $response->assertRedirect(route('mobile.tiket.show', $registration->token));
        $this->assertSame($doctor->id, $registration->dokter_id);
        $this->assertSame('manual', $payment->provider);
        $this->assertSame('cod', $payment->payment_method);
        $this->assertSame('COD', $payment->channel_code);
        $this->assertSame('unpaid', $payment->payment_status);
    }

    public function test_midtrans_notification_marks_payment_as_paid_and_status_survives_reentry(): void
    {
        $serverKey = 'test-server-key';
        config(['services.midtrans.server_key' => $serverKey]);
        [$doctor, $package] = $this->createCatalog();
        $registration = $this->createRegistration($doctor, $package);
        $order = Order::create([
            'pendaftaran_id' => $registration->id,
            'order_number' => 'ELN-TEST-ORDER',
            'customer_name' => 'Wali Pasien',
            'customer_phone' => '08123456789',
            'total_amount' => 1200000,
            'order_status' => 'pending',
        ]);
        $payment = Payment::create([
            'order_id' => $order->id,
            'reference_id' => 'payment-ref-test',
            'provider' => 'midtrans',
            'payment_method' => 'qris',
            'channel_code' => 'QRIS',
            'provider_payment_id' => 'pr-paid-test',
            'amount' => 1200000,
            'payment_status' => 'pending',
        ]);

        $webhookPayload = [
            'order_id' => $payment->reference_id,
            'status_code' => '200',
            'gross_amount' => '1200000.00',
            'transaction_status' => 'settlement',
            'transaction_id' => 'tr-paid-test',
        ];
        $webhookPayload['signature_key'] = hash(
            'sha512',
            $webhookPayload['order_id'] . $webhookPayload['status_code'] . $webhookPayload['gross_amount'] . $serverKey
        );

        $invalidSignature = $webhookPayload;
        $invalidSignature['signature_key'] = 'invalid';
        $this->postJson('/api/midtrans/notification', $invalidSignature)->assertForbidden();

        $mismatchedAmount = $webhookPayload;
        $mismatchedAmount['gross_amount'] = '1000.00';
        $mismatchedAmount['signature_key'] = hash(
            'sha512',
            $mismatchedAmount['order_id'] . $mismatchedAmount['status_code'] . $mismatchedAmount['gross_amount'] . $serverKey
        );
        $this->postJson('/api/midtrans/notification', $mismatchedAmount)->assertStatus(202);
        $this->assertSame('pending', $payment->fresh()->payment_status);

        $this->postJson('/api/midtrans/notification', $webhookPayload)->assertOk();

        $this->assertSame('paid', $payment->fresh()->payment_status);
        $this->assertSame('lunas', $registration->fresh()->status_pembayaran);
        $this->assertSame('paid', $order->fresh()->order_status);

        $this->withSession(['latest_registration_token' => $registration->token])
            ->get(route('mobile.home'))
            ->assertOk()
            ->assertSee('Pembayaran berhasil');
    }

    /**
     * @return array{0: Dokter, 1: PaketSunat}
     */
    private function createCatalog(): array
    {
        $doctor = Dokter::create([
            'nama_dokter' => 'dr. Test',
            'spesialisasi' => 'Home Care',
            'hari_praktik' => 'Setiap Hari',
            'jam_mulai' => '08:00',
            'jam_selesai' => '18:00',
            'is_active' => true,
        ]);
        $package = PaketSunat::create([
            'nama_paket' => 'Paket Khusus',
            'metode' => 'Khusus',
            'harga' => 1200000,
            'deskripsi' => 'Paket Home Care',
            'benefit' => '',
            'is_active' => true,
        ]);

        return [$doctor, $package];
    }

    /**
     * @return array<string, mixed>
     */
    private function registrationData(array $overrides = []): array
    {
        return array_merge([
            'nama_anak' => 'Pasien Test',
            'tanggal_lahir' => '2018-06-15',
            'nama_orang_tua' => 'Wali Test',
            'no_whatsapp' => '08123456789',
            'alamat' => 'Jl. Contoh No. 1',
            'patokan_lokasi' => 'Dekat masjid',
            'tanggal_tindakan' => now()->addDay()->toDateString(),
            'sesi_waktu' => 'Sesi Pagi (08:00 - 12:00 WIB)',
            'kategori_khusus' => ['Bayi'],
        ], $overrides);
    }

    private function createRegistration(Dokter $doctor, PaketSunat $package): Pendaftaran
    {
        return Pendaftaran::create([
            'no_pendaftaran' => 'ELN-TEST-001',
            'no_antrean' => 'A-01',
            'paket_sunat_id' => $package->id,
            'dokter_id' => $doctor->id,
            'nama_anak' => 'Pasien Test',
            'tanggal_lahir' => '2018-06-15',
            'usia_tahun' => 8,
            'usia_bulan' => 0,
            'nama_orang_tua' => 'Wali Test',
            'no_whatsapp' => '08123456789',
            'alamat' => 'Jl. Contoh No. 1',
            'tanggal_tindakan' => now()->addDay()->toDateString(),
            'sesi_waktu' => 'Pagi',
            'total_biaya' => 1200000,
            'token' => 'test-registration-token',
            'lokasi_tindakan' => 'Di Rumah (Home Visit / Home Care)',
            'patokan_lokasi' => 'Dekat masjid',
            'kategori_khusus' => 'Bayi',
        ]);
    }
}
