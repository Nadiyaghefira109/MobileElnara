<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Dokter;
use App\Models\PaketSunat;
use App\Models\Pendaftaran;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;

class KlinikApiController extends Controller
{
    /**
     * GET /api/paket-sunat
     * Mengambil seluruh katalog paket sirkumsisi aktif dan tarif
     */
    public function getPaketSunat(): JsonResponse
    {
        $pakets = PaketSunat::where('is_active', true)->get();

        return response()->json([
            'status' => 'success',
            'message' => 'Katalog paket sunat berhasil diambil',
            'data' => $pakets->map(function ($p) {
                return [
                    'id' => $p->id,
                    'nama_paket' => $p->nama_paket,
                    'metode' => $p->metode,
                    'harga' => $p->harga,
                    'harga_format' => 'Rp ' . number_format($p->harga, 0, ',', '.'),
                    'badge' => $p->badge,
                    'deskripsi' => $p->deskripsi,
                    'benefits' => $p->benefit_list,
                ];
            }),
        ]);
    }

    /**
     * GET /api/dokters
     * Mengambil daftar dokter aktif beserta spesialisasi dan jadwal
     */
    public function getDokters(): JsonResponse
    {
        $dokters = Dokter::where('is_active', true)->get();

        return response()->json([
            'status' => 'success',
            'message' => 'Daftar dokter berhasil diambil',
            'data' => $dokters->map(function ($d) {
                return [
                    'id' => $d->id,
                    'nama_dokter' => $d->nama_dokter,
                    'spesialisasi' => $d->spesialisasi,
                    'no_str' => $d->no_str,
                    'hari_praktik' => $d->hari_praktik,
                    'jam_mulai' => substr($d->jam_mulai, 0, 5),
                    'jam_selesai' => substr($d->jam_selesai, 0, 5),
                    'jadwal_lengkap' => $d->hari_praktik . ' (' . substr($d->jam_mulai, 0, 5) . ' - ' . substr($d->jam_selesai, 0, 5) . ' WIB)',
                ];
            }),
        ]);
    }

    /**
     * GET /api/antrean/hari-ini
     * Menampilkan antrean berjalan dan sisa kuota sesi hari ini
     */
    public function getAntreanHariIni(): JsonResponse
    {
        $today = Carbon::today()->toDateString();
        $totalRegisteredToday = Pendaftaran::whereDate('tanggal_tindakan', $today)->count();
        $completedToday = Pendaftaran::whereDate('tanggal_tindakan', $today)->where('status', 'selesai')->count();
        $currentQueue = Pendaftaran::whereDate('tanggal_tindakan', $today)
            ->whereIn('status', ['pending', 'dikonfirmasi'])
            ->orderBy('id', 'asc')
            ->value('no_antrean') ?? 'A-01';

        return response()->json([
            'status' => 'success',
            'data' => [
                'tanggal' => Carbon::today()->translatedFormat('l, d F Y'),
                'antrean_sekarang' => $currentQueue,
                'total_terdaftar_hari_ini' => $totalRegisteredToday,
                'selesai' => $completedToday,
                'sisa_kuota_pagi' => max(0, 15 - Pendaftaran::whereDate('tanggal_tindakan', $today)->where('sesi_waktu', 'LIKE', '%Pagi%')->count()),
                'sisa_kuota_sore' => max(0, 15 - Pendaftaran::whereDate('tanggal_tindakan', $today)->where('sesi_waktu', 'LIKE', '%Sore%')->count()),
            ],
        ]);
    }

    /**
     * GET /api/klinik-info
     */
    public function getKlinikInfo(): JsonResponse
    {
        return response()->json([
            'status' => 'success',
            'data' => [
                'nama_klinik' => 'Rumah Sunat Elnara (Klinik El Medika)',
                'lokasi' => 'Bandar Lampung, Lampung',
                'alamat_lengkap' => 'Jl. ZA. Pagar Alam No. 45, Gedong Meneng, Rajabasa, Bandar Lampung',
                'kontak_whatsapp' => '0812-7890-1234',
                'jam_operasional' => 'Setiap Hari (08:00 - 20:00 WIB)',
                'sesi_layanan' => [
                    'Sesi Pagi' => '08:00 - 12:00 WIB',
                    'Sesi Sore' => '15:00 - 18:00 WIB',
                ],
                'fasilitas' => [
                    'Ruang Tindakan Ber-AC Ramah Anak & Games VR',
                    'Metode Sirkumsisi Modern Tanpa Jahit & Tanpa Suntik Nyeri',
                    'Dokter Berlisensi STR/SIP & Tenaga Medis Tersertifikasi',
                    'Parkir Luas & Free Wi-Fi Ruang Tunggu',
                    'Pembayaran Cashless Lengkap (VA Bank, QRIS Dinamis, E-Wallet, Kasir)',
                ],
            ],
        ]);
    }
}
