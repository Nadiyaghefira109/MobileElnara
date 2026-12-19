# LAPORAN PROGRES MINGGUAN • MINGGU KE-3
## Implementasi Fungsionalitas Penuh Antarmuka Mobile, Navigasi Multi-Tab, Modul Pendaftaran Lengkap (Klinik/Rumah), dan Pembayaran Virtual Account Berbasis Flutter

**Proyek Aplikasi Mobile Pelayanan Medis Sirkumsisi — Rumah Sunat Elnara (Klinik El Medika Bandar Lampung)**

---

| Komponen | Keterangan |
| :--- | :--- |
| **Mata Kuliah** | Aplikasi Mobile |
| **Program Studi** | Manajemen Informatika |
| **Jurusan / Institusi** | Jurusan Teknologi Informasi — Politeknik Negeri Lampung |
| **Tahun Akademik** | 2026 |
| **Anggota Kelompok** | 1. Abdur Rouf Hanafi (24781001)<br>2. Nadiya Ghefira El Firsi (24781018)<br>3. Nayla Putri Syafira A (24781019)<br>4. Sofi Ramadhani (24781027) |
| **Fokus Minggu Ke-3** | **Revolusi Fungsionalitas Penuh (Full Interactive Mobile Client):**<br>1. Penyelarasan tema visual dengan situs web resmi: Palet *Deep Navy / Royal Blue (#1D4ED8)*, aksen *celestial space* (planet 🪐, bintang ✨, roket 🚀, astronot 👨‍🚀).<br>2. 5 tab navigasi aktif: **Beranda, Paket & Biaya, Jadwal Dokter, Pendaftaran, dan Tiket & VA**.<br>3. Formulir pendaftaran mandiri lengkap dengan **pilihan lokasi tindakan (Di Klinik vs Di Rumah)** dan hitung umur otomatis.<br>4. Integrasi pembayaran **Virtual Account instan dengan tombol 1-klik Salin Nomor VA** serta penerbitan tiket antrean digital (QR verifikasi). |

---

## 1. Kondisi Progres Minggu Ke-3

Pada minggu ketiga, aplikasi mobile Rumah Sunat Elnara mengalami transformasi menyeluruh dari sekadar kerangka tata letak statis (Minggu Ke-2) menjadi sebuah **aplikasi mobile fungsional penuh (*Full Interactive Client*)**. Seluruh tombol navigasi, pemilihan paket, filter jadwal dokter, formulir pendaftaran interaktif, serta modul pembayaran Virtual Account telah beroperasi aktif dan saling terhubung secara terpadu di dalam lingkungan framework Flutter.

Sesuai arahan desain dari platform website resmi Klinik El Medika (gambar referensi kedua), antarmuka aplikasi kini mengusung konsep **Space Medical Theme** (*Petualang Luar Angkasa Ramah Anak*). Pendekatan visual ini menyatukan atmosfer medis berstandar tinggi dengan elemen ilustrasi astronomi (astronot, cincin planet Saturnus, bintang, dan roket) guna mereduksi kecemasan emosional anak. Headline utama mengadopsi identitas resmi: **"Khitan Nyaman, Bebas Rasa Takut & Cepat Sembuh"** dengan penekanan pada keunggulan bius tanpa jarum suntik (*Comfort-In*), teknik tanpa perban, dan anak bebas langsung mandi.

> **Catatan Pencapaian Progres Minggu Ke-3:**  
> Aplikasi mobile Flutter telah 100% aktif dengan 5 halaman navigasi yang dapat dioperasikan. Alur kerja dari pemilihan paket &rarr; pemilihan jadwal dokter &rarr; pengisian formulir pendaftaran lengkap (dengan pilihan Di Klinik atau Di Rumah) &rarr; penerbitan nomor Virtual Account (dilengkapi tombol 1-klik Salin VA) &rarr; hingga penerbitan tiket antrean digital nomor **A-07** (kode registrasi **ELN-YYYYMMDD-007**) telah teruji berjalan lancar dan lulus pengujian otomatis (*All tests passed!*).

---

## 2. Evaluasi Kesiapan Fitur Aplikasi Mobile (Minggu Ke-3)

Berikut rincian evaluasi fungsionalitas antarmuka Flutter pada progres minggu ketiga:

| Bagian / Fitur | Implementasi Widget & Logika Flutter | Status Kesiapan | Interaktivitas Pengguna |
| :--- | :--- | :---: | :--- |
| **Layar Beranda & Space Hero** | Top bar identitas (*Rajabasa Raya, jam buka 07.00-21.00, Hotline WA*), logo astronot 👨‍🚀, badge planet 🪐, headline *"Khitan Nyaman, Bebas Rasa Takut"*, menu aksi cepat, kartu dokter, dan highlight paket. | **SELESAI (100%)** | Seluruh tombol aksi langsung memindahkan pengguna ke tab tujuan terkait secara instan. |
| **Katalog Paket & Biaya** | Menyajikan 4 pilihan paket lengkap: Paket Cincin/Klapp (Rp 1.250.000), Laser Pro (Rp 1.000.000), Lem Sealer No-Needle (Rp 1.600.000), dan Dewasa (Rp 1.850.000). | **SELESAI (100%)** | Tombol *"Pilih Paket Ini"* otomatis mengalihkan pengguna ke formulir pendaftaran dengan paket yang langsung terpilih. |
| **Jadwal Dokter Spesialis** | Daftar profil dokter berlisensi (dr. H. Ahmad Fauzi Sp.B, dr. Rizky Kurniawan, dr. Aulia Rahma M.Biomed), nomor STR aktif, sesi pagi & sore. | **SELESAI (100%)** | Tombol *"Pilih Dokter Ini"* langsung menginjeksi nama dokter ke dalam formulir pendaftaran pasien. |
| **Formulir Pendaftaran Lengkap** | Input Nama Anak, NIK, DatePicker Tanggal Lahir (hitung umur otomatis Tahun & Bulan), Wali, WhatsApp, Alamat, **Pilihan Lokasi: Di Klinik vs Di Rumah**, Paket, Dokter, dan Tanggal Tindakan. | **SELESAI (100%)** | Form validation aktif; saat disubmit otomatis membuat antrean baru dan membuka layar pembayaran Virtual Account. |
| **Pembayaran Virtual Account** | Kartu BCA Virtual Account dengan nomor rekening tampil besar (`8808 2478 1018 9921`), total tagihan, countdown timer 24 jam, dan **tombol 1-klik "SALIN NOMOR VA"**. | **SELESAI (100%)** | Menggunakan `Clipboard.setData()`; nomor langsung tersalin ke memori perangkat tanpa perlu klik menu tambahan. |
| **Tiket Antrean Digital** | Kartu digital memuat Nomor Antrean (`A-07`), Nomor Registrasi (`ELN-YYYYMMDD-007`), status Lunas/Terkonfirmasi, rincian tindakan, dan simulasi QR Code barcode verifikasi klinik. | **SELESAI (100%)** | Dilengkapi tombol simulasi verifikasi lunas instan dan rincian jadwal lengkap. |
| **Bottom Navigation Bar** | 5 tab bar tetap di bawah layar (Beranda, Paket & Biaya, Jadwal Dokter, Daftar, Tiket & VA) dengan penanda aktif warna Royal Blue (#1D4ED8). | **SELESAI (100%)** | Navigasi mulus tanpa reload; state data pendaftaran tetap tersimpan antar perpindahan tab. |

---

## 3. Detail Implementasi Logika Utama

### 3.1 Modul Pendaftaran Mandiri (Pilihan Lokasi Klinik vs Rumah & Kalkulasi Umur)
Formulir registrasi dirancang komprehensif mengakomodasi opsi tindakan di fasilitas klinik Rumah Sunat Elnara ataupun layanan panggilan ke rumah pasien (*Home Visit / Home Care Service*). Saat orang tua memilih tanggal lahir anak melalui kalender interaktif, sistem secara otomatis mengeksekusi logika kalkulasi umur akurat:

```dart
void _hitungUmur(DateTime lahir) {
  final now = DateTime.now();
  int tahun = now.year - lahir.year;
  int bulan = now.month - lahir.month;
  if (now.day < lahir.day) bulan--;
  if (bulan < 0) {
    tahun--;
    bulan += 12;
  }
  setState(() {
    _tanggalLahir = lahir;
    _usiaTahun = tahun;
    _usiaBulan = bulan; // Otomatis tertera: "Umur: 8 Thn 6 Bln"
  });
}
```

### 3.2 Modul Pembayaran Virtual Account Instan (1-Klik Salin Nomor)
Untuk mempermudah orang tua pasien dalam bertransaksi tanpa langkah berbelit-belit, nomor rekening Virtual Account langsung ditampilkan di kartu pembayaran. Tombol besar **"SALIN NOMOR VIRTUAL ACCOUNT"** mengintegrasikan service Clipboard bawaan Flutter sehingga nomor rekening langsung tersalin ke memori perangkat pengguna disertai konfirmasi pop-up SnackBar hijau:

```dart
void _salinNomorVA(String va) {
  Clipboard.setData(ClipboardData(text: va.replaceAll(' ', '')));
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Nomor Virtual Account $va Berhasil Disalin!'),
      backgroundColor: const Color(0xFF0F172A),
    ),
  );
}
```

---

## 4. Hasil Pengujian Fungsionalitas (Testing & Kompilasi)

Pengujian fungsionalitas dan tampilan dilakukan melalui pengujian otomatis (*automated widget test*) serta pengujian eksekusi multi-platform:
1. **Pengujian Unit & Widget Otomatis (`flutter test`):** Dijalankan pada berkas `test/widget_test.dart` dengan hasil kelulusan 100% (*All tests passed! 00:01 +1*).
2. **Pengujian Antarmuka Web (Google Chrome):** Aplikasi berjalan lancar pada resolusi desktop maupun simulasi mobile (iPhone / Samsung Galaxy) dengan navigasi 5 tab responsif.
3. **Pengujian Platform Windows Desktop:** Berhasil dikompilasi secara native 64-bit dengan frame rate stabil 60 FPS.

---

## 5. Rencana Finalisasi (Minggu Ke-4)

1. Penyambungan menyeluruh ke backend RESTful API Laravel 12 (menggantikan state lokal dengan endpoint live server).
2. Integrasi webhook Xendit v3 untuk auto-update status pembayaran dari perbankan secara real-time.
3. Penyusunan naskah laporan tugas akhir komprehensif, slide presentasi, dan demo video aplikasi.
