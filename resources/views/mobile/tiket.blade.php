@extends('layouts.mobile')

@section('title', 'Tiket & Pembayaran - Rumah Sunat Elnara')

@php
    $payment = $registration->order->payment;
    $isPaid = $payment->payment_status === 'paid';
@endphp

@section('content')
<div class="bg-blue-800 text-white px-5 pt-4 pb-6 rounded-b-2xl shadow-md flex items-center justify-between">
    <a href="{{ route('mobile.home') }}" class="w-9 h-9 rounded-xl bg-white/10 flex items-center justify-center">
        <i class="fa-solid fa-arrow-left text-sm"></i>
    </a>
    <h1 class="text-sm font-bold tracking-tight">Tiket & Pembayaran</h1>
    <div class="w-9"></div>
</div>

<div class="p-4 space-y-4" id="payment-page" data-status-url="{{ route('mobile.tiket.status', $registration->token) }}">
    @if(session('payment_error'))
    <div role="alert" class="bg-rose-50 border border-rose-200 text-rose-800 rounded-2xl p-3 text-xs">
        {{ session('payment_error') }}
    </div>
    @endif
    @if($isPaid)
    <div id="payment-success" role="status" class="bg-emerald-50 border border-emerald-200 text-emerald-900 rounded-2xl p-4">
        <p class="font-black text-base"><i class="fa-solid fa-circle-check text-emerald-600 mr-1"></i> Pembayaran berhasil</p>
        <p class="text-xs mt-1">Pembayaran sudah terkonfirmasi. Status ini akan tetap tersimpan saat Anda membuka tiket kembali.</p>
    </div>
    @else
    <div id="payment-success" role="status" class="hidden bg-emerald-50 border border-emerald-200 text-emerald-900 rounded-2xl p-4">
        <p class="font-black text-base"><i class="fa-solid fa-circle-check text-emerald-600 mr-1"></i> Pembayaran berhasil</p>
        <p class="text-xs mt-1">Pembayaran sudah terkonfirmasi.</p>
    </div>
    @endif

    <section class="bg-white rounded-2xl p-4 shadow-sm border border-slate-100">
        <div class="flex justify-between items-start gap-3 border-b border-slate-100 pb-3">
            <div>
                <p class="text-[10px] uppercase tracking-wide text-slate-400 font-bold">Nomor pendaftaran</p>
                <p class="text-sm font-black text-slate-800">{{ $registration->no_pendaftaran }}</p>
            </div>
            <span class="bg-blue-50 text-blue-800 px-3 py-1 rounded-full text-xs font-extrabold">{{ $registration->no_antrean }}</span>
        </div>
        <dl class="space-y-2 pt-3 text-xs">
            <div class="flex justify-between gap-3"><dt class="text-slate-500">Pasien</dt><dd class="font-bold text-right">{{ $registration->nama_anak }}</dd></div>
            <div class="flex justify-between gap-3"><dt class="text-slate-500">Paket</dt><dd class="font-bold text-right">{{ $registration->kategori_khusus }}</dd></div>
            <div class="flex justify-between gap-3"><dt class="text-slate-500">Lokasi</dt><dd class="font-bold text-right">{{ $registration->lokasi_tindakan }}</dd></div>
            <div class="flex justify-between gap-3"><dt class="text-slate-500">Alamat</dt><dd class="font-bold text-right max-w-[65%]">{{ $registration->alamat }} • {{ $registration->patokan_lokasi }}</dd></div>
            <div class="flex justify-between gap-3"><dt class="text-slate-500">Dokter</dt><dd class="font-bold text-right">{{ $registration->dokter->nama_dokter }}</dd></div>
            <div class="flex justify-between gap-3"><dt class="text-slate-500">Jadwal</dt><dd class="font-bold text-right">{{ $registration->tanggal_tindakan->format('d-m-Y') }} • {{ $registration->sesi_waktu }}</dd></div>
            <div class="flex justify-between gap-3"><dt class="text-slate-500">Total</dt><dd class="font-black text-blue-700 text-right">Rp {{ number_format($payment->amount, 0, ',', '.') }}</dd></div>
        </dl>
    </section>

    <section class="bg-white rounded-2xl p-4 shadow-sm border border-slate-100">
        <div class="flex justify-between items-center">
            <h2 class="text-sm font-extrabold text-slate-800">Pembayaran</h2>
            <span id="payment-status" class="rounded-full px-3 py-1 text-[10px] font-black {{ $isPaid ? 'bg-emerald-100 text-emerald-800' : 'bg-amber-100 text-amber-800' }}">
                {{ $isPaid ? 'LUNAS' : strtoupper($payment->payment_status) }}
            </span>
        </div>
        <p class="mt-2 text-xs text-slate-600">
            Metode:
            {{ match($payment->payment_method) {
                'virtual_account' => 'Virtual Account ' . $payment->channel_code,
                'qris' => 'QRIS',
                default => 'Bayar di Tempat',
            } }}
        </p>

        @if($payment->payment_method === 'virtual_account' && $payment->virtual_account && !$isPaid)
        <div class="mt-4 rounded-xl bg-slate-50 border border-slate-200 p-3">
            <p class="text-[10px] text-slate-500 font-bold uppercase">Nomor Virtual Account</p>
            <div class="mt-1 flex items-center gap-2">
                <code id="virtual-account" class="flex-1 text-lg font-black tracking-wide text-slate-900">{{ $payment->virtual_account }}</code>
                <button type="button" onclick="copyVirtualAccount()" class="shrink-0 rounded-lg bg-blue-700 text-white text-xs font-bold px-3 py-2">
                    <i class="fa-regular fa-copy mr-1"></i>Salin
                </button>
            </div>
            <p class="mt-2 text-[10px] text-slate-500">Selesaikan pembayaran sesuai nominal sebelum VA kedaluwarsa.</p>
        </div>
        @elseif($payment->payment_method === 'qris' && $payment->qr_image && !$isPaid)
        <div class="mt-4 text-center rounded-xl bg-slate-50 border border-slate-200 p-4">
            <img src="data:image/png;base64,{{ $payment->qr_image }}" alt="QRIS pembayaran" class="max-w-full w-72 mx-auto bg-white rounded-lg">
            <a href="data:image/png;base64,{{ $payment->qr_image }}" download="qris-{{ $registration->no_pendaftaran }}.png" class="inline-block mt-3 rounded-xl bg-blue-700 text-white text-xs font-bold px-4 py-2.5">
                <i class="fa-solid fa-download mr-1"></i>Unduh QRIS PNG
            </a>
            <p class="mt-2 text-[10px] text-slate-500">Pindai menggunakan aplikasi pembayaran yang mendukung QRIS.</p>
        </div>
        @elseif($payment->payment_method === 'cod')
        <div class="mt-4 rounded-xl bg-blue-50 border border-blue-100 p-3 text-xs text-blue-900">
            Pembayaran dilakukan kepada tim medis saat tiba di lokasi Home Care.
        </div>
        @elseif(!$isPaid)
        <div class="mt-4 rounded-xl bg-amber-50 border border-amber-200 p-3 text-xs text-amber-900">
            Pembayaran belum terkonfirmasi. Muat ulang halaman beberapa saat lagi atau hubungi klinik.
        </div>
        @endif

    </section>

    <a href="{{ route('mobile.home') }}" class="block text-center text-xs font-bold text-blue-700 py-2">Kembali ke beranda</a>
