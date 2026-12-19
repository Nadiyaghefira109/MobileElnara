import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

bool isHomeCareLocation(String lokasi) =>
    lokasi.contains('Di Rumah') || lokasi.contains('Home Care');

// Model Paket Sunat
class PaketModel {
  final int id;
  final String nama;
  final String metode;
  final int harga;
  final String badge;
  final String deskripsi;
  final List<String> fasilitas;

  const PaketModel({
    required this.id,
    required this.nama,
    required this.metode,
    required this.harga,
    required this.badge,
    required this.deskripsi,
    required this.fasilitas,
  });
}

// Model Dokter
class DokterModel {
  final int id;
  final String nama;
  final String spesialisasi;
  final String str;
  final String hari;
  final String jamPagi;
  final String jamSore;

  const DokterModel({
    required this.id,
    required this.nama,
    required this.spesialisasi,
    required this.str,
    required this.hari,
    required this.jamPagi,
    required this.jamSore,
  });
}

// Model Penilaian / Ulasan Orang Tua
class PenilaianModel {
  final String namaOrtu;
  final int rating;
  final String pesan;
  final String tanggal;

  const PenilaianModel({
    required this.namaOrtu,
    required this.rating,
    required this.pesan,
    required this.tanggal,
  });

  Map<String, dynamic> toJson() => {
    'namaOrtu': namaOrtu,
    'rating': rating,
    'pesan': pesan,
    'tanggal': tanggal,
  };

  factory PenilaianModel.fromJson(Map<String, dynamic> json) => PenilaianModel(
    namaOrtu: json['namaOrtu'] ?? 'Orang Tua Pasien',
    rating: json['rating'] ?? 5,
    pesan: json['pesan'] ?? '',
    tanggal: json['tanggal'] ?? '',
  );
}

// Model Pendaftaran & Tiket
class PendaftaranModel {
  final String noPendaftaran;
  String noAntrean;
  final String namaAnak;
  final String nik;
  final DateTime tanggalLahir;
  final int usiaTahun;
  final int usiaBulan;
  final String beratBadan;
  final String tinggiBadan;
  final String namaOrtu;
  final String noWhatsapp;
  final String alamat;
  final String patokanMaps;
  final String lokasiTindakan;
  final String namaPaket;
  final String kategoriKhusus;
  final int totalBiaya;
  final String namaDokter;
  final DateTime tanggalTindakan;
  final String sesiWaktu;
  final String catatanMedis;
  final String virtualAccount;
  final String bankName;
  String metodePembayaran;
  bool isPaid;
  String statusTindakan;

  PendaftaranModel({
    required this.noPendaftaran,
    required this.noAntrean,
    required this.namaAnak,
    required this.nik,
    required this.tanggalLahir,
    required this.usiaTahun,
    required this.usiaBulan,
    this.beratBadan = '',
    this.tinggiBadan = '',
    required this.namaOrtu,
    required this.noWhatsapp,
    required this.alamat,
    this.patokanMaps = '',
    required this.lokasiTindakan,
    required this.namaPaket,
    this.kategoriKhusus = '',
    required this.totalBiaya,
    required this.namaDokter,
    required this.tanggalTindakan,
    required this.sesiWaktu,
    required this.catatanMedis,
    required this.virtualAccount,
    required this.bankName,
    this.metodePembayaran = 'Bayar di Tempat',
    this.isPaid = false,
    this.statusTindakan = 'Menunggu Verifikasi',
  });

  Map<String, dynamic> toJson() => {
    'noPendaftaran': noPendaftaran,
    'noAntrean': noAntrean,
    'namaAnak': namaAnak,
    'nik': nik,
    'tanggalLahir': tanggalLahir.toIso8601String(),
    'usiaTahun': usiaTahun,
    'usiaBulan': usiaBulan,
    'beratBadan': beratBadan,
    'tinggiBadan': tinggiBadan,
    'namaOrtu': namaOrtu,
    'noWhatsapp': noWhatsapp,
    'alamat': alamat,
    'patokanMaps': patokanMaps,
    'lokasiTindakan': lokasiTindakan,
    'namaPaket': namaPaket,
    'kategoriKhusus': kategoriKhusus,
    'totalBiaya': totalBiaya,
    'namaDokter': namaDokter,
    'tanggalTindakan': tanggalTindakan.toIso8601String(),
    'sesiWaktu': sesiWaktu,
    'catatanMedis': catatanMedis,
    'virtualAccount': virtualAccount,
    'bankName': bankName,
    'metodePembayaran': metodePembayaran,
    'isPaid': isPaid,
    'statusTindakan': statusTindakan,
  };

