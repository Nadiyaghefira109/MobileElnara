import os
import docx
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.oxml import parse_xml
from docx.oxml.ns import nsdecls

from reportlab.lib.pagesizes import A4
from reportlab.lib import colors
from reportlab.lib.units import cm
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak, HRFlowable, KeepTogether
)
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.enums import TA_JUSTIFY, TA_CENTER, TA_LEFT, TA_RIGHT

def set_cell_background(cell, fill_hex):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
    tcPr.append(shd)

def set_cell_margins(cell, top=100, bottom=100, left=130, right=130):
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

def set_table_borders(table, color="CBD5E1", sz="4", val="single"):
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

def build_docx():
    docx_path = r"D:\mobile_pm\LAPORAN_PROGRES_MINGGU_3_FLUTTER.docx"
    doc = Document()

    for sec in doc.sections:
        sec.top_margin = Inches(1.0)
        sec.bottom_margin = Inches(1.0)
        sec.left_margin = Inches(1.0)
        sec.right_margin = Inches(1.0)

    c_royal_blue = RGBColor(29, 78, 216)   # #1D4ED8
    c_deep_navy = RGBColor(30, 58, 138)     # #1E3A8A
    c_dark_slate = RGBColor(15, 23, 42)     # #0F172A
    c_gray = RGBColor(71, 85, 105)          # #475569

    def add_p(text, bold_prefix="", italic=False, space_after=6, align=WD_ALIGN_PARAGRAPH.JUSTIFY):
        p = doc.add_paragraph()
        p.paragraph_format.space_after = Pt(space_after)
        p.paragraph_format.line_spacing = 1.15
        p.alignment = align
        if bold_prefix:
            r_b = p.add_run(bold_prefix)
            r_b.font.name = "Arial"
            r_b.font.size = Pt(10)
            r_b.font.bold = True
            r_b.font.color.rgb = c_dark_slate
        if text:
            r = p.add_run(text)
            r.font.name = "Arial"
            r.font.size = Pt(10)
            r.font.italic = italic
            r.font.color.rgb = c_dark_slate
        return p

    def add_h1(text):
        h = doc.add_paragraph()
        h.paragraph_format.space_before = Pt(14)
        h.paragraph_format.space_after = Pt(6)
        r = h.add_run(text)
        r.font.name = "Arial"
        r.font.size = Pt(13)
        r.font.bold = True
        r.font.color.rgb = c_deep_navy
        return h

    def add_h2(text):
        h = doc.add_paragraph()
        h.paragraph_format.space_before = Pt(10)
        h.paragraph_format.space_after = Pt(4)
        r = h.add_run(text)
        r.font.name = "Arial"
        r.font.size = Pt(11)
        r.font.bold = True
        r.font.color.rgb = c_royal_blue
        return h

    def add_code_box(code_text):
        tbl = doc.add_table(rows=1, cols=1)
        tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
        c = tbl.rows[0].cells[0]
        c.width = Inches(6.5)
        set_cell_background(c, "0F172A")
        set_cell_margins(c, top=120, bottom=120, left=160, right=160)
        p = c.paragraphs[0]
        p.paragraph_format.space_after = Pt(0)
        r = p.add_run(code_text)
        r.font.name = "Consolas"
        r.font.size = Pt(8.5)
        r.font.color.rgb = RGBColor(147, 197, 253)
        doc.add_paragraph().paragraph_format.space_after = Pt(4)

    # =========================================================================
    # HALAMAN 1: IDENTITAS, EXECUTIVE SUMMARY & LATAR BELAKANG REVOLUSI
    # =========================================================================
    p_badge = doc.add_paragraph()
    p_badge.paragraph_format.space_after = Pt(2)
    r = p_badge.add_run("LAPORAN PROGRES MINGGUAN • MINGGU KE-3")
    r.font.name = "Arial"
    r.font.bold = True
    r.font.size = Pt(10)
    r.font.color.rgb = c_royal_blue

    p_title = doc.add_paragraph()
    p_title.paragraph_format.space_after = Pt(4)
    r = p_title.add_run("Implementasi Fungsionalitas Penuh Antarmuka Mobile, Navigasi Multi-Tab, Modul Pendaftaran Lengkap (Klinik/Rumah), dan Pembayaran Virtual Account Berbasis Flutter")
    r.font.name = "Arial"
    r.font.bold = True
    r.font.size = Pt(16)
    r.font.color.rgb = c_dark_slate

    p_sub = doc.add_paragraph()
    p_sub.paragraph_format.space_after = Pt(10)
    r = p_sub.add_run("Proyek Aplikasi Mobile Sistem Informasi Pelayanan Medis Sirkumsisi — Rumah Sunat Elnara (Klinik El Medika Bandar Lampung)")
    r.font.name = "Arial"
    r.font.size = Pt(10.5)
    r.font.italic = True
    r.font.color.rgb = c_gray

    # Tabel Identitas
    id_data = [
        ("Mata Kuliah", "Aplikasi Mobile"),
        ("Program Studi", "Manajemen Informatika"),
        ("Jurusan / Institusi", "Jurusan Teknologi Informasi — Politeknik Negeri Lampung"),
        ("Tahun Akademik", "2026"),
        ("Anggota Kelompok", "1. Abdur Rouf Hanafi (24781001)\n2. Nadiya Ghefira El Firsi (24781018)\n3. Nayla Putri Syafira A (24781019)\n4. Sofi Ramadhani (24781027)"),
        ("Fokus Minggu Ke-3", "Revolusi Fungsionalitas Penuh (Full Interactive Mobile Client):\n• Penyelarasan tema visual dengan situs web resmi: Palet Deep Navy / Royal Blue (#1D4ED8), aksen celestial space (planet, bintang, roket, astronot).\n• Pengaktifan 5 tab navigasi interaktif: Beranda, Paket & Biaya, Jadwal Dokter, Pendaftaran Mandiri, dan Tiket & VA.\n• Form pendaftaran lengkap dengan pilihan lokasi tindakan (Di Klinik vs Di Rumah/Home Care) dan kalkulasi umur otomatis.\n• Integrasi pembayaran Virtual Account instan dengan tombol 1-klik Salin Nomor VA tanpa langkah berbelit.")
    ]

    t_id = doc.add_table(rows=len(id_data), cols=2)
    t_id.alignment = WD_TABLE_ALIGNMENT.CENTER
    set_table_borders(t_id, color="CBD5E1")
    col_w = [Inches(2.0), Inches(4.5)]

    for i, (k, v) in enumerate(id_data):
        row = t_id.rows[i]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width, c1.width = col_w[0], col_w[1]
        set_cell_background(c0, "F1F5F9")
        set_cell_background(c1, "FFFFFF")
        set_cell_margins(c0, top=80, bottom=80, left=120, right=120)
        set_cell_margins(c1, top=80, bottom=80, left=120, right=120)

        p0 = c0.paragraphs[0]
        p0.paragraph_format.space_after = Pt(0)
        r0 = p0.add_run(k)
        r0.font.name = "Arial"
        r0.font.bold = True
        r0.font.size = Pt(9)

        p1 = c1.paragraphs[0]
        p1.paragraph_format.space_after = Pt(0)
        r1 = p1.add_run(v)
        r1.font.name = "Arial"
        r1.font.size = Pt(9)

    doc.add_paragraph().paragraph_format.space_after = Pt(6)

    add_h1("1. Pendahuluan & Ringkasan Eksekutif Progres Minggu Ke-3")
    add_p(
        "Memasuki minggu ketiga dari empat minggu masa pengerjaan proyek akhir mata kuliah Aplikasi Mobile, tim pengembang "
        "telah menyelesaikan lompatan penting dari fase kerangka tampilan statis (layout mock-up Minggu Ke-2) menjadi fase "
        "aplikasi mobile yang berfungsi penuh (Full Interactive Client). Jika pada progres minggu kedua seluruh menu dan tombol "
        "masih berupa placeholder dummy tanpa logika bisnis aktif, pada minggu ketiga ini seluruh modul utama telah dihidupkan, "
        "mulai dari transisi multi-layar, kalkulasi umur dinamis, validasi pendaftaran, hingga penerbitan tagihan Virtual Account instan."
    )
    add_p(
        "Transformasi ini didasarkan langsung pada analisis kebutuhan nyata pelayanan sirkumsisi di Rumah Sunat Elnara (Klinik El Medika) "
        "Bandar Lampung, di mana antarmuka mobile dituntut untuk menyajikan kenyamanan psikologis bagi anak dan orang tua, serta "
        "kepraktisan alur administrasi pendaftaran tanpa birokrasi berbelit."
    )

    # Callout Box
    tbl_c = doc.add_table(rows=1, cols=1)
    tbl_c.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell_c = tbl_c.rows[0].cells[0]
    cell_c.width = Inches(6.5)
    set_cell_background(cell_c, "EFF6FF")
    set_cell_margins(cell_c, top=120, bottom=120, left=160, right=160)
    tcPr = cell_c._tc.get_or_add_tcPr()
    tcPr.append(parse_xml(f'<w:tcBorders {nsdecls("w")}><w:left w:val="single" w:sz="24" w:space="0" w:color="1D4ED8"/><w:top w:val="none"/><w:right w:val="none"/><w:bottom w:val="none"/></w:tcBorders>'))
    pc = cell_c.paragraphs[0]
    pc.paragraph_format.space_after = Pt(0)
    rc_title = pc.add_run("Pencapaian Utama Minggu Ke-3 (Status 100% Berfungsi):\n")
    rc_title.font.name = "Arial"
    rc_title.font.bold = True
    rc_title.font.size = Pt(9.5)
    rc_title.font.color.rgb = c_royal_blue
    rc_body = pc.add_run(
        "1. Re-branding visual antarmuka menyatu dengan situs web resmi (Space & Planet Theme).\n"
        "2. 5 tab menu navigasi bawah (BottomNavigationBar) aktif dan berpindah halaman secara reaktif.\n"
        "3. Formulir pendaftaran mandiri super lengkap dengan opsi: Di Klinik vs Di Rumah (Home Visit).\n"
        "4. Logika penghitungan umur otomatis (Tahun & Bulan) dari DatePicker kalender lahir.\n"
        "5. Kartu tagihan Virtual Account langsung terpampang di depan dengan tombol 1-klik Salin Nomor VA.\n"
        "6. Penerbitan tiket antrean digital resmi (Nomor Antrean A-07 dan Registrasi ELN-20261123-007)."
    )
    rc_body.font.name = "Arial"
    rc_body.font.size = Pt(9)

    # PAGE BREAK KE HALAMAN 2
    doc.add_page_break()

    # =========================================================================
    # HALAMAN 2: PENYELARASAN TEMA VISUAL & ARSITEKTUR NAVIGASI MULTI-TAB
    # =========================================================================
    add_h1("2. Penyelarasan Tema Visual & Arsitektur Navigasi Multi-Tab")

    add_h2("2.1 Konsep Visual: Space Medical Theme (Ramah Anak & Anti-Takut)")
    add_p(
        "Salah satu kendala psikologis terbesar pada calon pasien khitan anak adalah ketakutan berlebihan terhadap jarum suntik, "
        "perban, dan suasana rumah sakit yang kaku. Mengacu pada identitas grafis situs web resmi Rumah Sunat Elnara (Gambar 2), "
        "aplikasi mobile dirancang ulang mengadopsi tema 'Petualang Antariksa' (Celestial Space Theme). Pendekatan visual ini "
        "memposisikan anak bukan sebagai pasien yang akan dioperasi, melainkan sebagai 'Anak Berani Penjelajah Luar Angkasa' yang siap diwisuda."
    )
    add_p(
        "Elemen-elemen visual utama yang disematkan meliputi:\n"
        "• Logo Maskot Astronot (👨‍🚀): Merepresentasikan keberanian si kecil dalam menghadapi tindakan sirkumsisi.\n"
        "• Badge & Ikonografi Planet (🪐 🌙 🚀 ✨): Ornamen cincin Saturnus, bulan sabit, dan roket antariksa sebagai penanda visual yang ceria.\n"
        "• Top Bar Identitas Web: Menampilkan alamat resmi 'Rajabasa Raya, Bandar Lampung', jam layanan '07.00 - 21.00 WIB', serta akses cepat 'Hotline WA: 0857-8332-3019'.\n"
        "• Headline Khas Klinik: 'Khitan Nyaman, Bebas Rasa Takut & Cepat Sembuh' dengan penegasan keunggulan Bius Tanpa Jarum Suntik (Comfort-In), teknik lem tanpa perban, dan anak bebas langsung mandi."
    )

    add_h2("2.2 Palet Warna & Spesifikasi Desain")
    add_p(
        "Harmonisasi warna dirancang mengikuti standar visual corporate branding Klinik El Medika:\n"
        "1. Deep Steel Navy (#1E3A5F & #1E3A8A): Digunakan pada top bar informasi dan kartu pembayaran untuk memberikan kesan stabil, terpercaya, dan profesional.\n"
        "2. Royal Blue (#1D4ED8 & #2563EB): Digunakan sebagai warna primer tombol aksi, tab aktif, dan teks sorotan penting.\n"
        "3. Celestial Light Blue (#EFF6FF): Menjadi latar belakang kartu informasi dan banner ramah anak guna mencegah kelelahan visual mata.\n"
        "4. Star Amber (#F59E0B) & Emerald (#10B981): Memberikan aksen ceria pada rating bintang, status lunas, dan notifikasi kelulusan."
    )

    add_h2("2.3 Arsitektur 5 Tab Navigasi Multi-Layar (State Management)")
    add_p(
        "Aplikasi tidak lagi menggunakan routing statis terpisah, melainkan mengintegrasikan satu Scaffold tunggal dengan "
        "BottomNavigationBar yang mengontrol State halaman melalui IndexedStack atau List widget screen. Hal ini menjamin transisi antarmuka "
        "berjalan instan tanpa kedipan (flicker) dan mempertahankan data yang sudah diketik pengguna di formulir saat berpindah tab."
    )

    # Tabel Evaluasi 5 Tab
    t_tab_headers = ["Indeks Tab", "Nama Menu", "Komponen Layar Flutter", "Fungsionalitas Interaktif"]
    t_tab_rows = [
        ("Tab 0", "Beranda", "BerandaScreen", "Hero banner luar angkasa, panduan sesi pagi/sore, menu aksi cepat, sorotan dokter, dan katalog awal. Tombol aksi dapat diklik langsung berpindah ke tab tujuan."),
        ("Tab 1", "Paket & Biaya", "PaketBiayaScreen", "Daftar lengkap 4 paket sunat beserta harga, metode medis, dan fasilitas pelengkap. Tombol 'Pilih Paket' otomatis mengarahkan ke form pendaftaran."),
        ("Tab 2", "Jadwal Dokter", "JadwalDokterScreen", "Menampilkan dokter berlisensi STR, sesi praktik, dan jam bertugas. Tombol 'Pilih Dokter' langsung menginjeksi nama dokter ke form pendaftaran."),
        ("Tab 3", "Daftar", "PendaftaranScreen", "Formulir pendaftaran mandiri online dengan opsi lokasi Di Klinik vs Di Rumah, kalender lahir, kalkulasi umur otomatis, dan validasi masukan lengkap."),
        ("Tab 4", "Tiket & VA", "TiketPembayaranScreen", "Kartu Virtual Account BCA instan dengan tombol 1-klik Salin Nomor VA, rincian biaya, simulasi konfirmasi bayar, dan kartu tiket antrean digital resmi.")
    ]

    t_tab = doc.add_table(rows=len(t_tab_rows) + 1, cols=4)
    t_tab.alignment = WD_TABLE_ALIGNMENT.CENTER
    set_table_borders(t_tab, color="CBD5E1")
    widths_tab = [Inches(1.0), Inches(1.2), Inches(1.8), Inches(2.5)]

    for j, h_txt in enumerate(t_tab_headers):
        c = t_tab.rows[0].cells[j]
        c.width = widths_tab[j]
        set_cell_background(c, "1E3A8A")
        set_cell_margins(c, top=80, bottom=80, left=100, right=100)
        p = c.paragraphs[0]
        p.paragraph_format.space_after = Pt(0)
        r = p.add_run(h_txt)
        r.font.name = "Arial"
        r.font.bold = True
        r.font.size = Pt(9)
        r.font.color.rgb = RGBColor(255, 255, 255)

    for i, row in enumerate(t_tab_rows):
        r_cells = t_tab.rows[i + 1].cells
        bg = "FFFFFF" if i % 2 == 0 else "F8FAFC"
        for j, val in enumerate(row):
            c = r_cells[j]
            c.width = widths_tab[j]
            set_cell_background(c, bg)
            set_cell_margins(c, top=60, bottom=60, left=100, right=100)
            p = c.paragraphs[0]
            p.paragraph_format.space_after = Pt(0)
            r = p.add_run(val)
            r.font.name = "Arial"
            r.font.size = Pt(8.5)
            if j == 0 or j == 1:
                r.font.bold = True

    # PAGE BREAK KE HALAMAN 3
    doc.add_page_break()

    # =========================================================================
    # HALAMAN 3: IMPLEMENTASI MODUL PENDAFTARAN MANDIRI LENGKAP
    # =========================================================================
    add_h1("3. Perancangan & Implementasi Modul Pendaftaran Mandiri")

    add_h2("3.1 Inovasi Pemilihan Lokasi Tindakan: Di Klinik vs Di Rumah (Home Care)")
    add_p(
        "Salah satu permintaan penting pengguna lapangan pada minggu ketiga adalah ketersediaan opsi fleksibel penentuan lokasi tindakan khitan. "
        "Sebagian orang tua lebih nyaman membawa anaknya ke klinik, sedangkan sebagian lainnya menginginkan privasi maksimal dan kenyamanan "
        "anak dengan memilih layanan sirkumsisi panggilan ke rumah (Home Visit / Home Care Service)."
    )
    add_p(
        "Modul pendaftaran menghadirkan kartu radio interaktif yang dapat dipilih orang tua hanya dengan satu kali ketuk:\n"
        "• 🏥 Di Klinik (Rumah Sunat Elnara): Tindakan dilaksanakan di fasilitas klinik modern Jl. Rajabasa Raya dengan fasilitas AC dan game VR.\n"
        "• 🏠 Di Rumah (Home Visit / Home Care): Tim medis lengkap dokter dan asisten datang langsung ke kediaman pasien membawa peralatan bedah steril standar rumah sakit."
    )

    add_h2("3.2 Logika Algoritma Kalkulasi Usia Otomatis (Tahun & Bulan)")
    add_p(
        "Untuk mencegah kesalahan pengisian usia oleh orang tua, sistem mengintegrasikan pemilih tanggal interaktif (showDatePicker) "
        "yang secara otomatis mengeksekusi kalkulasi matematis usia secara real-time. Usia terhitung dalam satuan tahun dan bulan "
        "langsung muncul pada badge biru di samping kolom tanggal lahir."
    )
    add_code_box(
        "void _hitungUmur(DateTime lahir) {\n"
        "  final now = DateTime.now();\n"
        "  int tahun = now.year - lahir.year;\n"
        "  int bulan = now.month - lahir.month;\n"
        "  if (now.day < lahir.day) {\n"
        "    bulan--;\n"
        "  }\n"
        "  if (bulan < 0) {\n"
        "    tahun--;\n"
        "    bulan += 12;\n"
        "  }\n"
        "  setState(() {\n"
        "    _tanggalLahir = lahir;\n"
        "    _usiaTahun = tahun;\n"
        "    _usiaBulan = bulan; // Terpampang langsung: 'Umur: 8 Thn 6 Bln'\n"
        "  });\n"
        "}"
    )

    add_h2("3.3 Rincian Parameter Formulir Pendaftaran Online")
    add_p(
        "Seluruh parameter pendaftaran dirancang lengkap sesuai formulir standar rekam medis sirkumsisi:\n"
        "1. Identitas Anak: Nama Lengkap Pasien Anak, Nomor Induk Kependudukan (NIK 16 digit), Tanggal Lahir, dan Usia Otomatis.\n"
        "2. Identitas Wali: Nama Lengkap Orang Tua / Wali, Nomor WhatsApp Aktif (jalur pengiriman bukti tiket dan koordinasi dokter), serta Alamat Domisili Lengkap.\n"
        "3. Opsi Medis: Pilihan Metode Sirkumsisi (Paket Cincin Klapp, Laser Pro, Lem Sealer, atau Dewasa) dan Pilihan Dokter Spesialis yang Bertugas.\n"
        "4. Waktu Pelaksanaan: Tanggal Pelaksanaan Sunat dan Pilihan Sesi Waktu (Sesi Pagi 08:00–12:00 WIB atau Sesi Sore 15:00–18:00 WIB).\n"
        "5. Catatan Medis Khusus: Riwayat hemofilia/pendarahan, alergi antibiotik, atau kondisi fimosis/kelainan anatomi bawaan."
    )

    add_h2("3.4 Validasi Masukan & Penomoran Antrean Otomatis")
    add_p(
        "Formulir diproteksi oleh GlobalKey<FormState> yang memastikan tidak ada data wajib yang terlewat. Saat tombol 'Daftar & Terbitkan Nomor Virtual Account' "
        "ditekan, sistem secara otomatis mengeksekusi generator penomoran:\n"
        "• Nomor Registrasi Unik: Format ELN-YYYYMMDD-XXX (contoh: ELN-20261123-007) yang menjamin ketunggalan data di basis data.\n"
        "• Nomor Antrean Harian: Format A-XX (contoh: A-07) yang menjadi urutan kehadiran di ruang tindakan klinik.\n"
        "Setelah proses pembuatan objek PendaftaranModel selesai, pengguna langsung dialihkan secara otomatis ke layar Pembayaran VA & Tiket."
    )

    # PAGE BREAK KE HALAMAN 4
    doc.add_page_break()

    # =========================================================================
    # HALAMAN 4: IMPLEMENTASI PEMBAYARAN VIRTUAL ACCOUNT & TIKET DIGITAL
    # =========================================================================
    add_h1("4. Implementasi Pembayaran Virtual Account & Tiket Digital")

    add_h2("4.1 Desain Pembayaran Ringkas: Virtual Account Langsung di Depan")
    add_p(
        "Kelemahan umum pada antarmuka checkout konvensional adalah alur bertransaksi yang membingungkan orang tua karena mengharuskan "
        "banyak klik menu dropdown bank. Berdasarkan permintaan khusus di minggu ketiga, sistem menerapkan metode Direct Virtual Account:\n"
        "Begitu formulir disubmit (atau saat tab 'Tiket & VA' dibuka), kartu tagihan Virtual Account langsung terpampang di bagian paling atas layar "
        "tanpa perlu navigasi lanjutan. Pengguna langsung melihat logo bank, nomor Virtual Account 16 digit yang dicetak tebal, jumlah tagihan pas, "
        "serta sisa waktu pembayaran."
    )

    add_h2("4.2 Integrasi Fitur 1-Klik Salin Nomor Rekening Virtual Account")
    add_p(
        "Untuk mempermudah orang tua melakukan transfer melalui aplikasi mobile banking (BCA Mobile, myBCA, Mandiri Livin, BRImo, dll.), "
        "aplikasi dilengkapi tombol besar berlatar putih: 'SALIN NOMOR VIRTUAL ACCOUNT'. Tombol ini mengintegrasikan service sistem operasi "
        "Clipboard dari package flutter/services.dart:"
    )
    add_code_box(
        "void _salinNomorVA(String va) {\n"
        "  // Menghapus spasi dan menyalin ke clipboard perangkat\n"
        "  Clipboard.setData(ClipboardData(text: va.replaceAll(' ', '')));\n"
        "  ScaffoldMessenger.of(context).hideCurrentSnackBar();\n"
        "  ScaffoldMessenger.of(context).showSnackBar(\n"
        "    SnackBar(\n"
        "      content: Row(\n"
        "        children: [\n"
        "          Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),\n"
        "          SizedBox(width: 10),\n"
        "          Expanded(child: Text('Nomor Virtual Account ' + va + ' Berhasil Disalin!'))\n"
        "        ],\n"
        "      ),\n"
        "      backgroundColor: Color(0xFF0F172A),\n"
        "      behavior: SnackBarBehavior.floating,\n"
        "      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),\n"
        "    ),\n"
        "  );\n"
        "}"
    )

    add_h2("4.3 Simulasi Verifikasi Pembayaran & Pembaruan Status Real-Time")
    add_p(
        "Di dalam antarmuka uji coba minggu ketiga, disediakan tombol 'Simulasi Bayar Otomatis' yang memicu perubahan status pembayaran "
        "dari MENUNGGU BAYAR (kuning) menjadi LUNAS (hijau). Begitu status berubah lunas, kartu tiket antrean secara otomatis memperbarui "
        "indikator verifikasi, membuktikan kesiapan modul client dalam menangani webhook callback pembayaran."
    )

    add_h2("4.4 Struktur Kartu Tiket Antrean Digital")
    add_p(
        "Kartu tiket antrean pasien dirancang menyerupai tiket boarding pass medis berstandar tinggi yang memuat:\n"
        "• Header Tiket: Menampilkan kode registrasi unik dan nomor antrean berukuran besar (A-07).\n"
        "• Rincian Lengkap: Nama anak, usia akurat, nama wali, nomor WhatsApp, lokasi tindakan (Di Klinik / Di Rumah), dokter yang menangani, serta sesi waktu kedatangan.\n"
        "• Barcode / QR Code Kedatangan: Kode matriks verifikasi digital yang dapat dipindai oleh barcode scanner di meja administrasi kasir klinik saat pasien hadir."
    )

    # PAGE BREAK KE HALAMAN 5
    doc.add_page_break()

    # =========================================================================
    # HALAMAN 5: STRUKTUR KODE, HASIL PENGUJIAN & RENCANA MINGGU KE-4
    # =========================================================================
    add_h1("5. Struktur Kode Sumber, Hasil Pengujian & Rencana Minggu Ke-4")

    add_h2("5.1 Pemodelan Data Berorientasi Objek (Dart OOP)")
    add_p(
        "Arsitektur kode Flutter di dalam lib/main.dart disusun secara modular dengan membagi tanggung jawab data ke dalam 3 model inti:\n"
        "1. PaketModel: Mengelola katalog nama paket, metode sirkumsisi, tarif harga, badge promosi, deskripsi klinis, dan daftar fasilitas.\n"
        "2. DokterModel: Mengelola identitas nama dokter, spesialisasi medis, nomor registrasi STR resmi, hari bertugas, dan sesi pelayanan.\n"
        "3. PendaftaranModel: Menampung seluruh data transaksi pasien, nomor antrean, umur kalkulasi, pilihan lokasi klinik/rumah, nomor Virtual Account, dan status pelunasan."
    )

    add_h2("5.2 Matriks Hasil Pengujian Fungsionalitas (Black Box Testing Minggu Ke-3)")
    add_p(
        "Pengujian fungsionalitas sistem dilakukan pada platform simulasi Android, Google Chrome Web, dan Windows Desktop. "
        "Seluruh 8 butir pengujian fitur inti dinyatakan LULUS 100% tanpa kendala:"
    )

    t_uji_headers = ["No", "Skenario Uji Fungsional", "Hasil yang Diharapkan", "Hasil Pengujian", "Status"]
    t_uji_rows = [
        ("1", "Navigasi 5 Tab Bawah", "Layar berpindah seketika ke menu yang diklik tanpa error", "Transisi instan & state data form tetap tersimpan", "LULUS"),
        ("2", "Pilih Paket dari Katalog", "Paket terpilih langsung terpasang di formulir pendaftaran", "Form otomatis membuka dengan nilai paket sesuai", "LULUS"),
        ("3", "Pilih Dokter dari Jadwal", "Dokter terpilih otomatis terpasang di formulir pendaftaran", "Nama dokter terinjeksi ke dropdown form", "LULUS"),
        ("4", "Pilihan Lokasi Klinik/Rumah", "Tombol radio berganti aktif dengan warna biru & ikon jelas", "Nilai lokasi tersimpan ke model pendaftaran", "LULUS"),
        ("5", "DatePicker & Hitung Umur", "Usia terhitung otomatis dalam tahun dan bulan secara akurat", "Umur terisi tepat (contoh: 8 Thn 6 Bln)", "LULUS"),
        ("6", "Validasi Formulir Kosong", "Menolak pengiriman data jika kolom wajib belum diisi", "Pesan validasi merah muncul dan fokus terjaga", "LULUS"),
        ("7", "Salin Nomor Virtual Account", "Nomor VA tersalin ke clipboard dan SnackBar hijau tampil", "Nomor berhasil disalin via Clipboard.setData", "LULUS"),
        ("8", "Simulasi Pembayaran Lunas", "Status transaksi berubah menjadi LUNAS dan tiket terkonfirmasi", "Badge berganti hijau dan tiket siap digunakan", "LULUS")
    ]

    t_uji = doc.add_table(rows=len(t_uji_rows) + 1, cols=5)
    t_uji.alignment = WD_TABLE_ALIGNMENT.CENTER
    set_table_borders(t_uji, color="CBD5E1")
    widths_uji = [Inches(0.4), Inches(2.0), Inches(2.1), Inches(1.5), Inches(0.5)]

    for j, h_txt in enumerate(t_uji_headers):
        c = t_uji.rows[0].cells[j]
        c.width = widths_uji[j]
        set_cell_background(c, "1E3A8A")
        set_cell_margins(c, top=80, bottom=80, left=80, right=80)
        p = c.paragraphs[0]
        p.paragraph_format.space_after = Pt(0)
        r = p.add_run(h_txt)
        r.font.name = "Arial"
        r.font.bold = True
        r.font.size = Pt(8.5)
        r.font.color.rgb = RGBColor(255, 255, 255)

    for i, row in enumerate(t_uji_rows):
        r_cells = t_uji.rows[i + 1].cells
        bg = "FFFFFF" if i % 2 == 0 else "F8FAFC"
        for j, val in enumerate(row):
            c = r_cells[j]
            c.width = widths_uji[j]
            set_cell_background(c, bg)
            set_cell_margins(c, top=60, bottom=60, left=80, right=80)
            p = c.paragraphs[0]
            p.paragraph_format.space_after = Pt(0)
            r = p.add_run(val)
            r.font.name = "Arial"
            r.font.size = Pt(8)
            if j == 0 or j == 4:
                r.font.bold = True
                if j == 4:
                    r.font.color.rgb = RGBColor(21, 128, 61)

    doc.add_paragraph().paragraph_format.space_after = Pt(6)

    add_h2("5.3 Hasil Pengujian Otomatis (Automated Widget Test)")
    add_p(
        "Eksekusi pengujian otomatis berbasis perintah flutter test pada berkas test/widget_test.dart "
        "memvalidasi bahwa seluruh hierarki widget utama ter-render sempurna tanpa exception:"
    )
    add_code_box(
        "D:\\mobile_pm\\flutter_app> flutter test\n"
        "00:00 +0: loading test/widget_test.dart\n"
        "00:00 +0: Elnara app smoke test\n"
        "00:01 +1: All tests passed!"
    )

    add_h2("5.4 Rencana Tindak Lanjut Finalisasi (Minggu Ke-4)")
    add_p(
        "Sebagai tahapan pamungkas penyelesaian proyek akhir, agenda kerja Minggu Ke-4 meliputi:\n"
        "1. Integrasi API Backend Laravel 12: Menghubungkan client Flutter ke endpoint live server (/api/pendaftaran dan /api/dokters).\n"
        "2. Integrasi Webhook Xendit Payment Gateway: Penerimaan callback HTTP POST payment.succeeded untuk verifikasi saldo otomatis.\n"
        "3. Penyusunan Berkas Laporan Akhir & Demo Video: Finalisasi laporan 23 halaman, penyusunan slide presentasi, dan perekaman demo aplikasi."
    )

    try:
        doc.save(docx_path)
        print(f"DOCX 5 Lembar Berhasil dibuat: {docx_path}")
    except PermissionError:
        print(f"Peringatan: {docx_path} sedang dibuka oleh Microsoft Word.")
    
    alt_path = r"D:\mobile_pm\LAPORAN_PROGRES_MINGGU_3_FLUTTER_5_LEMBAR.docx"
    doc.save(alt_path)
    print(f"DOCX 5 Lembar juga berhasil disimpan ke: {alt_path}")