</div>
@endsection

@push('scripts')
<script>
    localStorage.setItem('elnara_latest_registration_token', @json($registration->token));
</script>
@if($payment->payment_method === 'virtual_account' && $payment->virtual_account && !$isPaid)
<script>
    function copyVirtualAccount() {
        const value = document.getElementById('virtual-account').textContent.trim();
        const button = document.querySelector('button[onclick="copyVirtualAccount()"]');
        const copied = () => {
            button.innerHTML = '<i class="fa-solid fa-check mr-1"></i>Tersalin';
        };
        const failed = (error) => {
            console.error('Gagal menyalin nomor VA.', error);
            button.textContent = 'Salin manual';
        };
        if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(value).then(copied).catch(failed);
        } else {
            const input = document.createElement('textarea');
            input.value = value;
            input.style.position = 'fixed';
            input.style.opacity = '0';
            document.body.appendChild(input);
            input.select();
            const success = document.execCommand('copy');
            input.remove();
            if (success) copied();
            else failed(new Error('Clipboard API is not available.'));
        }
    }
</script>
@endif
@if(!$isPaid && $payment->payment_method !== 'cod')
<script>
    const paymentStatusUrl = document.getElementById('payment-page').dataset.statusUrl;
    const refreshPaymentStatus = async () => {
        try {
            const response = await fetch(paymentStatusUrl, { headers: { Accept: 'application/json' } });
            if (!response.ok) return;
            const payment = await response.json();
            if (payment.paid) {
                document.getElementById('payment-success').classList.remove('hidden');
                const status = document.getElementById('payment-status');
                status.textContent = 'LUNAS';
                status.className = 'rounded-full px-3 py-1 text-[10px] font-black bg-emerald-100 text-emerald-800';
                window.setTimeout(() => window.location.reload(), 1200);
            }
        } catch (error) {
            console.error('Gagal memperbarui status pembayaran.', error);
        }
    };
    window.setInterval(refreshPaymentStatus, 7000);
</script>
@endif
@endpush