  factory PendaftaranModel.fromJson(Map<String, dynamic> json) => PendaftaranModel(
    noPendaftaran: json['noPendaftaran'] ?? '',
    noAntrean: json['noAntrean'] ?? 'A-01',
    namaAnak: json['namaAnak'] ?? '',
    nik: json['nik'] ?? '',
    tanggalLahir: DateTime.tryParse(json['tanggalLahir'] ?? '') ?? DateTime(2018, 1, 1),
    usiaTahun: json['usiaTahun'] ?? 0,
    usiaBulan: json['usiaBulan'] ?? 0,
    beratBadan: json['beratBadan'] ?? '',
    tinggiBadan: json['tinggiBadan'] ?? '',
    namaOrtu: json['namaOrtu'] ?? '',
    noWhatsapp: json['noWhatsapp'] ?? '',
    alamat: json['alamat'] ?? '',
    patokanMaps: json['patokanMaps'] ?? '',
    lokasiTindakan: json['lokasiTindakan'] ?? 'Di Klinik (Rumah Sunat Elnara)',
    namaPaket: json['namaPaket'] ?? '',
    kategoriKhusus: json['kategoriKhusus'] ?? '',
    totalBiaya: json['totalBiaya'] ?? 0,
    namaDokter: json['namaDokter'] ?? '',
    tanggalTindakan: DateTime.tryParse(json['tanggalTindakan'] ?? '') ?? DateTime.now(),
    sesiWaktu: json['sesiWaktu'] ?? 'Sesi Pagi (08:00 - 12:00 WIB)',
    catatanMedis: json['catatanMedis'] ?? '',
    virtualAccount: json['virtualAccount'] ?? '8808 2478 1018 9921',
    bankName: json['bankName'] ?? 'BCA Virtual Account',
    metodePembayaran: json['metodePembayaran'] ?? 'Bayar di Tempat',
    isPaid: json['isPaid'] ?? false,
    statusTindakan: json['statusTindakan'] ?? 'Menunggu Verifikasi',
  );
}

// Model Akun & Profil Staf (Admin dan Dokter)
class StaffProfileModel {
  final String role; // 'admin' atau 'dokter'
  String namaTampilan;
  String username;
  String password;
  String? fotoBase64;

  StaffProfileModel({
    required this.role,
    required this.namaTampilan,
    required this.username,
    required this.password,
    this.fotoBase64,
  });

  factory StaffProfileModel.defaultAdmin() => StaffProfileModel(
    role: 'admin',
    namaTampilan: 'Admin Klinik El Medika',
    username: 'admin',
    password: '1234',
  );

  factory StaffProfileModel.defaultDokter() => StaffProfileModel(
    role: 'dokter',
    namaTampilan: 'Dr. Andrianus Mooy',
    username: 'dokter',
    password: 'dokter123',
  );

  Map<String, dynamic> toJson() => {
    'role': role,
    'namaTampilan': namaTampilan,
    'username': username,
    'password': password,
    'fotoBase64': fotoBase64,
  };

  factory StaffProfileModel.fromJson(Map<String, dynamic> json, String roleFallback) =>
      StaffProfileModel(
        role: json['role'] ?? roleFallback,
        namaTampilan: json['namaTampilan'] ??
            (roleFallback == 'dokter' ? 'Dr. Andrianus Mooy' : 'Admin Klinik El Medika'),
        username: json['username'] ?? roleFallback,
        password: json['password'] ?? (roleFallback == 'dokter' ? 'dokter123' : '1234'),
        fotoBase64: json['fotoBase64'],
      );
}

