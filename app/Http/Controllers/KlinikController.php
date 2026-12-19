<?php

namespace App\Http\Controllers;

use App\Models\Dokter;
use App\Models\PaketSunat;
use App\Models\Pendaftaran;
use Carbon\Carbon;

class KlinikController extends Controller
{
    /**
     * Tampilan Antarmuka Mobile Beranda & Katalog (Minggu ke-1)
     */
    public function index()
    {
        $pakets = PaketSunat::where('is_active', true)->get();
        $dokters = Dokter::where('is_active', true)->get();

        $today = Carbon::today()->toDateString();
        $totalPasienToday = Pendaftaran::whereDate('tanggal_tindakan', $today)->count();
        $antreanSekarang = Pendaftaran::whereDate('tanggal_tindakan', $today)
            ->whereIn('status', ['pending', 'dikonfirmasi'])
            ->orderBy('id', 'asc')
            ->value('no_antrean') ?? 'A-01';
        $latestToken = session('latest_registration_token');
        $lastRegistration = $latestToken
            ? Pendaftaran::with('order.payment')->where('token', $latestToken)->first()
            : null;

        return view('mobile.app', compact('pakets', 'dokters', 'totalPasienToday', 'antreanSekarang', 'lastRegistration'));
    }

    /**
     * Halaman Detail Paket
     */
    public function paketDetail($id)
    {
        $paket = PaketSunat::findOrFail($id);
        $dokters = Dokter::where('is_active', true)->get();
        return view('mobile.paket-detail', compact('paket', 'dokters'));
    }

    /**
     * Halaman Jadwal Dokter
     */
    public function jadwalDokter()
    {
        $dokters = Dokter::where('is_active', true)->get();
        return view('mobile.jadwal-dokter', compact('dokters'));
    }
}
