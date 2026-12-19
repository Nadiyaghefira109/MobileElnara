import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rumah_sunat_elnara/main.dart';
import 'package:rumah_sunat_elnara/staff_portal.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Elnara customer app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ElnaraApp());
    expect(find.text('RUMAH SUNAT '), findsOneWidget);
    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('PROFIL DOKTER & JADWAL KLINIK'), findsOneWidget);
    expect(find.text('PENILAIAN ORANG TUA'), findsNothing);
    expect(find.text('Jadwal Dokter'), findsNothing);
  });

  testWidgets('Unified login & registration hides demo text and routes dokter & admin',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: StaffPortalRootScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Login & Registrasi Akun'), findsOneWidget);
    expect(find.textContaining('Akses demo'), findsNothing);

    // Uji login Dokter
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'dokter');
    await tester.enterText(fields.at(1), 'dokter123');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Portal Dokter • Pasien & Antrean'), findsOneWidget);
    expect(find.text('DAFTAR PASIEN YANG MENDAFTAR'), findsOneWidget);
  });

  testWidgets('Customer clicking Daftar Sunat Online before login sees notice and can register',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ElnaraApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 500));

    if (find.byType(Dialog).evaluate().isNotEmpty) {
      await tester.tapAt(const Offset(10, 10));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
    }

    await tester.ensureVisible(find.text('Daftar Sunat Online Sekarang'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Daftar Sunat Online Sekarang'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Harus Login Terlebih Dahulu'), findsOneWidget);

    await tester.tap(find.text('Registrasi'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Login & Registrasi Akun'), findsOneWidget);
    expect(find.text('Harus Login Terlebih Dahulu'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Ibu Sari');
    await tester.enterText(fields.at(1), '081234567890');
    await tester.enterText(fields.at(2), 'ibusari');
    await tester.enterText(fields.at(3), 'pass1234');
    await tester.ensureVisible(find.text('Registrasi Customer & Masuk'));
    await tester.tap(find.text('Registrasi Customer & Masuk'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Formulir Pendaftaran Sunat'), findsOneWidget);
    expect(find.text('Ibu Sari'), findsWidgets);
  });

  testWidgets('Admin can login directly from unified Login / Akun button in app',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ElnaraApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 500));

    if (find.byType(Dialog).evaluate().isNotEmpty) {
      await tester.tapAt(const Offset(10, 10));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
    }

    await tester.tap(find.text('Login'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Login & Registrasi Akun'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'admin');
    await tester.enterText(fields.at(1), '1234');
    await tester.tap(find.text('Login'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Admin Rumah Sunat Elnara'), findsOneWidget);
  });

  testWidgets('Paket Khusus allows multi-select categories and Di Klinik / Home Care toggle',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PendaftaranScreen(
          daftarPaket: ElnaraDefaults.daftarPaket,
          programSosialPaket: ElnaraDefaults.programSosialPaket,
          daftarDokter: ElnaraDefaults.daftarDokter,
          daftarPendaftaran: const [],
          preselectedPaket: ElnaraDefaults.daftarPaket[2], // Paket Khusus
          nextNoAntrean: 'A-01',
          nextUrutan: 1,
          onSuccess: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dokter yang Bertugas'), findsNothing);
    expect(find.textContaining('DOKTER & JADWAL'), findsNothing);
    expect(find.text('Bayar di Tempat'), findsOneWidget);

    // Centang Fimosis sementara Bayi tetap tercentang (multi-pilih)
    await tester.tap(find.text('Fimosis'));
    await tester.pumpAndSettle();
    expect(find.text('Dipilih (2): Bayi, Fimosis • Biaya: Rp 1.700.000'), findsOneWidget);

    // Pilih Di Rumah (Home Care) lalu pindah kembali ke Di Klinik
    await tester.ensureVisible(find.text('Di Rumah (Home Care)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Di Rumah (Home Care)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Patokan Lokasi Rumah'), findsOneWidget);
    expect(find.text('Bayar di Tempat'), findsOneWidget);
    expect(find.text('Via Bank (Virtual Account)'), findsOneWidget);
    expect(find.text('QRIS (Download PNG)'), findsOneWidget);

    await tester.ensureVisible(find.text('Via Bank (Virtual Account)'));
    await tester.tap(find.text('Via Bank (Virtual Account)'));
    await tester.pumpAndSettle();
    expect(find.text('8808 2478 1018 0001'), findsOneWidget);
    expect(find.text('Salin'), findsOneWidget);

    await tester.ensureVisible(find.text('Di Klinik'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Di Klinik'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Patokan Lokasi Rumah'), findsNothing);
    expect(find.text('Via Bank (Virtual Account)'), findsNothing);
    expect(find.text('QRIS (Download PNG)'), findsNothing);
  });

  testWidgets('Home Care Paket Khusus ticket shows VA copy, QRIS PNG, and Pembayaran Berhasil',
      (WidgetTester tester) async {
    final ticket = PendaftaranModel(
      noPendaftaran: 'ELN-20261206-001',
      noAntrean: 'A-01',
      namaAnak: 'Budi',
      nik: '123456',
      tanggalLahir: DateTime(2018, 5, 1),
      usiaTahun: 8,
      usiaBulan: 7,
      namaOrtu: 'Ibu Ani',
      noWhatsapp: '081234567890',
      alamat: 'Rajabasa',
      patokanMaps: 'Dekat Masjid',
      lokasiTindakan: 'Di Rumah (Home Visit / Home Care)',
      namaPaket: 'Paket Khusus (Bayi)',
      totalBiaya: 1200000,
      namaDokter: 'Dr. Andrianus Mooy (HaloDr Mooy)',
      tanggalTindakan: DateTime(2026, 12, 7),
      sesiWaktu: 'Sesi Pagi (08:00 - 12:00 WIB)',
      catatanMedis: '',
      virtualAccount: '8808 2478 1018 0001',
      bankName: 'BCA Virtual Account',
      metodePembayaran: 'QRIS',
      isPaid: false,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TiketPembayaranScreen(
          daftarPendaftaran: [ticket],
          onStatusUpdated: () {},
          onGoToDaftar: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Download QRIS (PNG)'), findsOneWidget);
    expect(find.text('Saya Sudah Bayar'), findsOneWidget);

    await tester.ensureVisible(find.text('Saya Sudah Bayar'));
    await tester.tap(find.text('Saya Sudah Bayar'));
    await tester.pumpAndSettle();

    expect(find.text('Pembayaran Berhasil'), findsOneWidget);
    await tester.tap(find.text('Lihat E-Tiket Antrean'));
    await tester.pumpAndSettle();
    expect(find.text('PEMBAYARAN BERHASIL • LUNAS'), findsOneWidget);
  });

  testWidgets('Responsive layout fits 320px narrow phone screen without overflow',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'elnara_current_user': '{"id":"cust-1","role":"customer","namaLengkap":"Ibu Ani","username":"ibuani","password":"1234","noWhatsapp":"08123456789"}',
    });
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const ElnaraApp());
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    final closePoster = find.byIcon(Icons.close_rounded);
    if (closePoster.evaluate().isNotEmpty) {
      await tester.tap(closePoster.first, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(find.text('Daftar Sunat Online Sekarang'), findsOneWidget);
    expect(find.textContaining('Daftar Sunat Online Sekarang (Klinik / Rumah)'), findsNothing);

    await tester.tap(find.text('Paket & Biaya'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Katalog Paket & Tarif Sunat'), findsOneWidget);

    await tester.tap(find.text('Daftar'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Formulir Pendaftaran Sunat'), findsOneWidget);

    await tester.ensureVisible(find.text('Pilih Tanggal Lahir...'));
    await tester.tap(find.text('Pilih Tanggal Lahir...'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Pilih Tanggal Lahir Anak'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Tiket'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tiket & Pembayaran'), findsOneWidget);
  });
}