// Model Akun Pengguna Terpadu (Customer, Dokter, Admin)
class AppAccountModel {
  final String id;
  final String role; // 'customer', 'dokter', atau 'admin'
  String namaLengkap;
  String username;
  String password;
  String noWhatsapp;

  AppAccountModel({
    required this.id,
    required this.role,
    required this.namaLengkap,
    required this.username,
    required this.password,
    this.noWhatsapp = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role,
    'namaLengkap': namaLengkap,
    'username': username,
    'password': password,
    'noWhatsapp': noWhatsapp,
  };

  factory AppAccountModel.fromJson(Map<String, dynamic> json) => AppAccountModel(
    id: json['id'] ?? '',
    role: json['role'] ?? 'customer',
    namaLengkap: json['namaLengkap'] ?? 'Pengguna Elnara',
    username: json['username'] ?? '',
    password: json['password'] ?? '',
    noWhatsapp: json['noWhatsapp'] ?? '',
  );
}

// Model Poster Pembuka Saat Aplikasi Dibuka
class PosterConfigModel {
  bool isActive;
  String judul;
  String deskripsi;
  String ctaText;
  String? imageBase64;

  PosterConfigModel({
    this.isActive = true,
    this.judul = '',
    this.deskripsi = '',
    this.ctaText = '',
    this.imageBase64,
  });

  Map<String, dynamic> toJson() => {
    'isActive': isActive,
    'judul': judul,
    'deskripsi': deskripsi,
    'ctaText': ctaText,
    'imageBase64': imageBase64,
  };

  factory PosterConfigModel.fromJson(Map<String, dynamic> json) => PosterConfigModel(
    isActive: json['isActive'] ?? true,
    judul: json['judul'] ?? '',
    deskripsi: json['deskripsi'] ?? '',
    ctaText: json['ctaText'] ?? '',
    imageBase64: json['imageBase64'],
  );
}

// Model Slide Gambar Beranda (Dikelola Admin, Auto-Slide di Beranda)
class BerandaSlideModel {
  final String id;
  String judul;
  String subjudul;
  String? imageBase64;
  String? fallbackAsset;

  BerandaSlideModel({
    required this.id,
    required this.judul,
    this.subjudul = '',
    this.imageBase64,
    this.fallbackAsset,
  });

  static List<BerandaSlideModel> defaultSlides() => [
    BerandaSlideModel(
      id: 'slide-default-1',
      judul: 'Peralatan Modern & Hadiah Menarik',
      subjudul: '',
      fallbackAsset: 'assets/images/slide_1.jpg',
    ),
    BerandaSlideModel(
      id: 'slide-default-2',
      judul: 'Sunat Nyaman & Ramah Anak',
      subjudul: '',
      fallbackAsset: 'assets/images/slide_2.jpg',
    ),
    BerandaSlideModel(
      id: 'slide-default-3',
      judul: 'Ruangan Sunat Tema Antariksa Elnara',
      subjudul: '',
      fallbackAsset: 'assets/images/slide_3.jpg',
    ),
  ];

  Map<String, dynamic> toJson() => {
    'id': id,
    'judul': judul,
    'subjudul': subjudul,
    'imageBase64': imageBase64,
    'fallbackAsset': fallbackAsset,
  };

