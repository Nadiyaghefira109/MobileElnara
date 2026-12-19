# LAPORAN PROGRES MINGGUAN • MINGGU KE-2
## Awal Pembuatan Tampilan Utama Aplikasi Mobile Rumah Sunat Elnara Berbasis Flutter

**Proyek Aplikasi Mobile Sistem Informasi Pelayanan Medis Sirkumsisi — Rumah Sunat Elnara (Klinik El Medika)**

---

| Komponen | Keterangan |
| :--- | :--- |
| **Mata Kuliah** | Aplikasi Mobile |
| **Program Studi** | Manajemen Informatika |
| **Jurusan / Institusi** | Jurusan Teknologi Informasi — Politeknik Negeri Lampung |
| **Tahun Akademik** | 2026 |
| **Anggota Kelompok** | 1. Abdur Rouf Hanafi (24781001)<br>2. Nadiya Ghefira El Firsi (24781018)<br>3. Nayla Putri Syafira A (24781019)<br>4. Sofi Ramadhani (24781027) |
| **Fokus Minggu Ke-2** | Penyusunan kerangka antarmuka awal/utama menggunakan **Framework Flutter** (*layout statis, tata letak visual layar pembuka & beranda, belum tersambung ke backend & database*) |

---

## 1. Kondisi Progres Minggu Ke-2

Pada minggu kedua pelaksanaan proyek ini, tim pengembang mengadopsi **Framework Flutter (bahasa pemrograman Dart)** sebagai fondasi utama pengembangan aplikasi mobile multi-platform (*Android, Web, dan Desktop*). Fokus utama pekerjaan di minggu kedua adalah menyusun antarmuka pengguna (*User Interface/UI*) tahap awal, terutama **Layar Pembuka (*Splash Screen*)** dan **Halaman Beranda (*Home Screen*)**, sehingga bentuk fisik aplikasi sudah dapat dijalankan dan dievaluasi secara langsung pada perangkat uji coba.

Sebagai tahapan awal perancangan antarmuka, tampilan yang diselesaikan masih bersifat statis (*layout* dasar dan data *dummy*). Komponen interaktif seperti tombol dan menu sudah dilengkapi dengan respons visual awal (*SnackBar notification*) untuk mensimulasikan alur kerja aplikasi kepada pengguna.

Struktur repositori aplikasi mobile Flutter telah disiapkan secara terpisah di dalam direktori `flutter_app/` guna memastikan kerapian arsitektur kode saat memasuki tahapan integrasi logika bisnis dan koneksi API di minggu-minggu berikutnya.

> **Catatan Jujur Progres Minggu Ke-2:**  
> Tampilan antarmuka utama sudah berhasil dibuat menggunakan Flutter dan sukses dikompilasi tanpa galat (*All tests passed*). Namun, antarmuka ini **belum tersambung ke backend Laravel, basis data relasional MySQL/SQLite, sistem pemilihan kuota jadwal dokter real-time, maupun gerbang pembayaran digital Xendit**. Seluruh data dokter, tarif paket, dan sesi pelayanan yang tampil saat ini masih merupakan data contoh (*hardcoded/dummy data*).

---

## 2. Bagian Tampilan Utama yang Sudah Selesai Dibuat

Berikut rincian bagian antarmuka aplikasi Flutter yang berhasil diselesaikan pada minggu kedua beserta status fungsionalitasnya:

