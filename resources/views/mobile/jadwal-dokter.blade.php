@extends('layouts.mobile')

@section('title', 'Jadwal Dokter - Rumah Sunat Elnara')

@section('content')
<!-- Header -->
<div class="bg-emerald-700 text-white px-5 pt-4 pb-6 rounded-b-2xl shadow-md flex items-center justify-between">
    <a href="{{ route('mobile.home') }}" class="w-9 h-9 rounded-xl bg-white/10 flex items-center justify-center text-white hover:bg-white/20 transition">
        <i class="fa-solid fa-arrow-left text-sm"></i>
    </a>
    <h1 class="text-sm font-bold tracking-tight">Jadwal Praktik Dokter</h1>
    <div class="w-9"></div>
</div>

<div class="p-5 space-y-4">
    <div class="bg-emerald-50 border border-emerald-100 rounded-2xl p-4">
        <h2 class="text-xs font-bold text-emerald-900 mb-1 flex items-center gap-1.5">
            <i class="fa-solid fa-circle-info text-emerald-600"></i> Informasi Sesi Pelayanan Sirkumsisi
        </h2>
        <p class="text-[11px] text-emerald-800 leading-relaxed">
            Klinik El Medika membagi pelayanan menjadi 2 sesi (Pagi & Sore) untuk menjaga kenyamanan psikologis anak dan membatasi antrean agar waktu tunggu tidak lama.
        </p>
    </div>

    <div class="space-y-3">
        @foreach($dokters as $doc)
        <div class="bg-white rounded-2xl p-4 shadow-sm border border-slate-100 space-y-3">
            <div class="flex items-start gap-3">
                <div class="w-12 h-12 rounded-2xl bg-gradient-to-tr from-emerald-100 to-teal-50 text-emerald-700 flex items-center justify-center text-xl shrink-0 border border-emerald-200">
                    <i class="fa-solid fa-user-doctor"></i>
                </div>
                <div>
                    <h3 class="text-xs font-extrabold text-slate-800 leading-tight">{{ $doc->nama_dokter }}</h3>
                    <p class="text-[11px] text-emerald-600 font-semibold mt-0.5">{{ $doc->spesialisasi }}</p>
                    <p class="text-[10px] text-slate-400 mt-1 font-mono">No. STR: {{ $doc->no_str ?? '18.01.2.1.2023.8821' }}</p>
                </div>
            </div>

            <div class="grid grid-cols-2 gap-2 pt-2 border-t border-slate-100 text-[11px]">
                <div class="bg-slate-50 p-2 rounded-xl">
                    <span class="text-[10px] text-slate-400 block font-medium">Hari Praktik</span>
                    <span class="font-bold text-slate-700">{{ $doc->hari_praktik }}</span>
                </div>
                <div class="bg-slate-50 p-2 rounded-xl">
                    <span class="text-[10px] text-slate-400 block font-medium">Jam Pelayanan</span>
                    <span class="font-bold text-emerald-700">{{ substr($doc->jam_mulai, 0, 5) }} - {{ substr($doc->jam_selesai, 0, 5) }} WIB</span>
                </div>
            </div>

            <div class="pt-1 flex items-center justify-between text-xs">
                <span class="inline-flex items-center gap-1.5 text-[11px] text-emerald-700 font-medium">
                    <span class="w-2 h-2 rounded-full bg-emerald-500"></span> Siap Melayani Sirkumsisi
                </span>
                <a href="https://wa.me/6281278901234?text=Halo%20Rumah%20Sunat%20Elnara,%20saya%20ingin%20konsultasi%20jadwal%20{{ urlencode($doc->nama_dokter) }}" target="_blank" class="text-[11px] font-bold text-emerald-600 hover:text-emerald-700 flex items-center gap-1">
                    <i class="fa-brands fa-whatsapp text-sm"></i> Chat
                </a>
            </div>
        </div>
        @endforeach
    </div>
</div>
@endsection