  factory BerandaSlideModel.fromJson(Map<String, dynamic> json) => BerandaSlideModel(
    id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
    judul: json['judul'] ?? '',
    subjudul: json['subjudul'] ?? '',
    imageBase64: json['imageBase64'],
    fallbackAsset: json['fallbackAsset'],
  );
}

// Data Default Klinik & Utilitas Penyimpanan Bersama (SharedPreferences)
class ElnaraDefaults {
  static const List<PaketModel> daftarPaket = [
    PaketModel(
      id: 1,
      nama: 'Paket Hemat',
      metode: 'Metode Kauter Estetik • Khusus Di Klinik',
      harga: 550000,
      badge: 'Hemat & Rapi',
      deskripsi:
          'Paket sunat modern ekonomis (khusus tindakan di Klinik El Medika) dengan metode Kauter Estetik dan hasil rapi.',
      fasilitas: [
        'Metode Kauter Estetik',
        'Bius Lokal Suntik',
        'Obat-Obatan Pasca Tindakan',
        'Celana Sunat & Goody Bag',
        'Khusus Pelayanan Di Klinik',
      ],
    ),
    PaketModel(
      id: 2,
      nama: 'Paket Premium',
      metode: 'Metode Pen Sealer • Bius Tanpa Suntik • Khusus Di Klinik',
      harga: 1200000,
      badge: 'Nyaman & Cepat',
      deskripsi:
          'Paket unggulan tanpa jarum suntik (khusus tindakan di Klinik El Medika) menggunakan Metode Pen Sealer. Anak nyaman & cepat sembuh.',
      fasilitas: [
        'Metode Pen Sealer',
        'Bius Tanpa Suntik',
        'Salep Premium & Antiseptik Lukasol',
        'Mobil Remote & Goody Bag',
        'Kontrol Sampai Sembuh (Di Klinik)',
      ],
    ),
    PaketModel(
      id: 3,
      nama: 'Paket Khusus',
      metode: 'Pilih Kategori: Bayi / Perbaikan / Fimosis / Gemuk / Dewasa • Klinik / Home Care',
      harga: 1200000,
      badge: 'Metode Khusus • Klinik / Home Care',
      deskripsi:
          'Paket sunat khusus (Bayi 1.200K, Perbaikan 1.500K, Fimosis 1.700K, Gemuk 1.700K, Dewasa 2.000K). Lokasi tindakan dapat dipilih Di Klinik atau Di Rumah (Home Care).',
      fasilitas: [
        'Bayi: Rp 1.200.000 • Perbaikan: Rp 1.500.000',
        'Fimosis: Rp 1.700.000 • Gemuk: Rp 1.700.000',
        'Dewasa: Rp 2.000.000',
        'Lokasi dapat dipilih Di Klinik atau Di Rumah (Home Care)',
      ],
    ),
  ];

  static const PaketModel programSosialPaket = PaketModel(
    id: 9,
    nama: 'Program Sosial (Yatim Piatu & Tidak Mampu)',
    metode: 'Khusus Yatim Piatu & Tidak Mampu • Khusus Di Klinik',
    harga: 0,
    badge: 'GRATIS • Syarat & Verifikasi',
    deskripsi:
        'Program sosial Klinik El Medika & Rumah Sunat Elnara gratis bagi anak yatim piatu dan keluarga tidak mampu (khusus di Klinik, dengan syarat & verifikasi).',
    fasilitas: [
      'Gratis Biaya Tindakan (Dengan Syarat & Verifikasi)',
      'Obat-Obatan & Perawatan Lengkap',
      'Khusus Pelayanan Di Klinik El Medika',
    ],
  );

  static const List<DokterModel> daftarDokter = [
    DokterModel(
      id: 1,
      nama: 'Dr. Andrianus Mooy (HaloDr Mooy)',
      spesialisasi: 'Dokter Umum, Sunat Modern, Bedah Minor & Homecare',
      str: 'Klinik El Medika Rajabasa Raya',
      hari: 'Setiap Hari',
      jamPagi: '08:00 - 12:00 WIB',
      jamSore: '15:00 - 21:00 WIB',
    ),
  ];
}

class ElnaraStorage {
  static const _kPendaftaran = 'elnara_daftar_pendaftaran';
  static const _kCounter = 'elnara_antrean_counter';
  static const _kRunning = 'elnara_antrean_berjalan';
  static const _kUnread = 'elnara_unread_notif';
  static const _kPenilaian = 'elnara_daftar_penilaian';
  static const _kAdminProfile = 'elnara_admin_profile';
  static const _kDokterProfile = 'elnara_dokter_profile';
  static const _kPoster = 'elnara_poster_config';
  static const _kSlides = 'elnara_beranda_slides';
  static const _kRegisteredAccounts = 'elnara_registered_accounts';
  static const _kCurrentUser = 'elnara_current_user';
  static const _kPendingPaymentNo = 'elnara_pending_payment_no';
  static const _kAcknowledgedPaidIds = 'elnara_acknowledged_paid_ids';

