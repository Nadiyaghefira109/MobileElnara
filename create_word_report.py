import docx
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

def set_cell_background(cell, fill_hex):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
    tcPr.append(shd)

def set_cell_margins(cell, top=120, bottom=120, left=150, right=150):
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = parse_xml(
        f'<w:tcMar {nsdecls("w")}>'
        f'<w:top w:w="{top}" w:type="dxa"/>'
        f'<w:bottom w:w="{bottom}" w:type="dxa"/>'
        f'<w:left w:w="{left}" w:type="dxa"/>'
        f'<w:right w:w="{right}" w:type="dxa"/>'
        f'</w:tcMar>'
    )
    tcPr.append(tcMar)

def set_table_borders(table, color="D1D5DB", sz="4", val="single"):
    tblPr = table._tbl.tblPr
    borders = parse_xml(
        f'<w:tblBorders {nsdecls("w")}>'
        f'<w:top w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'<w:left w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'<w:bottom w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'<w:right w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'<w:insideH w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'<w:insideV w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'</w:tblBorders>'
    )
    tblPr.append(borders)

def create_report():
    doc = Document()

    # Margin 1 inch (2.54 cm)
    for section in doc.sections:
        section.top_margin = Inches(1)
        section.bottom_margin = Inches(1)
        section.left_margin = Inches(1)
        section.right_margin = Inches(1)

    primary_color = RGBColor(4, 120, 87)    # Emerald 700 (#047857)
    dark_color = RGBColor(15, 23, 42)       # Slate 900
    gray_color = RGBColor(100, 116, 139)    # Slate 500

    # =========================================================================
    # HEADER / JUDUL UTAMA
    # =========================================================================
    p_badge = doc.add_paragraph()
    p_badge.paragraph_format.space_after = Pt(2)
    p_badge.paragraph_format.space_before = Pt(0)
    run_badge = p_badge.add_run("LAPORAN PROGRES MINGGUAN • MINGGU KE-2")
    run_badge.font.name = "Arial"
    run_badge.font.size = Pt(10)
    run_badge.font.bold = True
    run_badge.font.color.rgb = primary_color

    p_title = doc.add_paragraph()
    p_title.paragraph_format.space_after = Pt(4)
    p_title.paragraph_format.space_before = Pt(0)
    run_title = p_title.add_run("Awal Pembuatan Tampilan Utama Aplikasi Mobile Rumah Sunat Elnara Berbasis Flutter")
    run_title.font.name = "Arial"
    run_title.font.size = Pt(17)
    run_title.font.bold = True
    run_title.font.color.rgb = dark_color

    p_sub = doc.add_paragraph()
    p_sub.paragraph_format.space_after = Pt(14)
    run_sub = p_sub.add_run("Proyek Aplikasi Mobile Sistem Informasi Pelayanan Medis Sirkumsisi — Rumah Sunat Elnara (Klinik El Medika)")
    run_sub.font.name = "Arial"
    run_sub.font.size = Pt(11)
    run_sub.font.italic = True
    run_sub.font.color.rgb = gray_color

    # Garis pemisah
    p_line = doc.add_paragraph()
    p_line.paragraph_format.space_after = Pt(14)
    r_line = p_line.add_run("―" * 55)
    r_line.font.color.rgb = primary_color
    r_line.font.size = Pt(10)

    # =========================================================================
    # TABEL IDENTITAS MATA KULIAH & KELOMPOK
    # =========================================================================
    id_data = [
        ("Mata Kuliah", "Aplikasi Mobile"),
        ("Program Studi", "Manajemen Informatika"),
        ("Jurusan / Institusi", "Jurusan Teknologi Informasi — Politeknik Negeri Lampung"),
        ("Tahun Akademik", "2026"),
        ("Anggota Kelompok", "1. Abdur Rouf Hanafi (24781001)\n2. Nadiya Ghefira El Firsi (24781018)\n3. Nayla Putri Syafira A (24781019)\n4. Sofi Ramadhani (24781027)"),
        ("Fokus Minggu Ke-2", "Penyusunan kerangka antarmuka awal/utama menggunakan Framework Flutter (layout statis, tata letak visual layar pembuka & beranda, belum tersambung ke backend & database)")
    ]

    t_id = doc.add_table(rows=len(id_data), cols=2)
    t_id.alignment = WD_TABLE_ALIGNMENT.CENTER
    set_table_borders(t_id, color="E2E8F0")

    col_widths = [Inches(2.0), Inches(4.5)]
    for i, (label, val) in enumerate(id_data):
        row = t_id.rows[i]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width = col_widths[0]
        c1.width = col_widths[1]
        set_cell_background(c0, "F1F5F9")
        set_cell_background(c1, "FFFFFF")
        set_cell_margins(c0, top=100, bottom=100, left=140, right=140)
        set_cell_margins(c1, top=100, bottom=100, left=140, right=140)

        p0 = c0.paragraphs[0]
        p0.paragraph_format.space_after = Pt(0)
        r0 = p0.add_run(label)
        r0.font.name = "Arial"
        r0.font.size = Pt(9.5)
        r0.font.bold = True
        r0.font.color.rgb = dark_color

        p1 = c1.paragraphs[0]
        p1.paragraph_format.space_after = Pt(0)
        r1 = p1.add_run(val)
        r1.font.name = "Arial"
        r1.font.size = Pt(9.5)
        r1.font.color.rgb = dark_color

    doc.add_paragraph().paragraph_format.space_after = Pt(8)

    # Helper function for Section Headings
    def add_heading(text):
        h = doc.add_paragraph()
        h.paragraph_format.space_before = Pt(14)
        h.paragraph_format.space_after = Pt(6)
        r = h.add_run(text)
        r.font.name = "Arial"
        r.font.size = Pt(13)
        r.font.bold = True
        r.font.color.rgb = primary_color
        return h

    def add_subheading(text):
        h = doc.add_paragraph()
        h.paragraph_format.space_before = Pt(10)
        h.paragraph_format.space_after = Pt(4)
        r = h.add_run(text)
        r.font.name = "Arial"
        r.font.size = Pt(11)
        r.font.bold = True
        r.font.color.rgb = dark_color
        return h

    # =========================================================================
    # 1. KONDISI PROGRES MINGGU KE-2
    # =========================================================================
    add_heading("1. Kondisi Progres Minggu Ke-2")

    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.line_spacing = 1.15
    p.add_run(
        "Pada minggu kedua pelaksanaan proyek ini, tim pengembang mengadopsi Framework Flutter (bahasa pemrograman Dart) "
        "sebagai fondasi utama pengembangan aplikasi mobile multi-platform (Android, Web, dan Desktop). Fokus utama pekerjaan "
        "di minggu kedua adalah menyusun antarmuka pengguna (User Interface/UI) tahap awal, terutama Layar Pembuka (Splash Screen) "
        "dan Halaman Beranda (Home Screen), sehingga bentuk fisik aplikasi sudah dapat dijalankan dan dievaluasi secara langsung pada perangkat uji coba."
    )

    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(8)
    p.paragraph_format.line_spacing = 1.15
    p.add_run(
        "Sebagai tahapan awal perancangan antarmuka, tampilan yang diselesaikan masih bersifat statis (layout dasar dan data dummy). "
        "Komponen interaktif seperti tombol dan menu sudah dilengkapi dengan respons visual awal (SnackBar notification) untuk "
        "mensimulasikan alur kerja aplikasi kepada pengguna. Repositori kode Flutter telah disiapkan secara mandiri di dalam direktori "
        "flutter_app/ guna memisahkan presentation layer mobile dengan arsitektur RESTful API backend."
    )

    # Callout Box: Catatan Jujur Progres
    tbl_callout = doc.add_table(rows=1, cols=1)
    tbl_callout.alignment = WD_TABLE_ALIGNMENT.CENTER
    c = tbl_callout.rows[0].cells[0]
    c.width = Inches(6.5)
    set_cell_background(c, "ECFDF5")
    set_cell_margins(c, top=140, bottom=140, left=180, right=180)
    # border emerald on left
    tcPr = c._tc.get_or_add_tcPr()
    borders = parse_xml(
        f'<w:tcBorders {nsdecls("w")}>'
        f'<w:left w:val="single" w:sz="24" w:space="0" w:color="047857"/>'
        f'<w:top w:val="none"/>'
        f'<w:right w:val="none"/>'
        f'<w:bottom w:val="none"/>'
        f'</w:tcBorders>'
    )
    tcPr.append(borders)

    pc = c.paragraphs[0]
    pc.paragraph_format.space_after = Pt(0)
    rc_title = pc.add_run("Catatan Jujur Progres Minggu Ke-2:\n")
    rc_title.font.name = "Arial"
    rc_title.font.bold = True
    rc_title.font.size = Pt(10)
    rc_title.font.color.rgb = primary_color

    rc_body = pc.add_run(
        "Tampilan antarmuka utama sudah berhasil dibuat menggunakan Flutter dan sukses dikompilasi tanpa galat (All tests passed). "
        "Namun, antarmuka ini belum tersambung ke backend Laravel, basis data relasional MySQL/SQLite, sistem pemilihan kuota jadwal dokter "
        "real-time, maupun gerbang pembayaran digital Xendit. Seluruh data dokter, tarif paket, dan sesi pelayanan yang tampil saat ini "
        "masih merupakan data contoh (hardcoded/dummy data)."
    )
    rc_body.font.name = "Arial"
    rc_body.font.size = Pt(9.5)
    rc_body.font.color.rgb = dark_color

    doc.add_paragraph().paragraph_format.space_after = Pt(8)

    # =========================================================================
    # 2. BAGIAN TAMPILAN UTAMA YANG SUDAH SELESAI DIBUAT
    # =========================================================================
    add_heading("2. Bagian Tampilan Utama yang Sudah Selesai Dibuat")

    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(8)
    p.add_run("Berikut rincian bagian antarmuka aplikasi Flutter yang berhasil diselesaikan pada minggu kedua beserta status fungsionalitasnya:")

    tampilan_headers = ["Bagian Tampilan", "Komponen Flutter yang Dibuat", "Kondisi Saat Ini (Progres Minggu Ke-2)"]
    tampilan_rows = [
        ("Layar Pembuka\n(Splash Screen)",
         "Widget SplashScreen (StatefulWidget) dengan logo Klinik El Medika di bagian tengah layar, nama Rumah Sunat Elnara, latar gradasi Emerald Green, dan tombol manual.",
         "Dilengkapi Timer hitung mundur otomatis 3 detik untuk berpindah ke beranda. Tampilan identitas klinik telah presisi di tengah layar."),

        ("Header & Identitas\nKlinik",
         "Method widget _buildHeader() memuat logo klinis, nama resmi klinik, lokasi Kota Bandar Lampung, dan banner ringkasan keunggulan khitan modern.",
         "Data teks identitas masih statis (hardcoded), belum menarik data profil klinik dari endpoint RESTful API backend."),

        ("Area Info &\nPanduan Singkat",
         "Method widget _buildInfoSesi() menampilkan kartu informasi pemisahan Sesi Pagi (08:00–12:00) dan Sesi Sore (15:00–18:00) serta panduan alur pendaftaran.",
         "Teks informasi alur bersifat statis untuk memberikan gambaran prosedur reservasi kepada calon pasien anak dan orang tua."),

        ("Menu Navigasi\nUtama",
         "Method widget _buildMenuNavigasi() menyajikan deretan 5 tombol menu arah: Beranda, Paket, Dokter, Daftar, dan Cek Tiket.",
         "Tata letak ikon dan label sudah rapi. Menekan tombol menampilkan pesan SnackBar bahwa fitur terkait akan disambungkan di minggu ke-3/ke-4."),

        ("Kartu Dokter &\nJadwal Bertugas",
         "Method widget _buildKartuDokter() berupa kerangka kartu informasi dokter berlisensi STR, spesialisasi, dan jadwal sesi praktik.",
         "Isi kartu menggunakan data contoh (dr. H. Ahmad Fauzi, Sp.B dan dr. Rizky Kurniawan); belum terhubung ke jadwal dinamis server."),

        ("Daftar Paket\nSunat Awal",
         "Method widget _buildDaftarPaket() memuat kartu paket pilihan: Paket Cincin/Klapp, Laser Pro, dan Lem Sealer Modern beserta tarif dan fasilitas.",
         "Kartu menampilkan metode dan fasilitas pelengkap; tombol 'Lihat Rincian' masih berupa kerangka dan belum membuka formulir registrasi."),

        ("Navigasi Bawah\n(Bottom Nav)",
         "Widget BottomNavigationBar dengan 5 item menu (Beranda, Paket, Dokter, Daftar, Tiket) dengan indikator aktif berwarna hijau medis.",
         "Tata letak navigasi bawah sudah aktif dan merespons sentuhan dengan mengganti indeks tab aktif.")
    ]

    t_tampilan = doc.add_table(rows=len(tampilan_rows) + 1, cols=3)
    t_tampilan.alignment = WD_TABLE_ALIGNMENT.CENTER
    set_table_borders(t_tampilan, color="D1D5DB")

    col_w = [Inches(1.5), Inches(2.5), Inches(2.5)]
    # Header row
    for j, h_text in enumerate(tampilan_headers):
        cell = t_tampilan.rows[0].cells[j]
        cell.width = col_w[j]
        set_cell_background(cell, "047857")
        set_cell_margins(cell, top=120, bottom=120, left=120, right=120)
        p = cell.paragraphs[0]
        p.paragraph_format.space_after = Pt(0)
        r = p.add_run(h_text)
        r.font.name = "Arial"
        r.font.bold = True
        r.font.size = Pt(9.5)
        r.font.color.rgb = RGBColor(255, 255, 255)

    # Data rows
    for i, row_data in enumerate(tampilan_rows):
        row = t_tampilan.rows[i + 1]
        bg = "FFFFFF" if i % 2 == 0 else "F8FAFC"
        for j, val in enumerate(row_data):
            cell = row.cells[j]
            cell.width = col_w[j]
            set_cell_background(cell, bg)
            set_cell_margins(cell, top=100, bottom=100, left=120, right=120)
            p = cell.paragraphs[0]
            p.paragraph_format.space_after = Pt(0)
            r = p.add_run(val)
            r.font.name = "Arial"
            r.font.size = Pt(9)
            if j == 0:
                r.font.bold = True
            r.font.color.rgb = dark_color

    doc.add_paragraph().paragraph_format.space_after = Pt(8)

    # =========================================================================
    # 3. RINCIAN KOMPONEN LAYOUT & PENYESUAIAN VISUAL FLUTTER
    # =========================================================================
    add_heading("3. Rincian Komponen Layout & Penyesuaian Visual Flutter")

    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.line_spacing = 1.15
    p.add_run(
        "Penyusunan antarmuka di Flutter mengadopsi prinsip desain ramah anak dan menenangkan bagi orang tua (Human-Centered Design). "
        "Berikut pembagian pekerjaan visual yang diterapkan dalam pohon widget (widget tree):"
    )

    add_subheading("3.1 Tipografi & Hierarki Teks")
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.line_spacing = 1.15
    p.add_run(
        "• Menggunakan tipografi sans-serif modern dengan pembagian hierarki ukuran:\n"
        "  - Judul Utama (App Title): 24sp (FontWeight.w900) dengan letterSpacing 0.5\n"
        "  - Subjudul / Nama Dokter: 13-14sp (FontWeight.bold)\n"
        "  - Keterangan Deskripsi / Fasilitas: 10.5-11sp (FontWeight.normal)\n"
        "• Seluruh teks judul dan deskripsi dibungkus dalam widget Expanded atau diberi batasan height agar tidak terjadi text overflow."
    )

    add_subheading("3.2 Palet Warna & Kontras Medis")
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.line_spacing = 1.15
    p.add_run(
        "• Warna Utama (Primary): Emerald Green (#047857 & #065F46) yang menghadirkan atmosfer medis modern, bersih, dan profesional.\n"
        "• Warna Aksen (Secondary): Teal (#0D9488) dan Kuning Hangat (Colors.amber) untuk banner keunggulan ramah anak.\n"
        "• Latar Belakang (Scaffold): Abu-abu lembut (#F8FAFC) yang memberikan kontras nyaman terhadap kartu putih (#FFFFFF) dan garis tepi halus (#E2E8F0)."
    )

    add_subheading("3.3 Struktur Spasi dan Responsivitas Sentuhan")
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(8)
    p.paragraph_format.line_spacing = 1.15
    p.add_run(
        "• Tombol menu arah dibungkus dengan widget InkWell dan BorderRadius 16dp untuk kenyamanan sentuhan jari (touch target minimum 48x48dp).\n"
        "• Padding horizontal dan vertikal menggunakan standar EdgeInsets.all(16.0) dan spasi antar-seksi SizedBox(height: 20-24)."
    )

    # =========================================================================
    # 4. ALUR PEMBUATAN APLIKASI MOBILE & TEKNOLOGI
    # =========================================================================
    add_heading("4. Alur Pembuatan Aplikasi Mobile & Teknologi yang Digunakan")

    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(8)
    p.add_run("Agar arah pengerjaan aplikasi mobile ini terstruktur hingga selesai, berikut 5 tahapan alur pengembangan yang diterapkan:")

    flow_headers = ["Tahap", "Alur Kerja yang Dilakukan", "Teknologi / Tools yang Digunakan"]
    flow_rows = [
        ("1. Perancangan Alur & Wireframe",
         "Menentukan alur registrasi pasien, jadwal tindakan, arsitektur basis data, serta menyusun sketsa tata letak layar aplikasi.",
         "Diagram alur (Mermaid.js / UML), tipografi Plus Jakarta Sans, perancangan ERD."),

        ("2. Penyusunan Layout Awal Flutter (Posisi Saat Ini)",
         "Membangun kerangka layar pembuka (splash), beranda, kartu dokter, katalog paket sunat, dan menu navigasi statis.",
         "Flutter SDK (v3.x / Dart v3.x), Visual Studio Code, perangkat Android uji coba, Google Chrome Desktop."),

        ("3. Penyambungan Navigasi & Fitur Client",
         "Menghubungkan menu ke form pendaftaran anak, kalkulasi umur otomatis, serta pemilihan sesi jadwal (Pagi/Sore).",
         "Flutter Form Validation, State Management, renderer QR Code lokal (HTML5 Canvas / qrcode.min.js)."),

        ("4. Backend API & Basis Data",
         "Menyusun struktur tabel data pasien, paket sunat, dokter, transaksi, dan membuat endpoint komunikasi data JSON.",
         "Framework PHP Laravel 12, DBMS MySQL/SQLite, Postman API Client."),

        ("5. Pembayaran Digital & Pengujian",
         "Menghubungkan opsi pembayaran (Virtual Account, QRIS Dinamis, E-Wallet, COD) serta menguji alur aplikasi secara menyeluruh.",
         "Xendit REST API v3, Webhook callback, Automated Black Box Testing (PHPUnit & Flutter Widget Test).")
    ]

    t_flow = doc.add_table(rows=len(flow_rows) + 1, cols=3)
    t_flow.alignment = WD_TABLE_ALIGNMENT.CENTER
    set_table_borders(t_flow, color="D1D5DB")

    col_fw = [Inches(1.8), Inches(2.7), Inches(2.0)]
    for j, h_text in enumerate(flow_headers):
        cell = t_flow.rows[0].cells[j]
        cell.width = col_fw[j]
        set_cell_background(cell, "047857")
        set_cell_margins(cell, top=120, bottom=120, left=120, right=120)
        p = cell.paragraphs[0]
        p.paragraph_format.space_after = Pt(0)
        r = p.add_run(h_text)
        r.font.name = "Arial"
        r.font.bold = True
        r.font.size = Pt(9.5)
        r.font.color.rgb = RGBColor(255, 255, 255)

    for i, row_data in enumerate(flow_rows):
        row = t_flow.rows[i + 1]
        bg = "FFFFFF" if i % 2 == 0 else "F8FAFC"
        for j, val in enumerate(row_data):
            cell = row.cells[j]
            cell.width = col_fw[j]
            set_cell_background(cell, bg)
            set_cell_margins(cell, top=100, bottom=100, left=120, right=120)
            p = cell.paragraphs[0]
            p.paragraph_format.space_after = Pt(0)
            r = p.add_run(val)
            r.font.name = "Arial"
            r.font.size = Pt(9)
            if j == 0:
                r.font.bold = True
            r.font.color.rgb = dark_color

    doc.add_paragraph().paragraph_format.space_after = Pt(8)

    # =========================================================================
    # 5. STRUKTUR BERKAS PROYEK FLUTTER
    # =========================================================================
    add_heading("5. Struktur Berkas Proyek Flutter (flutter_app/)")

    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(6)
    p.add_run("Struktur repositori aplikasi Flutter telah ditata secara modular pada folder D:\\mobile_pm\\flutter_app:")

    # Code Box
    tbl_code = doc.add_table(rows=1, cols=1)
    tbl_code.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell_code = tbl_code.rows[0].cells[0]
    cell_code.width = Inches(6.5)
    set_cell_background(cell_code, "0F172A")
    set_cell_margins(cell_code, top=120, bottom=120, left=160, right=160)

    p_code = cell_code.paragraphs[0]
    p_code.paragraph_format.space_after = Pt(0)
    tree_text = (
        "D:\\mobile_pm\\flutter_app\\\n"
        "├── android/                     # Konfigurasi native Android & Gradle\n"
        "├── lib/\n"
        "│   └── main.dart                # Berkas utama: Theme, SplashScreen, & HomeScreen\n"
        "├── test/\n"
        "│   └── widget_test.dart         # Pengujian otomatis widget tampilan aplikasi\n"
        "├── web/                         # Runner platform web (Chrome / Edge)\n"
        "├── pubspec.yaml                 # Konfigurasi dependensi Flutter SDK & metadata\n"
        "└── README.md                    # Dokumentasi teknis proyek"
    )
    r_code = p_code.add_run(tree_text)
    r_code.font.name = "Consolas"
    r_code.font.size = Pt(8.5)
    r_code.font.color.rgb = RGBColor(167, 243, 208)

    doc.add_paragraph().paragraph_format.space_after = Pt(8)

    # =========================================================================
    # 6. HASIL PENGUJIAN TAMPILAN & VERIFIKASI AWAL
    # =========================================================================
    add_heading("6. Hasil Pengujian Tampilan & Verifikasi Awal")

    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.line_spacing = 1.15
    p.add_run(
        "Pengujian fungsionalitas dan tampilan tahap awal dilakukan melalui pengujian otomatis (automated widget test) "
        "serta pengujian eksekusi langsung pada browser Google Chrome dan lingkungan Windows Desktop:"
    )

    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(4)
    p.paragraph_format.line_spacing = 1.15
    p.add_run("1. Pengujian Unit & Widget Otomatis (flutter test):\n").font.bold = True
    p.add_run(
        "   Perintah pengujian dijalankan pada berkas test/widget_test.dart untuk memvalidasi pemuatan widget utama.\n"
        "   Hasil eksekusi: '00:01 +1: All tests passed!' (Status kelulusan 100% tanpa galat)."
    )

    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(8)
    p.paragraph_format.line_spacing = 1.15
    p.add_run("2. Pengujian Eksekusi Multi-Platform (flutter run):\n").font.bold = True
    p.add_run(
        "   • Google Chrome (Web Mode): Perintah 'flutter run -d chrome' berhasil meluncurkan aplikasi dengan tampilan "
        "responsif smartphone beresolusi tinggi, transisi countdown 3 detik splash screen bekerja mulus, dan kartu interaktif "
        "merespons sentuhan klik secara instan.\n"
        "   • Windows Desktop (Native Mode): Perintah 'flutter run -d windows' berjalan optimal dengan performa render stabil 60 FPS."
    )

    # =========================================================================
    # 7. RENCANA TINDAK LANJUT (MINGGU KE-3)
    # =========================================================================
    add_heading("7. Rencana Tindak Lanjut (Minggu Ke-3)")

    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.line_spacing = 1.15
    p.add_run(
        "Berdasarkan hasil pencapaian kerangka visual di minggu kedua, rencana kerja pada Minggu Ke-3 difokuskan pada:\n"
        "1. Pembangunan Formulir Registrasi Online Pasien Anak: Mengembangkan modul input data nama anak, NIK, tanggal lahir, "
        "nama wali, WhatsApp, dan catatan alergi/medis.\n"
        "2. Kalkulasi Usia Otomatis: Menerapkan fungsi hitung usia (tahun dan bulan) secara otomatis saat tanggal lahir dipilih.\n"
        "3. Integrasi HTTP Client ke Backend Laravel: Menghubungkan aplikasi Flutter ke endpoint GET /api/dokters dan GET /api/paket-sunat "
        "sehingga data dokter dan paket tidak lagi bersifat dummy.\n"
        "4. Algoritma Nomor Antrean & Registrasi: Menyambungkan sistem penomoran anti-tabrakan format ELN-YYYYMMDD-XXX dan A-XX."
    )

    # Simpan file
    output_path = r"D:\mobile_pm\LAPORAN_PROGRES_MINGGU_2_FLUTTER.docx"
    doc.save(output_path)
    print(f"File berhasil dibuat: {output_path}")

if __name__ == "__main__":
    create_report()
