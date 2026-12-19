<?php

namespace App\Http\Controllers;

use App\Models\Dokter;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\PaketSunat;
use App\Models\Payment;
use App\Models\Pendaftaran;
use Carbon\Carbon;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\View\View;

class PendaftaranController extends Controller
{
    private const KHUSUS_PRICES = [
        'Bayi' => 1200000,
        'Perbaikan' => 1500000,
        'Fimosis' => 1700000,
        'Gemuk' => 1700000,
        'Dewasa' => 2000000,
    ];

    public function create(): View
    {
        return view('mobile.pendaftaran', [
            'categories' => self::KHUSUS_PRICES,
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'nama_anak' => ['required', 'string', 'max:150'],
            'tanggal_lahir' => ['required', 'date', 'before_or_equal:today'],
            'nik_anak' => ['nullable', 'string', 'max:20'],
            'nama_orang_tua' => ['required', 'string', 'max:150'],
            'no_whatsapp' => ['required', 'string', 'max:25'],
            'alamat' => ['required', 'string', 'max:2000'],
            'patokan_lokasi' => ['required', 'string', 'max:255'],
            'tanggal_tindakan' => ['required', 'date', 'after_or_equal:today'],
            'sesi_waktu' => ['required', 'in:Sesi Pagi (08:00 - 12:00 WIB),Sesi Sore (15:00 - 18:00 WIB)'],
            'kategori_khusus' => ['required', 'array', 'min:1'],
            'kategori_khusus.*' => ['required', 'string', 'distinct', 'in:' . implode(',', array_keys(self::KHUSUS_PRICES))],
        ]);

        $doctor = Dokter::where('is_active', true)->orderBy('id')->firstOrFail();
        $package = PaketSunat::where('is_active', true)
            ->where('nama_paket', 'Paket Khusus')
            ->firstOrFail();
        $price = max(array_map(
            fn (string $category): int => self::KHUSUS_PRICES[$category],
            $validated['kategori_khusus']
        ));
        $registrationToken = Str::random(48);
        $referenceId = (string) Str::uuid();
        $registrationNumber = Pendaftaran::generateNoPendaftaran();

        $registration = DB::transaction(function () use (
            $validated,
            $doctor,
            $package,
            $price,
            $registrationToken,
            $registrationNumber,
            $referenceId,
        ): Pendaftaran {
            $registration = Pendaftaran::create([
                'no_pendaftaran' => $registrationNumber,
                'no_antrean' => Pendaftaran::generateNoAntrean($validated['tanggal_tindakan']),
                'paket_sunat_id' => $package->id,
                'dokter_id' => $doctor->id,
                'nama_anak' => $validated['nama_anak'],
                'nik_anak' => $validated['nik_anak'] ?? null,
                'tanggal_lahir' => $validated['tanggal_lahir'],
                'usia_tahun' => Carbon::parse($validated['tanggal_lahir'])->age,
                'usia_bulan' => Carbon::parse($validated['tanggal_lahir'])->diffInMonths(now()) % 12,
                'nama_orang_tua' => $validated['nama_orang_tua'],
                'no_whatsapp' => $validated['no_whatsapp'],
                'email' => null,
                'alamat' => $validated['alamat'],
                'catatan_medis' => null,
                'tanggal_tindakan' => $validated['tanggal_tindakan'],
                'sesi_waktu' => $validated['sesi_waktu'],
                'status' => 'pending',
                'status_pembayaran' => 'belum_bayar',
                'total_biaya' => $price,
                'token' => $registrationToken,
                'lokasi_tindakan' => 'Di Rumah (Home Visit / Home Care)',
                'patokan_lokasi' => $validated['patokan_lokasi'],
                'kategori_khusus' => implode(', ', $validated['kategori_khusus']),
            ]);

            $order = Order::create([
                'pendaftaran_id' => $registration->id,
                'order_number' => 'ELN-' . strtoupper(Str::random(12)),
                'customer_name' => $validated['nama_orang_tua'],
                'customer_phone' => $validated['no_whatsapp'],
                'total_amount' => $price,
                'order_status' => 'pending',
            ]);

            OrderItem::create([
                'order_id' => $order->id,
                'product_name' => 'Paket Khusus (' . implode(', ', $validated['kategori_khusus']) . ') - Home Care',
                'quantity' => 1,
                'price' => $price,
                'subtotal' => $price,
            ]);

            Payment::create([
                'order_id' => $order->id,
                'reference_id' => $referenceId,
                'provider' => 'manual',
                'payment_method' => 'cod',
                'channel_code' => 'COD',
                'amount' => $price,
                'payment_status' => 'unpaid',
            ]);

            return $registration;
        });

        session(['latest_registration_token' => $registrationToken]);

        return redirect()->route('mobile.tiket.show', $registrationToken);
    }
}