  static Future<SharedPreferences> _prefs({bool reload = true}) async {
    final p = await SharedPreferences.getInstance();
    if (reload) {
      try {
        await p.reload();
      } catch (_) {}
    }
    return p;
  }

  static Future<List<PendaftaranModel>> loadPendaftaran() async {
    final prefs = await _prefs();
    final raw = prefs.getString(_kPendaftaran);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => PendaftaranModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> savePendaftaranState({
    required List<PendaftaranModel> daftar,
    int? counter,
    String? antreanBerjalan,
    int? unreadNotif,
  }) async {
    final prefs = await _prefs(reload: false);
    await prefs.setString(_kPendaftaran, jsonEncode(daftar.map((e) => e.toJson()).toList()));
    if (counter != null) await prefs.setInt(_kCounter, counter);
    if (antreanBerjalan != null) await prefs.setString(_kRunning, antreanBerjalan);
    if (unreadNotif != null) await prefs.setInt(_kUnread, unreadNotif);
  }

  static Future<int> loadCounter({int fallback = 0}) async {
    final prefs = await _prefs();
    return prefs.getInt(_kCounter) ?? fallback;
  }

  static Future<String> loadAntreanBerjalan() async {
    final prefs = await _prefs();
    return prefs.getString(_kRunning) ?? 'A-00';
  }

  static Future<int> loadUnreadNotif() async {
    final prefs = await _prefs();
    return prefs.getInt(_kUnread) ?? 0;
  }

  static Future<void> saveUnreadNotif(int val) async {
    final prefs = await _prefs(reload: false);
    await prefs.setInt(_kUnread, val);
  }

  static Future<List<PenilaianModel>?> loadPenilaian() async {
    final prefs = await _prefs();
    final raw = prefs.getString(_kPenilaian);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => PenilaianModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> savePenilaian(List<PenilaianModel> list) async {
    final prefs = await _prefs(reload: false);
    await prefs.setString(_kPenilaian, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  static Future<StaffProfileModel> loadStaffProfile(String role) async {
    final prefs = await _prefs();
    final raw = prefs.getString(role == 'dokter' ? _kDokterProfile : _kAdminProfile);
    if (raw == null || raw.isEmpty) {
      return role == 'dokter'
          ? StaffProfileModel.defaultDokter()
          : StaffProfileModel.defaultAdmin();
    }
    return StaffProfileModel.fromJson(jsonDecode(raw) as Map<String, dynamic>, role);
  }

  static Future<void> saveStaffProfile(StaffProfileModel profile) async {
    final prefs = await _prefs(reload: false);
    final key = profile.role == 'dokter' ? _kDokterProfile : _kAdminProfile;
    await prefs.setString(key, jsonEncode(profile.toJson()));
  }

  static Future<PosterConfigModel> loadPosterConfig() async {
    final prefs = await _prefs();
    final raw = prefs.getString(_kPoster);
    if (raw == null || raw.isEmpty) return PosterConfigModel();
    return PosterConfigModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> savePosterConfig(PosterConfigModel poster) async {
    final prefs = await _prefs(reload: false);
    await prefs.setString(_kPoster, jsonEncode(poster.toJson()));
  }

  static Future<List<BerandaSlideModel>> loadBerandaSlides() async {
    final prefs = await _prefs();
    final raw = prefs.getString(_kSlides);
    if (raw == null || raw.isEmpty) return BerandaSlideModel.defaultSlides();
    final decoded = jsonDecode(raw) as List<dynamic>;
    final loaded = decoded
        .map((e) => BerandaSlideModel.fromJson(e as Map<String, dynamic>))
        .toList();
    // Jika masih tersimpan slide bawaan versi lama ('default-1'/'default-2'), mutakhirkan ke 3 slide terbaru
    final onlyLegacyDefaults = loaded.isNotEmpty &&
        loaded.every((s) => s.id == 'default-1' || s.id == 'default-2');
    if (onlyLegacyDefaults) {
      return BerandaSlideModel.defaultSlides();
    }
    return loaded;
  }

  static Future<void> saveBerandaSlides(List<BerandaSlideModel> slides) async {
    final prefs = await _prefs(reload: false);
    await prefs.setString(_kSlides, jsonEncode(slides.map((e) => e.toJson()).toList()));
  }

  static Future<List<AppAccountModel>> loadRegisteredAccounts() async {
    final prefs = await _prefs();
    final raw = prefs.getString(_kRegisteredAccounts);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => AppAccountModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<String?> registerAccount(AppAccountModel account) async {
    final normalizedUser = account.username.trim().toLowerCase();
    final adminP = await loadStaffProfile('admin');
    final dokterP = await loadStaffProfile('dokter');
    if (normalizedUser == adminP.username.trim().toLowerCase() ||
        normalizedUser == dokterP.username.trim().toLowerCase()) {
      return 'Username sudah digunakan oleh akun klinik. Gunakan username lain.';
    }

    final existing = await loadRegisteredAccounts();
    final duplicate = existing.any(
      (a) => a.username.trim().toLowerCase() == normalizedUser,
    );
    if (duplicate) {
      return 'Username "${account.username.trim()}" sudah terdaftar. Silakan gunakan username lain atau masuk.';
    }

    existing.add(account);
    final prefs = await _prefs(reload: false);
    await prefs.setString(
      _kRegisteredAccounts,
      jsonEncode(existing.map((e) => e.toJson()).toList()),
    );
    return null;
  }

  static Future<AppAccountModel?> authenticate(String username, String password) async {
    final u = username.trim();
    final p = password.trim();
    if (u.isEmpty || p.isEmpty) return null;

    final adminP = await loadStaffProfile('admin');
    if (u == adminP.username && p == adminP.password) {
      return AppAccountModel(
        id: 'staff-admin',
        role: 'admin',
        namaLengkap: adminP.namaTampilan,
        username: adminP.username,
        password: adminP.password,
      );
    }

    final dokterP = await loadStaffProfile('dokter');
    if (u == dokterP.username && p == dokterP.password) {
      return AppAccountModel(
        id: 'staff-dokter',
        role: 'dokter',
        namaLengkap: dokterP.namaTampilan,
        username: dokterP.username,
        password: dokterP.password,
      );
    }

    final accounts = await loadRegisteredAccounts();
    for (final acc in accounts) {
      if (acc.username.trim().toLowerCase() == u.toLowerCase() && acc.password == p) {
        return acc;
      }
    }
    return null;
  }

  static Future<AppAccountModel?> loadCurrentUser() async {
    final prefs = await _prefs();
    final raw = prefs.getString(_kCurrentUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AppAccountModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveCurrentUser(AppAccountModel? user) async {
    final prefs = await _prefs(reload: false);
    if (user == null) {
      await prefs.remove(_kCurrentUser);
    } else {
      await prefs.setString(_kCurrentUser, jsonEncode(user.toJson()));
    }
  }

  static Future<void> setPendingExternalPayment(String? noPendaftaran) async {
    final prefs = await _prefs(reload: false);
    if (noPendaftaran == null || noPendaftaran.isEmpty) {
      await prefs.remove(_kPendingPaymentNo);
    } else {
      await prefs.setString(_kPendingPaymentNo, noPendaftaran);
    }
  }

  static Future<String?> loadPendingExternalPayment() async {
    final prefs = await _prefs();
    final val = prefs.getString(_kPendingPaymentNo);
    return (val == null || val.isEmpty) ? null : val;
  }

  static Future<List<String>> loadAcknowledgedPaidIds() async {
    final prefs = await _prefs();
    return prefs.getStringList(_kAcknowledgedPaidIds) ?? [];
  }

  static Future<void> markPaidAcknowledged(String noPendaftaran) async {
    final prefs = await _prefs(reload: false);
    final list = List<String>.from(prefs.getStringList(_kAcknowledgedPaidIds) ?? []);
    if (!list.contains(noPendaftaran)) {
      list.add(noPendaftaran);
      await prefs.setStringList(_kAcknowledgedPaidIds, list);
    }
  }
}
