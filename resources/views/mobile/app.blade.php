<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>Rumah Sunat Elnara - Klinik El Medika</title>

    <!-- Google Fonts: Plus Jakarta Sans (sesuai dokumen Bab 3) -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <!-- Tailwind CSS CDN -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    fontFamily: {
                        sans: ['"Plus Jakarta Sans"', 'sans-serif'],
                    },
                    colors: {
                        elnara: {
                            50: '#ecfdf5',
                            100: '#d1fae5',
                            200: '#a7f3d0',
                            500: '#10b981',
                            600: '#059669',
                            700: '#047857',
                            800: '#065f46',
                            900: '#064e3b',
                        }
                    }
                }
            }
        }
    </script>

    <!-- Font Awesome Icons -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <style>
        body {
            font-family: 'Plus Jakarta Sans', sans-serif;
            background-color: #0b1329;
            user-select: none;
            -webkit-tap-highlight-color: transparent;
        }

        /* Mobile Screen Container */
        .mobile-screen {
            max-width: 430px;
            min-height: 100vh;
            margin: 0 auto;
            background: #f8fafc;
            position: relative;
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.5);
            display: flex;
            flex-direction: column;
            overflow-x: hidden;
        }

        .no-scrollbar::-webkit-scrollbar {
            display: none;
        }
        .no-scrollbar {
            -ms-overflow-style: none;
            scrollbar-width: none;
        }

        /* Splash Screen Animation */
        #splashScreen {
            transition: opacity 0.5s ease-out, visibility 0.5s;
        }
        #splashScreen.hide {
            opacity: 0;
            visibility: hidden;
            pointer-events: none;
        }
    </style>
