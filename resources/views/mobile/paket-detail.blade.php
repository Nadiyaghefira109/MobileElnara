@extends('layouts.mobile')

@section('title', 'Detail ' . $paket->nama_paket . ' - Rumah Sunat Elnara')

@section('content')
<!-- Header Detail -->
<div class="bg-emerald-700 text-white px-5 pt-4 pb-6 rounded-b-2xl shadow-md flex items-center justify-between">
    <a href="{{ route('mobile.home') }}" class="w-9 h-9 rounded-xl bg-white/10 flex items-center justify-center text-white hover:bg-white/20 transition">
        <i class="fa-solid fa-arrow-left text-sm"></i>
    </a>
    <h1 class="text-sm font-bold tracking-tight">Detail Paket Sirkumsisi</h1>
    <div class="w-9"></div>
</div>

<div class="p-5 space-y-4">
    <!-- Card Utama Paket -->
    <div class="bg-white rounded-2xl p-5 shadow-sm border border-slate-100">
        <div class="flex items-start justify-between">
            <div>
                <span class="text-[10px] font-bold uppercase tracking-wider text-emerald-600 bg-emerald-50 px-2 py-0.5 rounded">
                    {{ $paket->metode }}
                </span>
                <h2 class="text-lg font-black text-slate-800 mt-2">{{ $paket->nama_paket }}</h2>
            </div>
            @if($paket->badge)
            <span class="text-[10px] font-bold bg-amber-100 text-amber-800 px-2.5 py-1 rounded-full">
                {{ $paket->badge }}
            </span>
            @endif
        </div>

        <div class="mt-4 pt-4 border-t border-slate-100">
            <span class="text-xs text-slate-400 font-medium">Tarif Lengkap Tindakan</span>
            <div class="text-2xl font-black text-emerald-700 mt-0.5">
                Rp {{ number_format($paket->harga, 0, ',', '.') }}
            </div>
            <p class="text-[11px] text-slate-400 mt-0.5">Sudah termasuk biaya obat dan fasilitas pendukung</p>
        </div>

        <div class="mt-4">
            <h3 class="text-xs font-bold text-slate-700 uppercase tracking-wider mb-1.5">Deskripsi Tindakan</h3>
            <p class="text-xs text-slate-600 leading-relaxed">
                {{ $paket->deskripsi }}
            </p>
        </div>
    </div>

    <!-- Fasilitas & Manfaat -->
    <div class="bg-white rounded-2xl p-5 shadow-sm border border-slate-100">
        <h3 class="text-xs font-bold text-slate-800 uppercase tracking-wider mb-3 flex items-center gap-1.5">
            <i class="fa-solid fa-gift text-emerald-600"></i> Fasilitas & Benefit Pasca-Sunat
        </h3>
        <div class="space-y-2.5">
            @foreach($paket->benefit_list as $benefit)
            <div class="flex items-start gap-3 bg-emerald-50/50 p-2.5 rounded-xl border border-emerald-100/60">
                <i class="fa-solid fa-circle-check text-emerald-600 text-sm mt-0.5 shrink-0"></i>
                <span class="text-xs font-medium text-slate-700 leading-snug">{{ $benefit }}</span>
            </div>
            @endforeach
        </div>
    </div>

    <!-- Dokter Yang Menangani -->
    <div class="bg-white rounded-2xl p-5 shadow-sm border border-slate-100">
        <h3 class="text-xs font-bold text-slate-800 uppercase tracking-wider mb-3 flex items-center gap-1.5">
            <i class="fa-solid fa-user-doctor text-emerald-600"></i> Dokter Pelaksana
        </h3>
        <p class="text-xs text-slate-500 mb-3">Tindakan ditangani langsung oleh dokter berizin resmi:</p>
        <div class="space-y-2">
            @foreach($dokters as $doc)
            <div class="flex items-center justify-between p-2.5 rounded-xl bg-slate-50 border border-slate-100">
                <div class="flex items-center gap-2.5">
                    <div class="w-8 h-8 rounded-lg bg-emerald-100 text-emerald-700 flex items-center justify-center text-xs font-bold">
                        <i class="fa-solid fa-stethoscope"></i>
                    </div>
                    <div>
                        <p class="text-xs font-bold text-slate-800 leading-tight">{{ $doc->nama_dokter }}</p>
                        <p class="text-[10px] text-emerald-600">{{ $doc->spesialisasi }}</p>
                    </div>
                </div>
                <span class="text-[10px] text-slate-500 font-medium">{{ $doc->hari_praktik }}</span>
            </div>
            @endforeach
        </div>
    </div>

    <!-- Tombol Aksi Pendaftaran -->
    <div class="pt-2">
        @if($paket->nama_paket === 'Paket Khusus')
        <a href="{{ route('mobile.pendaftaran.paket-khusus') }}" class="w-full bg-emerald-600 hover:bg-emerald-700 text-white font-bold py-3.5 px-4 rounded-2xl shadow-lg shadow-emerald-600/30 flex items-center justify-center gap-2 text-sm transition">
            <i class="fa-solid fa-house-medical"></i>
            <span>Daftar Paket Khusus Home Care</span>
        </a>
        @else
        <button onclick="alert('Formulir pendaftaran pasien anak dengan paket {{ $paket->nama_paket }} akan diintegrasikan pada pengerjaan Minggu ke-2.')" class="w-full bg-emerald-600 hover:bg-emerald-700 text-white font-bold py-3.5 px-4 rounded-2xl shadow-lg shadow-emerald-600/30 flex items-center justify-center gap-2 text-sm transition">
            <i class="fa-solid fa-file-pen"></i>
            <span>Daftar Dengan Paket Ini</span>
        </button>
        @endif
    </div>
</div>
@endsection
