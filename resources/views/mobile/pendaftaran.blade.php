@extends('layouts.mobile')

@section('title', 'Pendaftaran Paket Khusus Home Care - Rumah Sunat Elnara')

@section('content')
<div class="bg-blue-800 text-white px-5 pt-4 pb-6 rounded-b-2xl shadow-md flex items-center justify-between">
    <a href="{{ route('mobile.home') }}" class="w-9 h-9 rounded-xl bg-white/10 flex items-center justify-center">
        <i class="fa-solid fa-arrow-left text-sm"></i>
    </a>
    <h1 class="text-sm font-bold tracking-tight">Paket Khusus Home Care</h1>
    <div class="w-9"></div>
</div>

<form method="POST" action="{{ route('mobile.pendaftaran.store') }}" class="p-4 space-y-4">
    @csrf
    @if($errors->any())
    <div role="alert" class="bg-rose-50 border border-rose-200 text-rose-800 rounded-2xl p-3 text-xs">
        <p class="font-bold mb-1">Pendaftaran belum dapat diproses:</p>
        <ul class="list-disc pl-4 space-y-1">
            @foreach($errors->all() as $error)
            <li>{{ $error }}</li>
            @endforeach
        </ul>
    </div>
    @endif

    <div class="bg-blue-50 border border-blue-100 rounded-2xl p-3 text-xs text-blue-900">
        Isi data pasien, pilih kategori Paket Khusus dan jadwal tindakan. Pembayaran Home Care dilakukan di tempat saat tim medis tiba.
    </div>

    <section class="bg-white rounded-2xl p-4 shadow-sm border border-slate-100 space-y-3">
        <h2 class="text-sm font-extrabold text-slate-800"><i class="fa-solid fa-user text-blue-600 mr-1"></i> Data pasien</h2>
        <label class="block text-xs font-semibold text-slate-600">Nama anak
            <input name="nama_anak" value="{{ old('nama_anak') }}" required maxlength="150" class="mt-1 w-full rounded-xl border-slate-200 text-sm focus:border-blue-500 focus:ring-blue-500" autocomplete="name">
        </label>
        <label class="block text-xs font-semibold text-slate-600">Tanggal lahir
            <input type="date" name="tanggal_lahir" value="{{ old('tanggal_lahir') }}" max="{{ now()->toDateString() }}" required class="mt-1 w-full rounded-xl border-slate-200 text-sm focus:border-blue-500 focus:ring-blue-500">
        </label>
        <label class="block text-xs font-semibold text-slate-600">NIK anak (opsional)
            <input name="nik_anak" value="{{ old('nik_anak') }}" maxlength="20" inputmode="numeric" class="mt-1 w-full rounded-xl border-slate-200 text-sm focus:border-blue-500 focus:ring-blue-500">
        </label>
    </section>

    <section class="bg-white rounded-2xl p-4 shadow-sm border border-slate-100 space-y-3">
        <h2 class="text-sm font-extrabold text-slate-800"><i class="fa-solid fa-house-user text-blue-600 mr-1"></i> Orang tua & alamat Home Care</h2>
        <label class="block text-xs font-semibold text-slate-600">Nama orang tua / wali
            <input name="nama_orang_tua" value="{{ old('nama_orang_tua') }}" required maxlength="150" class="mt-1 w-full rounded-xl border-slate-200 text-sm focus:border-blue-500 focus:ring-blue-500">
        </label>
        <label class="block text-xs font-semibold text-slate-600">Nomor WhatsApp
            <input name="no_whatsapp" value="{{ old('no_whatsapp') }}" required maxlength="25" inputmode="tel" class="mt-1 w-full rounded-xl border-slate-200 text-sm focus:border-blue-500 focus:ring-blue-500">
        </label>
        <label class="block text-xs font-semibold text-slate-600">Alamat lengkap
            <textarea name="alamat" rows="2" required maxlength="2000" class="mt-1 w-full rounded-xl border-slate-200 text-sm focus:border-blue-500 focus:ring-blue-500">{{ old('alamat') }}</textarea>
        </label>
        <label class="block text-xs font-semibold text-slate-600">Patokan lokasi rumah
            <input name="patokan_lokasi" value="{{ old('patokan_lokasi') }}" required maxlength="255" placeholder="Contoh: dekat masjid / nama perumahan" class="mt-1 w-full rounded-xl border-slate-200 text-sm focus:border-blue-500 focus:ring-blue-500">
        </label>
    </section>

    <section class="bg-white rounded-2xl p-4 shadow-sm border border-slate-100 space-y-3">
        <h2 class="text-sm font-extrabold text-slate-800"><i class="fa-solid fa-list-check text-blue-600 mr-1"></i> Kategori Paket Khusus</h2>
        <p class="text-[11px] text-slate-500">Bisa memilih lebih dari satu kategori; biaya mengikuti tarif tertinggi yang dipilih.</p>
        <div class="space-y-2">
            @foreach($categories as $category => $price)
            <label class="flex items-center justify-between gap-3 p-3 border border-slate-200 rounded-xl cursor-pointer has-[:checked]:border-blue-500 has-[:checked]:bg-blue-50">
                <span class="flex items-center gap-2 text-xs font-bold text-slate-700">
                    <input type="checkbox" name="kategori_khusus[]" value="{{ $category }}" data-price="{{ $price }}" @checked(in_array($category, old('kategori_khusus', ['Bayi']), true)) class="rounded border-slate-300 text-blue-600 focus:ring-blue-500">
                    {{ $category }}
                </span>
                <span class="text-xs font-extrabold text-blue-700">Rp {{ number_format($price, 0, ',', '.') }}</span>
            </label>
            @endforeach
        </div>
        <div class="grid grid-cols-2 gap-3">
            <label class="block text-xs font-semibold text-slate-600">Tanggal tindakan
                <input type="date" name="tanggal_tindakan" value="{{ old('tanggal_tindakan') }}" min="{{ now()->toDateString() }}" required class="mt-1 w-full rounded-xl border-slate-200 text-xs focus:border-blue-500 focus:ring-blue-500">
            </label>
            <label class="block text-xs font-semibold text-slate-600">Sesi
                <select name="sesi_waktu" required class="mt-1 w-full rounded-xl border-slate-200 text-xs focus:border-blue-500 focus:ring-blue-500">
                    <option value="Sesi Pagi (08:00 - 12:00 WIB)" @selected(old('sesi_waktu') === 'Sesi Pagi (08:00 - 12:00 WIB)')>Pagi</option>
                    <option value="Sesi Sore (15:00 - 18:00 WIB)" @selected(old('sesi_waktu') === 'Sesi Sore (15:00 - 18:00 WIB)')>Sore</option>
                </select>
            </label>
        </div>
    </section>

    <section class="bg-white rounded-2xl p-4 shadow-sm border border-slate-100 space-y-3">
        <div class="flex items-center justify-between">
            <h2 class="text-sm font-extrabold text-slate-800"><i class="fa-solid fa-wallet text-blue-600 mr-1"></i> Metode pembayaran</h2>
            <span id="selected-price" class="text-xs font-black text-blue-700"></span>
        </div>
        <div class="flex items-center gap-3 rounded-xl border border-blue-200 p-3">
            <span class="flex h-12 w-12 shrink-0 items-center justify-center rounded-xl bg-blue-50 text-2xl">💵</span>
            <div class="min-w-0 flex-1">
                <p class="text-xs font-extrabold text-slate-800">Bayar di Tempat</p>
                <p class="mt-1 text-[11px] font-semibold text-blue-700">Pembayaran dilakukan saat tim medis tiba di rumah.</p>
            </div>
            <span class="rounded-full bg-green-100 px-3 py-1.5 text-[10px] font-black text-green-700">DI TEMPAT</span>
        </div>
    </section>

    <button type="submit" class="w-full bg-blue-700 hover:bg-blue-800 text-white font-extrabold py-3.5 rounded-2xl shadow-lg shadow-blue-700/20">
        Lanjutkan pendaftaran
    </button>
</form>
@endsection

@push('scripts')
<script>
    (() => {
        const categories = [...document.querySelectorAll('input[name="kategori_khusus[]"]')];
        const priceLabel = document.getElementById('selected-price');
        const update = () => {
            const price = Math.max(0, ...categories.filter((input) => input.checked).map((input) => Number(input.dataset.price)));
            priceLabel.textContent = price ? `Rp ${price.toLocaleString('id-ID')}` : 'Pilih kategori';
        };
        categories.forEach((input) => input.addEventListener('change', update));
        update();
    })();
</script>
@endpush