</head>
<body class="bg-slate-900 text-slate-800 antialiased selection:bg-emerald-500 selection:text-white">

    <!-- Container Frame Ponsel Android -->
    <div class="mobile-screen pb-24">

        <!-- ========================================== -->
        <!-- 1. LAYAR PEMBUKA (SPLASH SCREEN STATIS)   -->
        <!-- Sesuai Bagian 2 & Tabel Minggu Ke-2       -->
        <!-- ========================================== -->
        <div id="splashScreen" class="fixed inset-0 max-w-[430px] mx-auto z-50 bg-gradient-to-b from-emerald-800 via-emerald-700 to-teal-900 flex flex-col items-center justify-between p-8 text-white text-center">
            <div class="w-full flex justify-end">
                <span class="text-[10px] bg-white/10 px-2 py-0.5 rounded text-emerald-200">Progres Minggu Ke-2</span>
            </div>

            <!-- Logo dan Identitas di Bagian Tengah Layar (sesuai Tabel Laporan) -->
            <div class="flex flex-col items-center justify-center space-y-4 my-auto">
                <div class="w-24 h-24 rounded-3xl bg-white text-emerald-700 shadow-2xl flex items-center justify-center p-4 transform hover:scale-105 transition">
                    <i class="fa-solid fa-staff-snake text-5xl text-emerald-600"></i>
                </div>
                <div>
                    <span class="text-xs font-semibold tracking-widest uppercase text-emerald-200">Klinik El Medika</span>
                    <h1 class="text-2xl font-extrabold tracking-tight text-white mt-1">RUMAH SUNAT ELNARA</h1>
                    <p class="text-xs text-emerald-100/90 mt-1.5 max-w-[260px] mx-auto leading-relaxed">
                        Aplikasi Pelayanan Medis Sirkumsisi Modern & Ramah Anak
                    </p>
                </div>

                <!-- Tanda Status Progres Minggu Ke-2 -->
                <div class="inline-flex items-center gap-2 bg-emerald-900/60 border border-emerald-400/30 px-3.5 py-1.5 rounded-full text-[11px] text-emerald-200 mt-2">
                    <span class="w-2 h-2 rounded-full bg-amber-400 animate-ping"></span>
                    <span>Tampilan Utama Awal (Statis)</span>
                </div>
            </div>

            <!-- Tombol Masuk ke Beranda / Auto transisi -->
            <div class="w-full space-y-2">
                <button onclick="dismissSplash()" class="w-full bg-white text-emerald-800 hover:bg-emerald-50 font-bold py-3.5 px-6 rounded-2xl shadow-lg shadow-black/20 text-sm flex items-center justify-center gap-2 transition active:scale-95">
                    <span>Buka Tampilan Beranda</span>
                    <i class="fa-solid fa-arrow-right text-xs"></i>
                </button>
                <p class="text-[10px] text-emerald-200/80">
                    Otomatis beralih dalam <span id="countdown">4</span> detik...
                </p>
            </div>
        </div>

        <!-- Android Status Bar -->
        <div class="bg-emerald-800 text-white px-5 pt-3 pb-2 text-xs flex justify-between items-center select-none tracking-wider">
            <span class="font-semibold text-emerald-100 flex items-center gap-1.5">
                <i class="fa-solid fa-clock text-[10px]"></i> 08:30 WIB
            </span>
            <div class="flex items-center space-x-2 text-emerald-100 text-[11px]">
                <span class="font-medium text-[10px] bg-emerald-900/80 px-1.5 py-0.5 rounded">Android</span>
                <i class="fa-solid fa-wifi"></i>
                <i class="fa-solid fa-battery-full text-sm"></i>
            </div>
        </div>

        <!-- Tombol Tampilkan Ulang Splash Screen (Untuk Keperluan Demo / Pengujian) -->
        <div class="bg-amber-100 border-b border-amber-200 px-4 py-1.5 text-[11px] text-amber-900 flex justify-between items-center">
            <span class="flex items-center gap-1.5 font-medium">
                <i class="fa-solid fa-mobile-screen text-amber-600"></i> Mode Layout Minggu Ke-2
            </span>
            <button onclick="showSplashAgain()" class="bg-amber-600 hover:bg-amber-700 text-white text-[10px] font-bold px-2.5 py-0.5 rounded transition">
                <i class="fa-solid fa-rotate-left mr-1"></i> Lihat Splash
            </button>
        </div>

        <!-- ========================================== -->
        <!-- 2. HEADER & IDENTITAS KLINIK              -->
        <!-- Sesuai Tabel Minggu Ke-2                  -->
        <!-- ========================================== -->
        <header class="bg-gradient-to-br from-emerald-700 via-emerald-800 to-teal-900 text-white px-5 pt-4 pb-7 rounded-b-[2rem] shadow-sm relative overflow-hidden">
            <div class="flex items-center justify-between">
                <div class="flex items-center gap-3">
                    <div class="w-11 h-11 bg-white rounded-2xl flex items-center justify-center p-2 shadow-sm text-emerald-700">
                        <i class="fa-solid fa-staff-snake text-2xl"></i>
                    </div>
                    <div>
                        <span class="text-[10px] font-bold uppercase tracking-wider text-emerald-300">Klinik El Medika</span>
                        <h2 class="text-base font-extrabold leading-tight text-white tracking-tight">RUMAH SUNAT ELNARA</h2>
                        <p class="text-[11px] text-emerald-100 mt-0.5">Layanan Sirkumsisi Modern Kota Bandar Lampung</p>
                    </div>
                </div>
                <div class="w-9 h-9 rounded-full bg-white/10 flex items-center justify-center text-white border border-white/20">
                    <i class="fa-regular fa-bell text-sm"></i>
                </div>
            </div>

            <!-- Ringkasan Singkat Layanan Khitan (Hardcoded Sesuai Progres) -->
            <div class="mt-4 bg-white/10 backdrop-blur-md rounded-xl p-3 border border-white/15 flex items-center gap-3 text-xs text-white">
                <div class="w-8 h-8 rounded-lg bg-emerald-500/30 flex items-center justify-center text-amber-300 font-bold shrink-0">
                    <i class="fa-solid fa-shield-heart text-sm"></i>
                </div>
                <p class="text-[11px] leading-snug text-emerald-100">
                    Khitan modern ramah anak: tanpa jahit, minim pendarahan, langsung bisa mandi dan beraktivitas normal.
                </p>
            </div>
        </header>

        <main class="px-4 -mt-3 relative z-10 space-y-4">
            @if($lastRegistration && $lastRegistration->order?->payment?->payment_status === 'paid')
            <a data-persisted-payment-success="true" href="{{ route('mobile.tiket.show', $lastRegistration->token) }}" class="block bg-emerald-50 border border-emerald-200 rounded-2xl p-4 text-emerald-900 shadow-sm">
                <span class="flex items-center gap-2 font-extrabold text-sm"><i class="fa-solid fa-circle-check text-emerald-600"></i> Pembayaran berhasil</span>
                <span class="block text-xs mt-1">Pembayaran untuk {{ $lastRegistration->nama_anak }} sudah terkonfirmasi. Lihat tiket dan detail pembayaran.</span>
            </a>
            @endif

            <section id="home-care-registration" class="bg-blue-50 border border-blue-100 rounded-2xl p-4">
                <div class="flex items-start gap-3">
                    <span class="w-10 h-10 rounded-xl bg-white text-blue-700 flex items-center justify-center shrink-0"><i class="fa-solid fa-house-medical"></i></span>
                    <div class="flex-1">
                        <h3 class="text-sm font-extrabold text-blue-900">Paket Khusus Home Care</h3>
                        <p class="text-[11px] text-blue-800 mt-1 leading-relaxed">Pilih kategori pasien dan jadwal kunjungan. Pembayaran dilakukan di tempat saat tim medis tiba.</p>
                        <a href="{{ route('mobile.pendaftaran.paket-khusus') }}" class="inline-flex mt-3 bg-blue-700 hover:bg-blue-800 text-white text-xs font-bold px-4 py-2.5 rounded-xl transition">
                            Daftar Home Care <i class="fa-solid fa-arrow-right ml-2"></i>
                        </a>
                    </div>
                </div>
            </section>

            <!-- ========================================== -->
            <!-- 3. AREA INFO & PANDUAN SINGKAT (SESI)      -->
            <!-- Sesuai Tabel Minggu Ke-2                  -->
            <!-- ========================================== -->
            <div class="bg-white rounded-2xl p-4 shadow-sm border border-slate-100 space-y-2.5">
                <div class="flex items-center justify-between">
                    <h3 class="text-xs font-bold text-slate-800 flex items-center gap-1.5 uppercase tracking-wider">
                        <i class="fa-solid fa-circle-info text-emerald-600"></i> Panduan Alur & Sesi Layanan
                    </h3>
                    <span class="text-[10px] font-semibold text-slate-400 bg-slate-100 px-2 py-0.5 rounded">Teks Statis</span>
                </div>

                <div class="grid grid-cols-2 gap-2 text-[11px]">
                    <div class="bg-emerald-50/70 border border-emerald-100 p-2.5 rounded-xl">
                        <div class="flex items-center gap-1 text-emerald-800 font-bold">
                            <i class="fa-regular fa-sun text-amber-500 text-xs"></i> Sesi Pagi
                        </div>
                        <p class="text-slate-600 mt-1 font-semibold text-xs">08:00 - 12:00 WIB</p>
                        <p class="text-[10px] text-slate-500 mt-0.5">Sirkumsisi Bayi & Anak-Anak</p>
                    </div>

                    <div class="bg-teal-50/70 border border-teal-100 p-2.5 rounded-xl">
                        <div class="flex items-center gap-1 text-teal-800 font-bold">
                            <i class="fa-solid fa-cloud-sun text-teal-600 text-xs"></i> Sesi Sore
                        </div>
                        <p class="text-slate-600 mt-1 font-semibold text-xs">15:00 - 18:00 WIB</p>
                        <p class="text-[10px] text-slate-500 mt-0.5">Sirkumsisi Anak & Dewasa</p>
                    </div>
                </div>

                <p class="text-[10px] text-slate-500 leading-relaxed bg-slate-50 p-2 rounded-lg border border-slate-100">
                    <strong class="text-slate-700">Alur Pelayanan:</strong> Pilih Paket Sunat &rarr; Pilih Jadwal Dokter &rarr; Isi Formulir Anak &rarr; Konfirmasi Antrean &rarr; Hadir di Ruang Tindakan.
                </p>
            </div>

            <!-- ========================================== -->
            <!-- 4. MENU NAVIGASI UTAMA                     -->
            <!-- Sesuai Tabel Minggu Ke-2                  -->
            <!-- ========================================== -->
            <div class="space-y-2">
                <div class="flex items-center justify-between px-1">
                    <h3 class="text-xs font-bold text-slate-800 uppercase tracking-wider">Menu Navigasi Utama</h3>
                    <span class="text-[10px] text-amber-600 font-medium bg-amber-50 px-2 py-0.5 rounded">Kerangka Menu</span>
                </div>

                <div class="grid grid-cols-5 gap-2 text-center">
                    <!-- 1. Beranda -->
                    <button onclick="showToast('Anda sudah berada di Halaman Beranda.')" class="bg-white p-2.5 rounded-2xl shadow-sm border border-slate-100 hover:border-emerald-300 transition flex flex-col items-center">
                        <div class="w-10 h-10 rounded-xl bg-emerald-100 text-emerald-700 flex items-center justify-center text-base mb-1">
                            <i class="fa-solid fa-house-medical"></i>
                        </div>
                        <span class="text-[10px] font-semibold text-slate-700 leading-tight">Beranda</span>
                    </button>

                    <!-- 2. Paket Khitan -->
                    <a href="#katalog-section" class="bg-white p-2.5 rounded-2xl shadow-sm border border-slate-100 hover:border-emerald-300 transition flex flex-col items-center">
                        <div class="w-10 h-10 rounded-xl bg-teal-100 text-teal-700 flex items-center justify-center text-base mb-1">
                            <i class="fa-solid fa-shapes"></i>
                        </div>
                        <span class="text-[10px] font-semibold text-slate-700 leading-tight">Paket</span>
                    </a>

                    <!-- 3. Jadwal Dokter -->
                    <a href="#dokter-section" class="bg-white p-2.5 rounded-2xl shadow-sm border border-slate-100 hover:border-emerald-300 transition flex flex-col items-center">
                        <div class="w-10 h-10 rounded-xl bg-blue-100 text-blue-700 flex items-center justify-center text-base mb-1">
                            <i class="fa-solid fa-user-doctor"></i>
                        </div>
                        <span class="text-[10px] font-semibold text-slate-700 leading-tight">Dokter</span>
                    </a>

                    <!-- 4. Daftar Mandiri -->
                    <a href="{{ route('mobile.pendaftaran.paket-khusus') }}" class="bg-white p-2.5 rounded-2xl shadow-sm border border-slate-100 hover:border-emerald-300 transition flex flex-col items-center">
                        <div class="w-10 h-10 rounded-xl bg-amber-100 text-amber-700 flex items-center justify-center text-base mb-1">
                            <i class="fa-solid fa-file-pen"></i>
                        </div>
                        <span class="text-[10px] font-semibold text-slate-700 leading-tight">Daftar</span>
                    </a>

                    <!-- 5. Cek Tiket -->
                    <a href="{{ session('latest_registration_token') ? route('mobile.tiket.show', session('latest_registration_token')) : route('mobile.home') . '#home-care-registration' }}" class="bg-white p-2.5 rounded-2xl shadow-sm border border-slate-100 hover:border-emerald-300 transition flex flex-col items-center">
                        <div class="w-10 h-10 rounded-xl bg-purple-100 text-purple-700 flex items-center justify-center text-base mb-1">
                            <i class="fa-solid fa-ticket"></i>
                        </div>
                        <span class="text-[10px] font-semibold text-slate-700 leading-tight">Cek Tiket</span>
                    </a>
                </div>
            </div>

            <!-- ========================================== -->
            <!-- 5. KARTU DOKTER & JADWAL (KERANGKA DUMMY)  -->
            <!-- Sesuai Tabel Minggu Ke-2                  -->
            <!-- ========================================== -->
            <div id="dokter-section" class="pt-1 space-y-2">
                <div class="flex items-center justify-between px-1">
                    <div>
                        <h3 class="text-xs font-bold text-slate-800 uppercase tracking-wider">Kartu Dokter Bertugas</h3>
                        <p class="text-[10px] text-slate-400">Kerangka tata letak informasi dokter & lisensi</p>
                    </div>
                    <span class="text-[10px] bg-slate-200 text-slate-600 px-2 py-0.5 rounded font-mono">Dummy Data</span>
                </div>

                <div class="space-y-2.5">
                    <!-- Dokter 1 Dummy -->
                    <div class="bg-white rounded-2xl p-3.5 shadow-sm border border-slate-100 flex items-start gap-3">
                        <div class="w-12 h-12 rounded-xl bg-emerald-100 text-emerald-800 flex items-center justify-center text-xl shrink-0">
                            <i class="fa-solid fa-user-doctor"></i>
                        </div>
                        <div class="flex-1">
                            <div class="flex items-start justify-between">
                                <div>
                                    <h4 class="text-xs font-bold text-slate-800">dr. H. Ahmad Fauzi, Sp.B</h4>
                                    <p class="text-[11px] text-emerald-600 font-medium">Spesialis Bedah & Sirkumsisi Modern</p>
                                </div>
                                <span class="text-[9px] bg-emerald-50 text-emerald-700 px-1.5 py-0.5 rounded font-semibold">Aktif</span>
                            </div>
                            <div class="mt-2 pt-2 border-t border-slate-100 flex items-center justify-between text-[10px] text-slate-500">
                                <span><i class="fa-solid fa-id-card text-[9px] text-slate-400 mr-1"></i>STR: 18.01.2.1.2023.8821</span>
                                <span class="font-medium text-slate-700">Senin - Sabtu (08:00 - 12:00)</span>
                            </div>
                        </div>
                    </div>

                    <!-- Dokter 2 Dummy -->
                    <div class="bg-white rounded-2xl p-3.5 shadow-sm border border-slate-100 flex items-start gap-3">
                        <div class="w-12 h-12 rounded-xl bg-teal-100 text-teal-800 flex items-center justify-center text-xl shrink-0">
                            <i class="fa-solid fa-user-doctor"></i>
                        </div>
                        <div class="flex-1">
                            <div class="flex items-start justify-between">
                                <div>
                                    <h4 class="text-xs font-bold text-slate-800">dr. Rizky Kurniawan</h4>
                                    <p class="text-[11px] text-teal-600 font-medium">Sirkumsisi Medis & Hipnoterapi Anak</p>
                                </div>
                                <span class="text-[9px] bg-teal-50 text-teal-700 px-1.5 py-0.5 rounded font-semibold">Aktif</span>
                            </div>
                            <div class="mt-2 pt-2 border-t border-slate-100 flex items-center justify-between text-[10px] text-slate-500">
                                <span><i class="fa-solid fa-id-card text-[9px] text-slate-400 mr-1"></i>STR: 18.02.1.1.2024.5512</span>
                                <span class="font-medium text-slate-700">Senin - Minggu (15:00 - 18:00)</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- ========================================== -->
            <!-- 6. DAFTAR PAKET SUNAT AWAL (LAYOUT KASAR)  -->
            <!-- Sesuai Tabel Minggu Ke-2                  -->
            <!-- ========================================== -->
            <div id="katalog-section" class="pt-1 space-y-2">
                <div class="flex items-center justify-between px-1">
                    <div>
                        <h3 class="text-xs font-bold text-slate-800 uppercase tracking-wider">Daftar Paket Sunat Awal</h3>
                        <p class="text-[10px] text-slate-400">Susunan kotak/list awal metode & fasilitas</p>
                    </div>
                    <span class="text-[10px] bg-amber-100 text-amber-800 px-2 py-0.5 rounded font-medium">Layout Awal</span>
                </div>

                <div class="space-y-3">
                    <!-- Paket 1 -->
                    <div class="bg-white rounded-2xl p-4 shadow-sm border border-slate-100 space-y-2.5">
                        <div class="flex items-start justify-between">
                            <div>
                                <span class="text-[10px] font-bold text-emerald-700 bg-emerald-50 px-2 py-0.5 rounded">Metode Klem Cincin</span>
                                <h4 class="text-xs font-bold text-slate-800 mt-1">Paket Cincin / Klapp Modern</h4>
                            </div>
                            <span class="text-xs font-black text-emerald-700">Rp 1.250.000</span>
                        </div>
                        <p class="text-[11px] text-slate-500 leading-relaxed">
                            Metode tanpa jahit dan tanpa perban. Anak bebas mandi dan beraktivitas normal.
                        </p>
                        <div class="bg-slate-50 p-2 rounded-xl text-[10px] text-slate-600 space-y-1">
                            <div><i class="fa-solid fa-check text-emerald-500 mr-1.5"></i>Celana sunat pelindung + obat paten</div>
                            <div><i class="fa-solid fa-check text-emerald-500 mr-1.5"></i>Kontrol gratis sampai klem lepas</div>
                        </div>
                        <button onclick="showToast('Detail lengkap paket belum tersambung di progres Minggu ke-2.')" class="w-full text-center py-2 bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold rounded-xl text-xs transition">
                            Lihat Rincian (Kerangka)
                        </button>
                    </div>

                    <!-- Paket 2 -->
                    <div class="bg-white rounded-2xl p-4 shadow-sm border border-slate-100 space-y-2.5">
                        <div class="flex items-start justify-between">
                            <div>
                                <span class="text-[10px] font-bold text-teal-700 bg-teal-50 px-2 py-0.5 rounded">Metode Flash Laser</span>
                                <h4 class="text-xs font-bold text-slate-800 mt-1">Paket Laser Pro Presisi</h4>
                            </div>
                            <span class="text-xs font-black text-teal-700">Rp 1.000.000</span>
                        </div>
                        <p class="text-[11px] text-slate-500 leading-relaxed">
                            Teknologi cauter presisi, minim pendarahan dan proses tindakan cepat 15-20 menit.
                        </p>
                        <div class="bg-slate-50 p-2 rounded-xl text-[10px] text-slate-600 space-y-1">
                            <div><i class="fa-solid fa-check text-teal-500 mr-1.5"></i>Celana sunat pelindung standar</div>
                            <div><i class="fa-solid fa-check text-teal-500 mr-1.5"></i>Obat minum, salep & sertifikat berani</div>
                        </div>
                        <button onclick="showToast('Detail lengkap paket belum tersambung di progres Minggu ke-2.')" class="w-full text-center py-2 bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold rounded-xl text-xs transition">
                            Lihat Rincian (Kerangka)
                        </button>
                    </div>

                    <!-- Paket 3 -->
                    <div class="bg-white rounded-2xl p-4 shadow-sm border border-slate-100 space-y-2.5">
                        <div class="flex items-start justify-between">
                            <div>
                                <span class="text-[10px] font-bold text-blue-700 bg-blue-50 px-2 py-0.5 rounded">Metode Lem Bedah</span>
                                <h4 class="text-xs font-bold text-slate-800 mt-1">Paket Lem Sealer Modern</h4>
                            </div>
                            <span class="text-xs font-black text-blue-700">Rp 1.600.000</span>
                        </div>
                        <p class="text-[11px] text-slate-500 leading-relaxed">
                            Penutupan luka menggunakan cairan perekat medis tanpa jahitan dan tanpa alat menempel.
                        </p>
                        <div class="bg-slate-50 p-2 rounded-xl text-[10px] text-slate-600 space-y-1">
                            <div><i class="fa-solid fa-check text-blue-500 mr-1.5"></i>2x Celana pelindung + paket obat grade A</div>
                            <div><i class="fa-solid fa-check text-blue-500 mr-1.5"></i>Tidak perlu kontrol lepas alat</div>
                        </div>
                        <button onclick="showToast('Detail lengkap paket belum tersambung di progres Minggu ke-2.')" class="w-full text-center py-2 bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold rounded-xl text-xs transition">
                            Lihat Rincian (Kerangka)
                        </button>
                    </div>
                </div>
            </div>

            <!-- Catatan Kaki Progres -->
            <div class="p-3 bg-slate-100 rounded-xl text-center text-[10px] text-slate-500 space-y-0.5">
                <p class="font-bold text-slate-600">Rumah Sunat Elnara (Klinik El Medika)</p>
                <p>Status: Laporan Progres Minggu Ke-2 — Awal Pembuatan Tampilan Mobile</p>
            </div>

        </main>

        <!-- Bottom Navigation Bar Statis (Sesuai Android Studio Layout) -->
        <nav class="fixed bottom-0 left-1/2 -translate-x-1/2 w-full max-w-[430px] bg-white border-t border-slate-200 px-4 py-2 z-40 shadow-lg">
            <div class="flex justify-around items-center text-xs">
                <button onclick="showToast('Navigasi: Anda sedang di Beranda.')" class="flex flex-col items-center py-1 text-emerald-600 font-bold">
                    <i class="fa-solid fa-house-medical text-lg mb-1"></i>
                    <span class="text-[10px]">Beranda</span>
                </button>
                <a href="#katalog-section" class="flex flex-col items-center py-1 text-slate-400 hover:text-emerald-600">
                    <i class="fa-solid fa-shapes text-lg mb-1"></i>
                    <span class="text-[10px]">Paket</span>
                </a>
                <a href="#dokter-section" class="flex flex-col items-center py-1 text-slate-400 hover:text-emerald-600">
                    <i class="fa-solid fa-user-doctor text-lg mb-1"></i>
                    <span class="text-[10px]">Dokter</span>
                </a>
                <a href="{{ route('mobile.pendaftaran.paket-khusus') }}" class="flex flex-col items-center py-1 text-slate-400 hover:text-emerald-600">
                    <i class="fa-solid fa-file-pen text-lg mb-1"></i>
                    <span class="text-[10px]">Daftar</span>
                </a>
                <a href="{{ session('latest_registration_token') ? route('mobile.tiket.show', session('latest_registration_token')) : route('mobile.home') . '#home-care-registration' }}" class="flex flex-col items-center py-1 text-slate-400 hover:text-emerald-600">
                    <i class="fa-solid fa-ticket text-lg mb-1"></i>
                    <span class="text-[10px]">Tiket</span>
                </a>
            </div>
        </nav>

        <!-- Toast Notification Pop-up -->
        <div id="toastNotification" class="fixed bottom-20 left-1/2 -translate-x-1/2 bg-slate-800 text-white text-xs px-4 py-2.5 rounded-xl shadow-xl opacity-0 pointer-events-none transition-all duration-300 z-50 text-center max-w-[320px]">
            <span id="toastMessage">Pemberitahuan</span>
        </div>

    </div>

    <script>
        // Transisi Otomatis Splash Screen (4 detik)
        let countdownTimer = 4;
        const countdownEl = document.getElementById('countdown');
        const splashEl = document.getElementById('splashScreen');

        const interval = setInterval(() => {
            countdownTimer--;
            if (countdownEl) countdownEl.textContent = countdownTimer;
            if (countdownTimer <= 0) {
                clearInterval(interval);
                dismissSplash();
            }
        }, 1000);

        function dismissSplash() {
            if (splashEl) {
                splashEl.classList.add('hide');
            }
        }

        function showSplashAgain() {
            if (splashEl) {
                splashEl.classList.remove('hide');
                countdownTimer = 4;
                if (countdownEl) countdownEl.textContent = countdownTimer;
            }
        }

        function showToast(message) {
            const toast = document.getElementById('toastNotification');
            const toastMsg = document.getElementById('toastMessage');
            toastMsg.textContent = message;
            toast.classList.remove('opacity-0', 'pointer-events-none');
            toast.classList.add('opacity-100');
            setTimeout(() => {
                toast.classList.remove('opacity-100');
                toast.classList.add('opacity-0', 'pointer-events-none');
            }, 2500);
        }
    </script>
    @push('scripts')
    <script>
        (() => {
            const token = localStorage.getItem('elnara_latest_registration_token');
            if (!token || document.querySelector('[data-persisted-payment-success]')) return;
            fetch(`/tiket/${encodeURIComponent(token)}/status`, { headers: { Accept: 'application/json' } })
                .then((response) => response.ok ? response.json() : null)
                .then((payment) => {
                    if (!payment || !payment.paid) return;
                    const banner = document.createElement('a');
                    banner.href = `/tiket/${encodeURIComponent(token)}`;
                    banner.dataset.persistedPaymentSuccess = 'true';
                    banner.className = 'block bg-emerald-50 border border-emerald-200 rounded-2xl p-4 text-emerald-900 shadow-sm';
                    banner.innerHTML = '<span class="flex items-center gap-2 font-extrabold text-sm"><i class="fa-solid fa-circle-check text-emerald-600"></i> Pembayaran berhasil</span><span class="block text-xs mt-1">Pembayaran sudah terkonfirmasi. Lihat tiket dan detail pembayaran.</span>';
                    document.querySelector('main.px-4')?.prepend(banner);
                })
                .catch((error) => console.error('Gagal memeriksa status pembayaran terakhir.', error));
        })();
    </script>
    @endpush
</body>
</html>