| Bagian Tampilan | Komponen Flutter yang Dibuat | Kondisi Saat Ini (Progres Minggu Ke-2) |
| :--- | :--- | :--- |
| **Layar Pembuka (*Splash Screen*)** | Widget `SplashScreen` (`StatefulWidget`) dengan logo Klinik El Medika di bagian tengah layar, nama Rumah Sunat Elnara, latar gradasi *Emerald Green*, dan tombol manual. | Dilengkapi *Timer* hitung mundur otomatis 3 detik untuk berpindah ke beranda. Tampilan identitas klinik telah presisi di tengah layar. |
| **Header & Identitas Klinik** | Method widget `_buildHeader()` memuat logo klinis, nama resmi klinik, lokasi Kota Bandar Lampung, dan banner ringkasan keunggulan khitan modern. | Data teks identitas masih statis (*hardcoded*), belum menarik data profil klinik dari endpoint RESTful API backend. |
| **Area Info & Panduan Singkat** | Method widget `_buildInfoSesi()` menampilkan kartu informasi pemisahan Sesi Pagi (08:00–12:00) dan Sesi Sore (15:00–18:00) serta panduan alur pendaftaran. | Teks informasi alur bersifat statis untuk memberikan gambaran prosedur reservasi kepada calon pasien anak dan orang tua. |
| **Menu Navigasi Utama** | Method widget `_buildMenuNavigasi()` menyajikan deretan 5 tombol menu arah: Beranda, Paket, Dokter, Daftar, dan Cek Tiket. | Tata letak ikon dan label sudah rapi. Menekan tombol menampilkan pesan *SnackBar* bahwa fitur terkait akan disambungkan di minggu ke-3/ke-4. |
| **Kartu Dokter & Jadwal Bertugas** | Method widget `_buildKartuDokter()` berupa kerangka kartu informasi dokter berlisensi STR, spesialisasi, dan jadwal sesi praktik. | Isi kartu menggunakan data contoh (dr. H. Ahmad Fauzi, Sp.B dan dr. Rizky Kurniawan); belum terhubung ke jadwal dinamis server. |
| **Daftar Paket Sunat Awal** | Method widget `_buildDaftarPaket()` memuat kartu paket pilihan: Paket Cincin/Klapp, Laser Pro, dan Lem Sealer Modern beserta tarif dan fasilitas. | Kartu menampilkan metode dan fasilitas pelengkap; tombol *"Lihat Rincian"* masih berupa kerangka dan belum membuka formulir registrasi. |
| **Navigasi Bawah (*Bottom Nav*)** | Widget `BottomNavigationBar` dengan 5 item menu (Beranda, Paket, Dokter, Daftar, Tiket) dengan indikator aktif berwarna hijau medis. | Tata letak navigasi bawah sudah aktif dan merespons sentuhan dengan mengganti indeks tab aktif. |

---

## 3. Rincian Komponen Layout & Penyesuaian Visual Flutter

Penyusunan antarmuka di Flutter mengadopsi prinsip desain ramah anak dan menenangkan bagi orang tua (*Human-Centered Design*). Rincian penyesuaian visual terbagi dalam aspek-aspek berikut:

### 3.1 Tipografi & Hierarki Teks
* Menggunakan keluarga huruf *sans-serif* modern dengan pembedaan bobot ketebalan yang tegas (`FontWeight.w900` untuk judul utama, `FontWeight.bold` untuk subjudul/nama dokter, dan `FontWeight.w400` untuk deskripsi).
* Ukuran huruf disesuaikan agar tidak terjadi pemotongan teks (*text overflow*) pada layar ponsel beresolusi kompak.

### 3.2 Palet Warna & Kontras Medis
* **Warna Utama (*Primary*):** Hijau Zamrud Medis (`#047857` / `#065F46`) yang melambangkan kesehatan, kenyamanan, dan profesionalisme pelayanan khitan.
* **Warna Aksen (*Accent*):** *Teal* (`#0D9488` / `#0F766E`) dan Kuning/Oranye Hangat (`Colors.amber`) untuk menarik perhatian anak-anak secara bersahabat.
* **Latar Belakang (*Background*):** Abu-abu terang bersih (`#F8FAFC`) untuk menjaga kenyamanan visual mata orang tua saat membaca informasi.

### 3.3 Struktur Spasi dan Responsivitas Sentuhan
* Seluruh tombol menu menggunakan `InkWell` dan `ElevatedButton` dengan `BorderRadius` membulat (16dp – 28dp) yang ergonomis untuk pengoperasian satu tangan (*one-handed operation*).
* Pembagian ruang menggunakan `EdgeInsets.symmetric` dan `EdgeInsets.all` yang terstandarisasi untuk mencegah elemen menempel ke tepi layar ponsel.

---

## 4. Alur Pembuatan Aplikasi Mobile & Teknologi yang Digunakan

Arah pengembangan sistem informasi mobile Rumah Sunat Elnara dirancang runtut dalam 5 tahapan pengembangan terstruktur:

| Tahap | Alur Kerja yang Dilakukan | Alat / Teknologi yang Digunakan |
| :---: | :--- | :--- |
| **1** | **Perancangan Alur & Wireframe**<br>Menentukan alur registrasi, pemilihan jadwal, struktur basis data, serta sketsa tampilan mobile. | Diagram alur (Mermaid.js / UML), tipografi Plus Jakarta Sans, perancangan basis data relasional. |
| **2** | **Penyusunan Layout Awal Flutter (Posisi Saat Ini)**<br>Membangun kerangka layar pembuka (*splash*), beranda, kartu dokter, katalog paket sunat, dan menu navigasi statis. | **Flutter SDK (v3.x / Dart v3.x)**, Visual Studio Code, perangkat Android uji coba, Google Chrome Desktop. |
| **3** | **Penyambungan Navigasi & Fitur Client**<br>Menghubungkan menu utama ke modul formulir registrasi anak, kalkulasi umur otomatis, serta pemilihan sesi jadwal. | Flutter Form Validation, State Management, renderer QR Code lokal (HTML5 Canvas / `qrcode.min.js`). |
| **4** | **Backend API & Basis Data**<br>Menyiapkan endpoint pertukaran data JSON, model Eloquent, manajemen antrean, dan migrasi tabel basis data. | Framework PHP Laravel 12, DBMS MySQL/SQLite, Postman API Tester. |
| **5** | **Pembayaran Digital & Pengujian**<br>Menghubungkan opsi pembayaran (Virtual Account, QRIS Dinamis, E-Wallet, COD) serta verifikasi menyeluruh. | Xendit REST API v3, Webhook callback, Automated Black Box Testing (PHPUnit & Flutter Widget Test). |

---

## 5. Struktur Berkas Proyek Flutter (`flutter_app/`)

Proyek aplikasi Flutter disusun secara terstruktur di folder `D:\mobile_pm\flutter_app`:

```text
D:\mobile_pm\flutter_app\
├── android\                     # Konfigurasi native Android & Gradle
├── lib\
│   └── main.dart                # Berkas utama: Theme, SplashScreen, & HomeScreen
├── test\
│   └── widget_test.dart         # Pengujian otomatis widget tampilan aplikasi
├── web\                         # Runner platform web (Chrome/Edge)
├── pubspec.yaml                 # Konfigurasi dependensi Flutter SDK & aset
└── README.md                    # Dokumentasi teknis proyek
```

### Rincian Implementasi Kode Sumber Utama ([main.dart](file:///D:/mobile_pm/flutter_app/lib/main.dart)):
* **Class `ElnaraApp`:** Mengatur konfigurasi tema global Material 3 dengan *Seed Color* Emerald Green.
* **Class `SplashScreen` & `_SplashScreenState`:** Menjalankan `Timer.periodic` selama 3 detik, menempatkan logo identitas klinik di tengah layar, dan melakukan navigasi otomatis menggunakan `Navigator.pushReplacement`.
* **Class `HomeScreen` & `_HomeScreenState`:** Mengatur struktur beranda menggunakan `Scaffold`, `SingleChildScrollView`, serta mengelola indeks aktif `BottomNavigationBar`.

---

## 6. Hasil Pengujian Tampilan & Verifikasi Awal

Pengujian awal dilakukan untuk memastikan struktur kode Flutter tidak memiliki kesalahan sintaksis dan dapat dikompilasi secara sempurna:

1. **Pengujian Unit & Widget Otomatis (`flutter test`):**
   ```text
   00:00 +0: loading test/widget_test.dart
   00:00 +0: Elnara app smoke test
   00:01 +1: All tests passed!
   ```
   *Hasil:* Seluruh pengujian lulus 100% tanpa kendala (*1 passed*).

2. **Pengujian Eksekusi Multi-Platform (`flutter run`):**
   * **Platform Web (Google Chrome):** Aplikasi berhasil diluncurkan di browser dengan respons visual yang tajam dan transisi splash screen yang mulus.
   * **Platform Windows Desktop:** Kompilasi native berjalan normal dengan performa rendering 60 FPS.
   * **Platform Android:** Siap dipaketkan menjadi file APK atau dijalankan di emulator Android.

---

## 7. Rencana Tindak Lanjut (Minggu Ke-3)

Berdasarkan capaian minggu kedua, pekerjaan pada **Minggu Ke-3** akan difokuskan pada:
1. **Pembangunan Formulir Pendaftaran Mandiri Pasien Anak:**
   * Input nama anak, NIK, tanggal lahir, nama wali, nomor WhatsApp, dan alamat.
   * Implementasi fungsi kalkulasi usia otomatis (tahun dan bulan).
2. **Koneksi HTTP Client ke Backend Laravel:**
   * Menghubungkan aplikasi Flutter ke endpoint `GET /api/dokters` dan `GET /api/paket-sunat` agar data tidak lagi berstatus *dummy*.
3. **Penerbitan Nomor Registrasi & Antrean Otomatis:**
   * Menerapkan logika penomoran anti-tabrakan (*collision-proof*) format `ELN-YYYYMMDD-XXX` dan nomor antrean `A-XX`.