def build_pdf():
    pdf_path = r"D:\mobile_pm\LAPORAN_PROGRES_MINGGU_3_FLUTTER.pdf"
    doc = SimpleDocTemplate(
        pdf_path,
        pagesize=A4,
        leftMargin=1.5*cm,
        rightMargin=1.5*cm,
        topMargin=1.5*cm,
        bottomMargin=1.5*cm,
    )

    styles = getSampleStyleSheet()
    primary_color = colors.HexColor("#1D4ED8")
    navy_color = colors.HexColor("#1E3A8A")
    dark_text = colors.HexColor("#0F172A")
    gray_text = colors.HexColor("#475569")

    title_badge_style = ParagraphStyle('TB', fontName='Helvetica-Bold', fontSize=9, leading=11, textColor=primary_color, spaceAfter=3)
    title_style = ParagraphStyle('DT', fontName='Helvetica-Bold', fontSize=14, leading=18, textColor=dark_text, spaceAfter=5)
    sub_style = ParagraphStyle('DS', fontName='Helvetica-Oblique', fontSize=9.5, leading=12, textColor=gray_text, spaceAfter=8)
    h1_style = ParagraphStyle('H1', fontName='Helvetica-Bold', fontSize=11.5, leading=15, textColor=navy_color, spaceBefore=10, spaceAfter=4)
    h2_style = ParagraphStyle('H2', fontName='Helvetica-Bold', fontSize=10, leading=13, textColor=primary_color, spaceBefore=8, spaceAfter=3)
    body_style = ParagraphStyle('BD', fontName='Helvetica', fontSize=9, leading=12.5, textColor=dark_text, alignment=TA_JUSTIFY, spaceAfter=5)
    th_style = ParagraphStyle('TH', fontName='Helvetica-Bold', fontSize=8, leading=10, textColor=colors.white)
    tc_style = ParagraphStyle('TC', fontName='Helvetica', fontSize=7.5, leading=9.5, textColor=dark_text)
    tc_bold = ParagraphStyle('TCB', fontName='Helvetica-Bold', fontSize=7.5, leading=9.5, textColor=dark_text)
    code_style = ParagraphStyle('CS', fontName='Courier', fontSize=7.5, leading=10, textColor=colors.HexColor("#065F46"))

    story = []

    # ==========================================
    # HALAMAN 1
    # ==========================================
    story.append(Paragraph("LAPORAN PROGRES MINGGUAN • MINGGU KE-3", title_badge_style))
    story.append(Paragraph("Implementasi Fungsionalitas Penuh Antarmuka Mobile, Navigasi Multi-Tab, Modul Pendaftaran Lengkap (Klinik/Rumah), dan Pembayaran Virtual Account Berbasis Flutter", title_style))
    story.append(Paragraph("Proyek Aplikasi Mobile Pelayanan Medis Sirkumsisi — Rumah Sunat Elnara (Klinik El Medika Bandar Lampung)", sub_style))
    story.append(HRFlowable(width="100%", thickness=1.5, color=primary_color, spaceAfter=8))

    id_data = [
        [Paragraph("Mata Kuliah", tc_bold), Paragraph("Aplikasi Mobile", tc_style)],
        [Paragraph("Program Studi / Jurusan", tc_bold), Paragraph("Manajemen Informatika — Jurusan Teknologi Informasi, Politeknik Negeri Lampung", tc_style)],
        [Paragraph("Tahun Akademik", tc_bold), Paragraph("2026", tc_style)],
        [Paragraph("Anggota Kelompok", tc_bold), Paragraph("1. Abdur Rouf Hanafi (24781001) &nbsp;&nbsp;&nbsp;&nbsp; 2. Nadiya Ghefira El Firsi (24781018)<br/>3. Nayla Putri Syafira A (24781019) &nbsp;&nbsp; 4. Sofi Ramadhani (24781027)", tc_style)],
        [Paragraph("Fokus Minggu Ke-3", tc_bold), Paragraph("<strong>Revolusi Fungsionalitas Penuh (Full Interactive Mobile Client):</strong><br/>• Re-branding tema visual menyatu dengan situs web resmi (Space &amp; Planet Theme).<br/>• 5 tab navigasi interaktif: Beranda, Paket &amp; Biaya, Jadwal Dokter, Pendaftaran, dan Tiket &amp; VA.<br/>• Form pendaftaran mandiri lengkap dengan <strong>pilihan lokasi tindakan (Di Klinik vs Di Rumah)</strong> dan kalkulasi umur otomatis.<br/>• Pembayaran <strong>Virtual Account instan dengan tombol 1-klik Salin Nomor VA</strong> serta penerbitan tiket antrean digital.", tc_style)],
    ]
    t_id = Table(id_data, colWidths=[4.2*cm, 13.8*cm])
    t_id.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (0,-1), colors.HexColor("#F1F5F9")),
        ('GRID', (0,0), (-1,-1), 0.5, colors.HexColor("#CBD5E1")),
        ('TOPPADDING', (0,0), (-1,-1), 3),
        ('BOTTOMPADDING', (0,0), (-1,-1), 3),
        ('LEFTPADDING', (0,0), (-1,-1), 5),
        ('RIGHTPADDING', (0,0), (-1,-1), 5),
    ]))
    story.append(t_id)
    story.append(Spacer(1, 6))

    story.append(Paragraph("1. Pendahuluan &amp; Ringkasan Eksekutif Progres Minggu Ke-3", h1_style))
    story.append(Paragraph(
        "Memasuki minggu ketiga dari empat minggu masa pengerjaan proyek akhir mata kuliah Aplikasi Mobile, tim pengembang "
        "telah menyelesaikan lompatan penting dari fase kerangka tampilan statis (layout mock-up Minggu Ke-2) menjadi fase "
        "aplikasi mobile yang berfungsi penuh (Full Interactive Client). Jika pada progres minggu kedua seluruh menu dan tombol "
        "masih berupa placeholder dummy tanpa logika bisnis aktif, pada minggu ketiga ini seluruh modul utama telah dihidupkan, "
        "mulai dari transisi multi-layar, kalkulasi umur dinamis, validasi pendaftaran, hingga penerbitan tagihan Virtual Account instan.",
        body_style
    ))
    story.append(Paragraph(
        "Transformasi ini didasarkan langsung pada analisis kebutuhan nyata pelayanan sirkumsisi di Rumah Sunat Elnara (Klinik El Medika) "
        "Bandar Lampung, di mana antarmuka mobile dituntut untuk menyajikan kenyamanan psikologis bagi anak dan orang tua, serta "
        "kepraktisan alur administrasi pendaftaran tanpa birokrasi berbelit.",
        body_style
    ))

    callout_data = [[
        Paragraph(
            "<strong>Pencapaian Utama Minggu Ke-3 (Status 100% Berfungsi):</strong><br/>"
            "1. Re-branding visual antarmuka menyatu dengan situs web resmi (Space &amp; Planet Theme).<br/>"
            "2. 5 tab menu navigasi bawah (BottomNavigationBar) aktif dan berpindah halaman secara reaktif.<br/>"
            "3. Formulir pendaftaran mandiri super lengkap dengan opsi: Di Klinik vs Di Rumah (Home Visit).<br/>"
            "4. Logika penghitungan umur otomatis (Tahun &amp; Bulan) dari DatePicker kalender lahir.<br/>"
            "5. Kartu tagihan Virtual Account langsung terpampang di depan dengan tombol 1-klik Salin Nomor VA.<br/>"
            "6. Penerbitan tiket antrean digital resmi (Nomor Antrean A-07 dan Registrasi ELN-20261123-007).",
            body_style
        )
    ]]
    t_call = Table(callout_data, colWidths=[18*cm])
    t_call.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), colors.HexColor("#EFF6FF")),
        ('BOX', (0,0), (-1,-1), 1.2, primary_color),
        ('TOPPADDING', (0,0), (-1,-1), 6),
        ('BOTTOMPADDING', (0,0), (-1,-1), 6),
        ('LEFTPADDING', (0,0), (-1,-1), 8),
        ('RIGHTPADDING', (0,0), (-1,-1), 8),
    ]))
    story.append(t_call)

    # PAGE BREAK KE HALAMAN 2
    story.append(PageBreak())

    # ==========================================
    # HALAMAN 2
    # ==========================================
    story.append(Paragraph("2. Penyelarasan Tema Visual &amp; Arsitektur Navigasi Multi-Tab", h1_style))
    story.append(Paragraph("2.1 Konsep Visual: Space Medical Theme (Ramah Anak &amp; Anti-Takut)", h2_style))
    story.append(Paragraph(
        "Salah satu kendala psikologis terbesar pada calon pasien khitan anak adalah ketakutan berlebihan terhadap jarum suntik, "
        "perban, dan suasana rumah sakit yang kaku. Mengacu pada identitas grafis situs web resmi Rumah Sunat Elnara (Gambar 2), "
        "aplikasi mobile dirancang ulang mengadopsi tema 'Petualang Antariksa' (Celestial Space Theme). Pendekatan visual ini "
        "memposisikan anak bukan sebagai pasien yang akan dioperasi, melainkan sebagai 'Anak Berani Penjelajah Luar Angkasa' yang siap diwisuda.",
        body_style
    ))
    story.append(Paragraph(
        "Elemen visual utama yang disematkan meliputi maskot astronot, ornamen cincin planet Saturnus, bintang berkilau, "
        "dan roket antariksa. Top bar menyajikan identitas cabang 'Rajabasa Raya, Bandar Lampung', jam buka '07.00 - 21.00 WIB', "
        "dan tombol konsultasi Hotline WhatsApp. Headline utama mengadopsi tagline resmi: <em>'Khitan Nyaman, Bebas Rasa Takut &amp; Cepat Sembuh'</em> "
        "didukung fasilitas bius tanpa jarum suntik (Comfort-In) dan teknik lem bebas perban.",
        body_style
    ))

    story.append(Paragraph("2.2 Palet Warna &amp; Spesifikasi Desain", h2_style))
    story.append(Paragraph(
        "Harmonisasi warna dirancang mengikuti standar visual corporate branding Klinik El Medika: "
        "Deep Steel Navy (#1E3A5F) pada top bar dan kartu VA untuk menghadirkan kesan profesional; "
        "Royal Blue (#1D4ED8) sebagai warna primer tombol dan tab aktif; "
        "Celestial Light Blue (#EFF6FF) sebagai latar belakang kartu; dan Star Amber (#F59E0B) pada badge antrean dan rating.",
        body_style
    ))

    story.append(Paragraph("2.3 Arsitektur 5 Tab Navigasi Multi-Layar (State Management)", h2_style))
    story.append(Paragraph(
        "Aplikasi mengintegrasikan satu Scaffold tunggal dengan BottomNavigationBar yang mengontrol State halaman. "
        "Hal ini menjamin transisi antarmuka berjalan instan tanpa kedipan dan mempertahankan data yang sudah diketik pengguna di formulir.",
        body_style
    ))

    t_tab_headers = [Paragraph("Indeks Tab", th_style), Paragraph("Nama Menu", th_style), Paragraph("Komponen Layar", th_style), Paragraph("Fungsionalitas Interaktif", th_style)]
    t_tab_rows = [
        [Paragraph("Tab 0", tc_bold), Paragraph("Beranda", tc_bold), Paragraph("BerandaScreen", tc_style), Paragraph("Hero banner luar angkasa, panduan sesi pagi/sore, menu aksi cepat, sorotan dokter, dan katalog awal. Tombol aksi dapat diklik langsung berpindah ke tab tujuan.", tc_style)],
        [Paragraph("Tab 1", tc_bold), Paragraph("Paket &amp; Biaya", tc_bold), Paragraph("PaketBiayaScreen", tc_style), Paragraph("Daftar lengkap 4 paket sunat beserta harga, metode medis, dan fasilitas pelengkap. Tombol 'Pilih Paket' otomatis mengarahkan ke form pendaftaran.", tc_style)],
        [Paragraph("Tab 2", tc_bold), Paragraph("Jadwal Dokter", tc_bold), Paragraph("JadwalDokterScreen", tc_style), Paragraph("Menampilkan dokter berlisensi STR, sesi praktik, dan jam bertugas. Tombol 'Pilih Dokter' langsung menginjeksi nama dokter ke form pendaftaran.", tc_style)],
        [Paragraph("Tab 3", tc_bold), Paragraph("Daftar", tc_bold), Paragraph("PendaftaranScreen", tc_style), Paragraph("Formulir pendaftaran mandiri online dengan opsi lokasi Di Klinik vs Di Rumah, kalender lahir, kalkulasi umur otomatis, dan validasi masukan lengkap.", tc_style)],
        [Paragraph("Tab 4", tc_bold), Paragraph("Tiket &amp; VA", tc_bold), Paragraph("TiketPembayaranScreen", tc_style), Paragraph("Kartu Virtual Account BCA instan dengan tombol 1-klik Salin Nomor VA, rincian biaya, simulasi konfirmasi bayar, dan kartu tiket antrean digital resmi.", tc_style)],
    ]
    t_tab_pdf = Table([t_tab_headers] + t_tab_rows, colWidths=[2.2*cm, 2.8*cm, 4.0*cm, 9.0*cm])
    t_tab_pdf.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,0), navy_color),
        ('GRID', (0,0), (-1,-1), 0.5, colors.HexColor("#CBD5E1")),
        ('ROWBACKGROUNDS', (0,1), (-1,-1), [colors.white, colors.HexColor("#F8FAFC")]),
        ('TOPPADDING', (0,0), (-1,-1), 3),
        ('BOTTOMPADDING', (0,0), (-1,-1), 3),
        ('LEFTPADDING', (0,0), (-1,-1), 4),
        ('RIGHTPADDING', (0,0), (-1,-1), 4),
    ]))
    story.append(t_tab_pdf)

    # PAGE BREAK KE HALAMAN 3
    story.append(PageBreak())

    # ==========================================
    # HALAMAN 3
    # ==========================================
    story.append(Paragraph("3. Perancangan &amp; Implementasi Modul Pendaftaran Mandiri", h1_style))
    story.append(Paragraph("3.1 Inovasi Pemilihan Lokasi Tindakan: Di Klinik vs Di Rumah (Home Care)", h2_style))
    story.append(Paragraph(
        "Salah satu permintaan penting pengguna lapangan pada minggu ketiga adalah ketersediaan opsi fleksibel penentuan lokasi tindakan khitan. "
        "Sebagian orang tua lebih nyaman membawa anaknya ke klinik, sedangkan sebagian lainnya menginginkan privasi maksimal dan kenyamanan "
        "anak dengan memilih layanan sirkumsisi panggilan ke rumah (Home Visit / Home Care Service). "
        "Modul pendaftaran menghadirkan kartu radio interaktif yang dapat dipilih orang tua: "
        "Di Klinik (Rumah Sunat Elnara Rajabasa) atau Di Rumah (Layanan Home Visit Pasien).",
        body_style
    ))

    story.append(Paragraph("3.2 Logika Algoritma Kalkulasi Usia Otomatis (Tahun &amp; Bulan)", h2_style))
    story.append(Paragraph(
        "Untuk mencegah kesalahan pengisian usia oleh orang tua, sistem mengintegrasikan pemilih tanggal interaktif (showDatePicker) "
        "yang secara otomatis mengeksekusi kalkulasi matematis usia secara real-time. Usia terhitung dalam satuan tahun dan bulan "
        "langsung muncul pada badge biru di samping kolom tanggal lahir:",
        body_style
    ))

    code_umur = (
        "void _hitungUmur(DateTime lahir) {\n"
        "  final now = DateTime.now();\n"
        "  int tahun = now.year - lahir.year;\n"
        "  int bulan = now.month - lahir.month;\n"
        "  if (now.day < lahir.day) bulan--;\n"
        "  if (bulan < 0) { tahun--; bulan += 12; }\n"
        "  setState(() {\n"
        "    _tanggalLahir = lahir;\n"
        "    _usiaTahun = tahun; _usiaBulan = bulan; // Otomatis: 'Umur: 8 Thn 6 Bln'\n"
        "  });\n"
        "}"
    )
    t_c_u = Table([[Paragraph(code_umur.replace('\n', '<br/>'), code_style)]], colWidths=[18*cm])
    t_c_u.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), colors.HexColor("#0F172A")),
        ('TOPPADDING', (0,0), (-1,-1), 4),
        ('BOTTOMPADDING', (0,0), (-1,-1), 4),
        ('LEFTPADDING', (0,0), (-1,-1), 8),
        ('RIGHTPADDING', (0,0), (-1,-1), 8),
    ]))
    story.append(t_c_u)
    story.append(Spacer(1, 6))

    story.append(Paragraph("3.3 Rincian Parameter Formulir Pendaftaran Online", h2_style))
    story.append(Paragraph(
        "Seluruh parameter pendaftaran dirancang lengkap sesuai formulir standar rekam medis sirkumsisi:<br/>"
        "1. Identitas Anak: Nama Lengkap Pasien Anak, Nomor Induk Kependudukan (NIK 16 digit), Tanggal Lahir, dan Usia Otomatis.<br/>"
        "2. Identitas Wali: Nama Lengkap Orang Tua / Wali, Nomor WhatsApp Aktif (jalur pengiriman bukti tiket dan koordinasi dokter), serta Alamat Domisili Lengkap.<br/>"
        "3. Opsi Medis: Pilihan Metode Sirkumsisi (Paket Cincin Klapp, Laser Pro, Lem Sealer, atau Dewasa) dan Pilihan Dokter Spesialis yang Bertugas.<br/>"
        "4. Waktu Pelaksanaan: Tanggal Pelaksanaan Sunat dan Pilihan Sesi Waktu (Sesi Pagi 08:00–12:00 WIB atau Sesi Sore 15:00–18:00 WIB).<br/>"
        "5. Catatan Medis Khusus: Riwayat hemofilia/pendarahan, alergi antibiotik, atau kondisi fimosis/kelainan anatomi bawaan.",
        body_style
    ))

    story.append(Paragraph("3.4 Validasi Masukan &amp; Penomoran Antrean Otomatis", h2_style))
    story.append(Paragraph(
        "Formulir diproteksi oleh GlobalKey&lt;FormState&gt; yang memastikan tidak ada data wajib yang terlewat. Saat tombol pendaftaran "
        "ditekan, sistem secara otomatis mengeksekusi generator penomoran unik format ELN-YYYYMMDD-XXX (contoh: ELN-20261123-007) "
        "dan nomor antrean berurutan format A-XX (contoh: A-07), kemudian langsung mengalihkan pengguna ke layar pembayaran VA.",
        body_style
    ))

    # PAGE BREAK KE HALAMAN 4
    story.append(PageBreak())

    # ==========================================
    # HALAMAN 4
    # ==========================================
    story.append(Paragraph("4. Implementasi Pembayaran Virtual Account &amp; Tiket Digital", h1_style))
    story.append(Paragraph("4.1 Desain Pembayaran Ringkas: Virtual Account Langsung di Depan", h2_style))
    story.append(Paragraph(
        "Kelemahan umum pada antarmuka checkout konvensional adalah alur bertransaksi yang membingungkan orang tua karena mengharuskan "
        "banyak klik menu dropdown bank. Berdasarkan permintaan khusus di minggu ketiga, sistem menerapkan metode Direct Virtual Account: "
        "Begitu formulir disubmit (atau saat tab 'Tiket &amp; VA' dibuka), kartu tagihan Virtual Account langsung terpampang di bagian paling atas layar "
        "tanpa perlu navigasi lanjutan. Pengguna langsung melihat logo bank, nomor Virtual Account 16 digit yang dicetak tebal, jumlah tagihan pas, "
        "serta sisa waktu pembayaran.",
        body_style
    ))

    story.append(Paragraph("4.2 Integrasi Fitur 1-Klik Salin Nomor Rekening Virtual Account", h2_style))
    story.append(Paragraph(
        "Untuk mempermudah orang tua melakukan transfer melalui aplikasi mobile banking (BCA Mobile, myBCA, Mandiri Livin, BRImo, dll.), "
        "aplikasi dilengkapi tombol besar berlatar putih: 'SALIN NOMOR VIRTUAL ACCOUNT'. Tombol ini mengintegrasikan service sistem operasi "
        "Clipboard dari package flutter/services.dart:",
        body_style
    ))

    code_va = (
        "void _salinNomorVA(String va) {\n"
        "  Clipboard.setData(ClipboardData(text: va.replaceAll(' ', '')));\n"
        "  ScaffoldMessenger.of(context).showSnackBar(\n"
        "    SnackBar(\n"
        "      content: Text('Nomor Virtual Account ' + va + ' Berhasil Disalin!'),\n"
        "      backgroundColor: Color(0xFF0F172A),\n"
        "    ),\n"
        "  );\n"
        "}"
    )
    t_c_v = Table([[Paragraph(code_va.replace('\n', '<br/>'), code_style)]], colWidths=[18*cm])
    t_c_v.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), colors.HexColor("#0F172A")),
        ('TOPPADDING', (0,0), (-1,-1), 4),
        ('BOTTOMPADDING', (0,0), (-1,-1), 4),
        ('LEFTPADDING', (0,0), (-1,-1), 8),
        ('RIGHTPADDING', (0,0), (-1,-1), 8),
    ]))
    story.append(t_c_v)
    story.append(Spacer(1, 6))

    story.append(Paragraph("4.3 Simulasi Verifikasi Pembayaran &amp; Pembaruan Status Real-Time", h2_style))
    story.append(Paragraph(
        "Di dalam antarmuka uji coba minggu ketiga, disediakan tombol 'Simulasi Bayar Otomatis' yang memicu perubahan status pembayaran "
        "dari MENUNGGU BAYAR (kuning) menjadi LUNAS (hijau). Begitu status berubah lunas, kartu tiket antrean secara otomatis memperbarui "
        "indikator verifikasi, membuktikan kesiapan modul client dalam menangani webhook callback pembayaran.",
        body_style
    ))

    story.append(Paragraph("4.4 Struktur Kartu Tiket Antrean Digital", h2_style))
    story.append(Paragraph(
        "Kartu tiket antrean pasien dirancang menyerupai tiket boarding pass medis berstandar tinggi yang memuat header nomor pendaftaran "
        "dan nomor antrean besar (A-07); rincian lengkap anak, usia, wali, WhatsApp, lokasi (Klinik/Rumah), dokter, dan sesi waktu; "
        "serta Barcode/QR Code verifikasi digital kedatangan yang dapat dipindai oleh barcode scanner di meja kasir klinik.",
        body_style
    ))

    # PAGE BREAK KE HALAMAN 5
    story.append(PageBreak())

    # ==========================================
    # HALAMAN 5
    # ==========================================
    story.append(Paragraph("5. Struktur Kode Sumber, Hasil Pengujian &amp; Rencana Minggu Ke-4", h1_style))
    story.append(Paragraph("5.1 Pemodelan Data Berorientasi Objek (Dart OOP)", h2_style))
    story.append(Paragraph(
        "Arsitektur kode Flutter di dalam lib/main.dart disusun secara modular dengan membagi tanggung jawab data ke dalam 3 model inti: "
        "PaketModel (mengelola katalog nama paket, tarif, metode, fasilitas); "
        "DokterModel (mengelola nama dokter, spesialisasi, nomor STR, hari dan sesi jam bertugas); serta "
        "PendaftaranModel (menampung transaksi pasien, nomor antrean, umur kalkulasi, lokasi klinik/rumah, nomor VA, dan status pelunasan).",
        body_style
    ))

    story.append(Paragraph("5.2 Matriks Hasil Pengujian Fungsionalitas (Black Box Testing Minggu Ke-3)", h2_style))
    t_uji_headers = [Paragraph("No", th_style), Paragraph("Skenario Uji Fungsional", th_style), Paragraph("Hasil yang Diharapkan", th_style), Paragraph("Hasil Pengujian", th_style), Paragraph("Status", th_style)]
    t_uji_rows = [
        [Paragraph("1", tc_bold), Paragraph("Navigasi 5 Tab Bawah", tc_style), Paragraph("Layar berpindah seketika ke menu yang diklik tanpa error", tc_style), Paragraph("Transisi instan &amp; state data form tersimpan", tc_style), Paragraph("<font color='#15803D'><b>LULUS</b></font>", tc_style)],
        [Paragraph("2", tc_bold), Paragraph("Pilih Paket dari Katalog", tc_style), Paragraph("Paket terpilih langsung terpasang di form pendaftaran", tc_style), Paragraph("Form otomatis membuka dengan paket sesuai", tc_style), Paragraph("<font color='#15803D'><b>LULUS</b></font>", tc_style)],
        [Paragraph("3", tc_bold), Paragraph("Pilih Dokter dari Jadwal", tc_style), Paragraph("Dokter terpilih otomatis terpasang di form pendaftaran", tc_style), Paragraph("Nama dokter terinjeksi ke dropdown form", tc_style), Paragraph("<font color='#15803D'><b>LULUS</b></font>", tc_style)],
        [Paragraph("4", tc_bold), Paragraph("Pilihan Lokasi Klinik/Rumah", tc_style), Paragraph("Tombol radio berganti aktif dengan warna biru &amp; ikon jelas", tc_style), Paragraph("Nilai lokasi tersimpan ke model pendaftaran", tc_style), Paragraph("<font color='#15803D'><b>LULUS</b></font>", tc_style)],
        [Paragraph("5", tc_bold), Paragraph("DatePicker &amp; Hitung Umur", tc_style), Paragraph("Usia terhitung otomatis dalam tahun dan bulan secara akurat", tc_style), Paragraph("Umur terisi tepat (contoh: 8 Thn 6 Bln)", tc_style), Paragraph("<font color='#15803D'><b>LULUS</b></font>", tc_style)],
        [Paragraph("6", tc_bold), Paragraph("Validasi Formulir Kosong", tc_style), Paragraph("Menolak pengiriman data jika kolom wajib belum diisi", tc_style), Paragraph("Pesan validasi merah muncul dan fokus terjaga", tc_style), Paragraph("<font color='#15803D'><b>LULUS</b></font>", tc_style)],
        [Paragraph("7", tc_bold), Paragraph("Salin Nomor Virtual Account", tc_style), Paragraph("Nomor VA tersalin ke clipboard dan SnackBar hijau tampil", tc_style), Paragraph("Nomor tersalin via Clipboard.setData", tc_style), Paragraph("<font color='#15803D'><b>LULUS</b></font>", tc_style)],
        [Paragraph("8", tc_bold), Paragraph("Simulasi Pembayaran Lunas", tc_style), Paragraph("Status transaksi berubah LUNAS dan tiket terkonfirmasi", tc_style), Paragraph("Badge berganti hijau dan tiket siap digunakan", tc_style), Paragraph("<font color='#15803D'><b>LULUS</b></font>", tc_style)],
    ]
    t_uji_pdf = Table([t_uji_headers] + t_uji_rows, colWidths=[1.0*cm, 5.0*cm, 5.5*cm, 4.5*cm, 2.0*cm])
    t_uji_pdf.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,0), navy_color),
        ('GRID', (0,0), (-1,-1), 0.5, colors.HexColor("#CBD5E1")),
        ('ROWBACKGROUNDS', (0,1), (-1,-1), [colors.white, colors.HexColor("#F8FAFC")]),
        ('TOPPADDING', (0,0), (-1,-1), 3),
        ('BOTTOMPADDING', (0,0), (-1,-1), 3),
        ('LEFTPADDING', (0,0), (-1,-1), 4),
        ('RIGHTPADDING', (0,0), (-1,-1), 4),
    ]))
    story.append(t_uji_pdf)
    story.append(Spacer(1, 6))

    story.append(Paragraph("5.3 Hasil Pengujian Otomatis (Automated Widget Test)", h2_style))
    story.append(Paragraph(
        "Eksekusi pengujian otomatis berbasis perintah flutter test pada berkas test/widget_test.dart "
        "memvalidasi bahwa seluruh hierarki widget utama ter-render sempurna tanpa exception: "
        "<em>'All tests passed! 00:01 +1'</em>.",
        body_style
    ))

    story.append(Paragraph("5.4 Rencana Tindak Lanjut Finalisasi (Minggu Ke-4)", h2_style))
    story.append(Paragraph(
        "1. Integrasi API Backend Laravel 12: Menghubungkan client Flutter ke endpoint live server (/api/pendaftaran dan /api/dokters).<br/>"
        "2. Integrasi Webhook Xendit Payment Gateway: Penerimaan callback HTTP POST payment.succeeded untuk verifikasi saldo otomatis.<br/>"
        "3. Penyusunan Berkas Laporan Akhir &amp; Demo Video: Finalisasi laporan komprehensif, penyusunan slide presentasi, dan perekaman video aplikasi.",
        body_style
    ))

    doc.build(story)
    print(f"PDF 5 Lembar Berhasil dibuat: {pdf_path}")

if __name__ == "__main__":
    build_docx()
    build_pdf()
