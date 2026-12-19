<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>@yield('title', 'Rumah Sunat Elnara - Klinik El Medika')</title>

    <!-- Google Fonts: Plus Jakarta Sans (sesuai Dokumen Bab 3.4.2) -->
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
                        },
                        medis: {
                            50: '#f0fdfa',
                            500: '#14b8a6',
                            600: '#0d9488',
                            700: '#0f766e',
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
            background-color: #0f172a;
            user-select: none;
            -webkit-tap-highlight-color: transparent;
        }

        /* Mobile Frame Container: Tampilan Smartphone Nyata */
        .mobile-screen {
            max-width: 440px;
            min-height: 100vh;
            margin: 0 auto;
            background: #f8fafc;
            position: relative;
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.4);
            display: flex;
            flex-direction: column;
            overflow-x: hidden;
        }

        /* Hide scrollbar for tabs */
        .no-scrollbar::-webkit-scrollbar {
            display: none;
        }
        .no-scrollbar {
            -ms-overflow-style: none;
            scrollbar-width: none;
        }

        .pulse-subtle {
            animation: pulseSubtle 2s cubic-bezier(0.4, 0, 0.6, 1) infinite;
        }
        @keyframes pulseSubtle {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.7; }
        }
    </style>
    @stack('styles')
</head>
<body class="bg-slate-900 text-slate-800 antialiased selection:bg-emerald-500 selection:text-white">

    <!-- Container Aplikasi Mobile -->
    <div class="mobile-screen pb-20">
        
        <!-- Status Bar Simulasi Ponsel -->
        <div class="bg-emerald-700 text-white px-5 pt-3 pb-2 text-xs flex justify-between items-center select-none tracking-wider">
            <span class="font-semibold text-emerald-100 flex items-center gap-1.5">
                <i class="fa-solid fa-clock text-[10px]"></i> 08:30 WIB
            </span>
            <div class="flex items-center space-x-2 text-emerald-100 text-[11px]">
                <span class="font-medium text-[10px] bg-emerald-800/80 px-1.5 py-0.5 rounded">4G LTE</span>
                <i class="fa-solid fa-wifi"></i>
                <i class="fa-solid fa-battery-full text-sm"></i>
            </div>
        </div>

        <!-- Konten Halaman Mobile -->
        <main class="flex-1">
            @yield('content')
        </main>

        <!-- Bottom Navigation Bar Mobile (Bab IV) -->
        <nav class="fixed bottom-0 left-1/2 -translate-x-1/2 w-full max-w-[440px] bg-white/95 backdrop-blur-md border-t border-slate-200/80 px-4 py-2 z-50 shadow-lg">
            <div class="flex justify-around items-center text-xs">
                <a href="{{ route('mobile.home') }}" class="flex flex-col items-center py-1 {{ request()->routeIs('mobile.home') ? 'text-emerald-600 font-bold' : 'text-slate-400 hover:text-slate-600' }} transition">
                    <i class="fa-solid fa-house-medical text-lg mb-1"></i>
                    <span>Beranda</span>
                </a>
                <a href="#katalog-section" class="flex flex-col items-center py-1 text-slate-400 hover:text-emerald-600 transition">
                    <i class="fa-solid fa-clipboard-list text-lg mb-1"></i>
                    <span>Paket Sunat</span>
                </a>
                <a href="{{ route('mobile.jadwal.dokter') }}" class="flex flex-col items-center py-1 {{ request()->routeIs('mobile.jadwal.dokter') ? 'text-emerald-600 font-bold' : 'text-slate-400 hover:text-slate-600' }} transition">
                    <i class="fa-solid fa-user-doctor text-lg mb-1"></i>
                    <span>Jadwal Dokter</span>
                </a>
                <a href="{{ route('mobile.pendaftaran.paket-khusus') }}" class="flex flex-col items-center py-1 text-slate-400 hover:text-emerald-600 transition relative">
                    <div class="w-10 h-10 -mt-5 bg-gradient-to-tr from-emerald-600 to-teal-500 rounded-full flex items-center justify-center text-white shadow-md shadow-emerald-500/30">
                        <i class="fa-solid fa-calendar-plus text-base"></i>
                    </div>
                    <span class="text-[10px] mt-0.5">Daftar</span>
                </a>
                <a href="{{ session('latest_registration_token') ? route('mobile.tiket.show', session('latest_registration_token')) : route('mobile.home') . '#home-care-registration' }}" class="flex flex-col items-center py-1 text-slate-400 hover:text-slate-600 transition">
                    <i class="fa-solid fa-ticket-simple text-lg mb-1"></i>
                    <span>Tiket</span>
                </a>
            </div>
        </nav>

    </div>

    @stack('scripts')
</body>
</html>
