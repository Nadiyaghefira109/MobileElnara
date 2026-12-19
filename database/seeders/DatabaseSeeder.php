<?php

namespace Database\Seeders;

use App\Models\Dokter;
use App\Models\PaketSunat;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // 1. Akun Admin / Kasir Klinik
        User::firstOrCreate(
            ['email' => 'admin@rumahsunatelnara.com'],
            [
                'name' => 'Staf Administrasi Elnara',
                'password' => Hash::make('password123'),
                'role' => 'admin',
                'phone' => '081278901234',
            ]
        );

        // 2. Data Master Dokter Berlisensi
        $dokters = [
            [
                'nama_dokter' => 'dr. H. Ahmad Fauzi, Sp.B',
                'spesialisasi' => 'Spesialis Bedah & Sirkumsisi Modern',
                'no_str' => '18.01.2.1.2023.8821',
                'hari_praktik' => 'Senin - Sabtu',
                'jam_mulai' => '08:00:00',
                'jam_selesai' => '12:00:00',
                'is_active' => true,
                'foto' => 'doctor_1.png',
            ],
            [
                'nama_dokter' => 'dr. Rizky Kurniawan',
                'spesialisasi' => 'Dokter Sirkumsisi Medis & Hipnoterapi Anak',
                'no_str' => '18.02.1.1.2024.5512',
                'hari_praktik' => 'Senin - Minggu',
                'jam_mulai' => '15:00:00',
                'jam_selesai' => '18:00:00',
                'is_active' => true,
                'foto' => 'doctor_2.png',
            ],
            [
                'nama_dokter' => 'dr. Aulia Rahma, M.Biomed',
                'spesialisasi' => 'Konsultan Sirkumsisi Bayi & Ramah Anak',
                'no_str' => '18.03.1.2.2024.9102',
                'hari_praktik' => 'Selasa - Sabtu',
                'jam_mulai' => '09:00:00',
                'jam_selesai' => '15:00:00',
                'is_active' => true,
                'foto' => 'doctor_3.png',
            ],
        ];

        foreach ($dokters as $doc) {
            Dokter::updateOrCreate(['nama_dokter' => $doc['nama_dokter']], $doc);
        }

        // 3. Data Master Paket Sirkumsisi
        $pakets = [
            [
                'nama_paket' => 'Paket Cincin / Klapp Modern',
                'metode' => 'Klem Cincin Tanpa Jahit',
                'harga' => 1250000,
                'badge' => 'Pilihan Terfavorit',
                'deskripsi' => 'Metode sirkumsisi modern paling diminati anak-anak. Menggunakan tabung klem khusus tanpa jarum jahit dan perban basah. Anak bisa langsung mandi, buang air kecil lancar, dan beraktivitas santai.',
                'benefit' => "Celana Sunat Pelindung Khusus (1 pcs)\nPaket Obat Paten Anti-Nyeri & Antibiotik Sirup/Tablet\nKontrol Gratis Sampai Klem Lepas dan Sembuh\nSertifikat Khitan Anak Berani & Bingkisan Mainan",
                'is_active' => true,
            ],
            [
                'nama_paket' => 'Paket Laser Pro Presisi',
                'metode' => 'Flash Cauter Laser',
                'harga' => 1000000,
                'badge' => 'Hemat & Efisien',
                'deskripsi' => 'Metode elektrokauter termal presisi dengan pemotongan minim pendarahan. Proses cepat 15-20 menit dengan jahitan benang diserap tubuh.',
                'benefit' => "Celana Sunat Pelindung Standar\nPaket Obat Minum & Salep Perawatan Luka\nKonsultasi Perawatan WhatsApp 24 Jam\nSertifikat Khitan Anak Berani",
                'is_active' => true,
            ],
            [
                'nama_paket' => 'Paket Lem Sealer Modern (No-Needle)',
                'metode' => 'Lem Bedah / Medical Glue',
                'harga' => 1600000,
                'badge' => 'Paling Nyaman & Estetik',
                'deskripsi' => 'Inovasi tercanggih menggunakan lem bedah jaringan (Dermabond / Histoacryl). Luka disatukan dengan perekat khusus tanpa jahitan dan tanpa alat menempel. Hasil sangat rapi, estetik, dan anak merasa nyaman.',
                'benefit' => "Celana Sunat Pelindung Premium (2 pcs)\nPaket Obat Premium Anti-Bengkak & Nyeri\nTidak Perlu Kontrol Lepas Alat\nSertifikat Khitan Eksklusif Berbingkai & Hadiah Khusus",
                'is_active' => true,
            ],
            [
                'nama_paket' => 'Paket Sunat Dewasa & Remaja',
                'metode' => 'Bipolar & Stapler Khusus',
                'harga' => 1850000,
                'badge' => 'Privasi Terjamin',
                'deskripsi' => 'Pelayanan khusus remaja usia >14 tahun dan dewasa dengan ruang tindakan tertutup berstandar tinggi. Ditangani langsung oleh dokter spesialis bedah untuk hasil simetris dan fungsional maksimal.',
                'benefit' => "Celana Khusus Sunat Dewasa\nPaket Obat Analgesik Khusus Pasca-Tindakan\nJadwal Kontrol Fleksibel Sesuai Jam Luang\nKonsultasi Privat dengan Dokter",
                'is_active' => true,
            ],
            [
                'nama_paket' => 'Paket Khusus',
                'metode' => 'Bayi, Perbaikan, Fimosis, Gemuk, atau Dewasa • Klinik / Home Care',
                'harga' => 1200000,
                'badge' => 'Khusus • Klinik / Home Care',
                'deskripsi' => 'Paket khusus dengan kategori dan tarif sesuai kebutuhan pasien. Tindakan tersedia di klinik atau melalui layanan Home Care.',
                'benefit' => "Bayi: Rp 1.200.000\nPerbaikan: Rp 1.500.000\nFimosis: Rp 1.700.000\nGemuk: Rp 1.700.000\nDewasa: Rp 2.000.000\nTersedia Home Care",
                'is_active' => true,
            ],
        ];

        foreach ($pakets as $p) {
            PaketSunat::updateOrCreate(['nama_paket' => $p['nama_paket']], $p);
        }
    }
}
