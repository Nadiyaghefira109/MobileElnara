import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'elnara_data.dart';
import 'staff_portal.dart';
import 'ticket_downloader.dart';

export 'elnara_data.dart';

void main() {
  runApp(const ElnaraApp());
}

bool _isStaffPortalUrl(String? routeName) {
  final name = (routeName ?? '').toLowerCase();
  if (name == '/staff' ||
      name == '/admin' ||
      name == '/dokter' ||
      name == '/login' ||
      name.startsWith('/staff?') ||
      name.startsWith('/admin?') ||
      name.startsWith('/dokter?')) {
    return true;
  }
  final path = Uri.base.path.toLowerCase();
  final frag = Uri.base.fragment.toLowerCase();
  final portal = (Uri.base.queryParameters['portal'] ?? '').toLowerCase();
  return path.endsWith('/staff') ||
      path.endsWith('/admin') ||
      path.endsWith('/dokter') ||
      frag == '/staff' ||
      frag == 'staff' ||
      frag == '/admin' ||
      frag == 'admin' ||
      frag == '/dokter' ||
      frag == 'dokter' ||
      portal == 'staff' ||
      portal == 'admin' ||
      portal == 'dokter';
}

class ElnaraApp extends StatelessWidget {
  const ElnaraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rumah Sunat Elnara',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final clampedScaler = mq.textScaler.clamp(
          minScaleFactor: 0.85,
          maxScaleFactor: 1.15,
        );
        return MediaQuery(
          data: mq.copyWith(textScaler: clampedScaler),
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1D4ED8), // Royal Blue
          primary: const Color(0xFF1D4ED8),
          secondary: const Color(0xFF0284C7), // Sky Blue
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        fontFamily: 'sans-serif',
      ),
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => MainNavigationScreen(
            openAuthOnStart: _isStaffPortalUrl(settings.name),
          ),
        );
      },
    );
  }
}

// ============================================================================
// MAIN NAVIGATION CONTROLLER (4 WORKING TABS + UNIFIED AUTH PORTAL)
// ============================================================================
class MainNavigationScreen extends StatefulWidget {
  final bool openAuthOnStart;

  const MainNavigationScreen({super.key, this.openAuthOnStart = false});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with WidgetsBindingObserver {
  int _currentIndex = 0;

  final List<PaketModel> _daftarPaket = ElnaraDefaults.daftarPaket;
  static const PaketModel _programSosialPaket = ElnaraDefaults.programSosialPaket;
  final List<DokterModel> _daftarDokter = List<DokterModel>.from(ElnaraDefaults.daftarDokter);

  // Data Pendaftaran & Antrean (Tersinkron ke SharedPreferences)
  final List<PendaftaranModel> _daftarPendaftaran = [];
  PendaftaranModel? _activePendaftaran;
  int _antreanCounter = 0;
  String _antreanBerjalan = 'A-00';
  int _unreadAdminNotif = 0;

  PosterConfigModel _posterConfig = PosterConfigModel();
  List<BerandaSlideModel> _berandaSlides = BerandaSlideModel.defaultSlides();
  bool _posterShownOnce = false;
  bool _authOpenedOnStart = false;
  bool _showingPaymentPrompt = false;

  AppAccountModel? _currentUser;
  StaffProfileModel _adminProfile = StaffProfileModel.defaultAdmin();
  StaffProfileModel _dokterProfile = StaffProfileModel.defaultDokter();

  // Pre-selection dari tab lain ke tab daftar
  PaketModel? _selectedPaketForForm;
  DokterModel? _selectedDokterForForm;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSavedState(showPosterIfFirst: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadSavedState(showPosterIfFirst: false, fromResume: true);
    }
  }

  Future<void> _loadSavedState({bool showPosterIfFirst = false, bool fromResume = false}) async {
    final loaded = await ElnaraStorage.loadPendaftaran();
    final savedCounter = await ElnaraStorage.loadCounter(fallback: loaded.length);
    final savedRunning = await ElnaraStorage.loadAntreanBerjalan();
    final savedUnread = await ElnaraStorage.loadUnreadNotif();
    final poster = await ElnaraStorage.loadPosterConfig();
    final slides = await ElnaraStorage.loadBerandaSlides();
    final currentUser = await ElnaraStorage.loadCurrentUser();
    final adminP = await ElnaraStorage.loadStaffProfile('admin');
    final dokterP = await ElnaraStorage.loadStaffProfile('dokter');
    final pendingPaymentNo = await ElnaraStorage.loadPendingExternalPayment();
    final ackPaidIds = await ElnaraStorage.loadAcknowledgedPaidIds();

    if (!mounted) return;
    setState(() {
      _unreadAdminNotif = savedUnread;
      _posterConfig = poster;
      _berandaSlides = slides;
      _currentUser = currentUser;
      _adminProfile = adminP;
      _dokterProfile = dokterP;
      _daftarPendaftaran
        ..clear()
        ..addAll(loaded);
      _activePendaftaran = _daftarPendaftaran.isNotEmpty ? _daftarPendaftaran.first : null;
      _antreanCounter = savedCounter;
      _antreanBerjalan = savedRunning;
    });

    if (widget.openAuthOnStart && !_authOpenedOnStart && currentUser == null) {
      _authOpenedOnStart = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _openAuthScreen(
            noticeMessage: 'Silakan masuk atau registrasi akun Customer, Dokter, atau Admin.',
          );
        }
      });
      return;
    }

    final isCustomerMode = currentUser?.role != 'admin' && currentUser?.role != 'dokter';
    if (isCustomerMode && !_showingPaymentPrompt) {
      PendaftaranModel? newlyPaid;
      for (final p in _daftarPendaftaran) {
        if (p.isPaid && !ackPaidIds.contains(p.noPendaftaran)) {
          newlyPaid = p;
          break;
        }
      }
      if (newlyPaid != null) {
        final paidTicket = newlyPaid;
        _showingPaymentPrompt = true;
        await ElnaraStorage.markPaidAcknowledged(paidTicket.noPendaftaran);
        if (pendingPaymentNo == paidTicket.noPendaftaran) {
          await ElnaraStorage.setPendingExternalPayment(null);
        }
        if (mounted) {
          setState(() => _currentIndex = 3);
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (!mounted) return;
            await showPembayaranBerhasilDialog(context, paidTicket);
            _showingPaymentPrompt = false;
          });
        } else {
          _showingPaymentPrompt = false;
        }
        return;
      }

      if (fromResume && pendingPaymentNo != null) {
        PendaftaranModel? pendingTicket;
        for (final p in _daftarPendaftaran) {
          if (p.noPendaftaran == pendingPaymentNo && !p.isPaid) {
            pendingTicket = p;
            break;
          }
        }
        if (pendingTicket != null) {
          final target = pendingTicket;
          _showingPaymentPrompt = true;
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (!mounted) return;
            await _showPendingExternalPaymentCheckDialog(target);
            _showingPaymentPrompt = false;
          });
          return;
        }
      }
    }

    if (showPosterIfFirst &&
        !_posterShownOnce &&
        _posterConfig.isActive &&
        currentUser?.role != 'admin' &&
        currentUser?.role != 'dokter') {
      _posterShownOnce = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showOpeningPosterDialog();
      });
    }
  }

  Future<void> _showPendingExternalPaymentCheckDialog(PendaftaranModel p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.payments_rounded, color: Color(0xFF1D4ED8)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Konfirmasi Pembayaran',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        content: Text(
          'Anda baru saja kembali setelah mengakses pembayaran ${p.metodePembayaran} untuk ${p.noPendaftaran}. Apakah pembayaran Anda sudah berhasil dilakukan?',
          style: const TextStyle(fontSize: 12.5, height: 1.45, color: Color(0xFF334155)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Belum'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF15803D),
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Sudah Dibayar', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        p.isPaid = true;
        _currentIndex = 3;
      });
      await _saveState();
      await ElnaraStorage.setPendingExternalPayment(null);
      await ElnaraStorage.markPaidAcknowledged(p.noPendaftaran);
      if (mounted) {
        await showPembayaranBerhasilDialog(context, p);
      }
    }
  }

  Future<void> _saveState() async {
    await ElnaraStorage.savePendaftaranState(
      daftar: _daftarPendaftaran,
      counter: _antreanCounter,
      antreanBerjalan: _antreanBerjalan,
      unreadNotif: _unreadAdminNotif,
    );
  }

  String get _nextQueueCode => 'A-${(_antreanCounter + 1).toString().padLeft(2, '0')}';

  Future<void> _openAuthScreen({
    String? noticeMessage,
    bool initialRegisterMode = false,
    PaketModel? pendingPaket,
    DokterModel? pendingDokter,
    bool goToDaftarAfterCustomerLogin = false,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (authCtx) => StaffPortalRootScreen(
          noticeMessage: noticeMessage,
          initialRegisterMode: initialRegisterMode,
          initialRegisterRole: 'customer',
          onOpenCustomerSite: () => Navigator.of(authCtx).pop(),
          onAuthenticated: (account) async {
            if (Navigator.of(authCtx).canPop()) {
              Navigator.of(authCtx).pop();
            }
            await _loadSavedState(showPosterIfFirst: false);
            if (!mounted) return;
            setState(() {
              _currentUser = account;
              if (account.role == 'customer' && goToDaftarAfterCustomerLogin) {
                if (pendingPaket != null) _selectedPaketForForm = pendingPaket;
                if (pendingDokter != null) _selectedDokterForForm = pendingDokter;
                _currentIndex = 2;
              }
            });
          },
        ),
      ),
    );
  }

  Future<void> _promptLoginRequiredForDaftar({
    PaketModel? pendingPaket,
    DokterModel? pendingDokter,
  }) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0B1E3D), Color(0xFF1E3A8A), Color(0xFF1D4ED8)],
                    ),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: 0,
                        top: 0,
                        child: InkWell(
                          onTap: () => Navigator.pop(ctx, 'cancel'),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close_rounded, color: Colors.white, size: 17),
                          ),
                        ),
                      ),
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF38BDF8), width: 2.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF38BDF8).withValues(alpha: 0.45),
                                    blurRadius: 14,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.lock_person_rounded,
                                color: Color(0xFF1D4ED8),
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Harus Login Terlebih Dahulu',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Akses Pendaftaran Sunat Online',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Color(0xFFBFDBFE), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  child: Column(
                    children: [
                      const Text(
                        'Untuk mengisi formulir pendaftaran sunat, Anda harus login terlebih dahulu. Silakan login atau registrasi akun customer baru.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, height: 1.45, color: Color(0xFF334155)),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: const Text(
                          '✨ Setelah login, Anda langsung masuk ke formulir pendaftaran',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.pop(ctx, 'register'),
                              icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Registrasi', style: TextStyle(fontWeight: FontWeight.w800)),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF15803D),
                                side: const BorderSide(color: Color(0xFF15803D), width: 1.5),
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => Navigator.pop(ctx, 'login'),
                              icon: const Icon(Icons.login_rounded, size: 17),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Login', style: TextStyle(fontWeight: FontWeight.w900)),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1D4ED8),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!mounted) return;
    if (choice == 'login') {
      await _openAuthScreen(
        noticeMessage: 'Anda harus login terlebih dahulu sebelum melakukan pendaftaran sunat online.',
        initialRegisterMode: false,
        pendingPaket: pendingPaket,
        pendingDokter: pendingDokter,
        goToDaftarAfterCustomerLogin: true,
      );
    } else if (choice == 'register') {
      await _openAuthScreen(
        noticeMessage: 'Silakan registrasi akun customer terlebih dahulu untuk melanjutkan pendaftaran.',
        initialRegisterMode: true,
        pendingPaket: pendingPaket,
        pendingDokter: pendingDokter,
        goToDaftarAfterCustomerLogin: true,
      );
    }
  }

  Future<void> _logoutCurrentUser() async {
    await ElnaraStorage.saveCurrentUser(null);
    if (!mounted) return;
    setState(() {
      _currentUser = null;
      _currentIndex = 0;
    });
    await _loadSavedState(showPosterIfFirst: false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Anda telah keluar dari akun.'),
        backgroundColor: Color(0xFF475569),
      ),
    );
  }

  void _navigateToDaftar({PaketModel? paket, DokterModel? dokter}) {
    if (_currentUser == null) {
      _promptLoginRequiredForDaftar(pendingPaket: paket, pendingDokter: dokter);
      return;
    }
    setState(() {
      _selectedPaketForForm = paket;
      _selectedDokterForForm = dokter;
      _currentIndex = 2; // Pindah ke tab pendaftaran (4 tab: 0=Beranda, 1=Paket, 2=Daftar, 3=Tiket)
    });
  }

  void _onPendaftaranSuccess(PendaftaranModel baru) {
    setState(() {
      _antreanCounter++;
      _unreadAdminNotif++;
      _daftarPendaftaran.insert(0, baru);
      _activePendaftaran = baru;
      _currentIndex = 3; // Otomatis pindah ke tab Tiket
    });
    _saveState();
  }

  void _showOpeningPosterDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 400,
            maxHeight: MediaQuery.of(ctx).size.height * 0.84,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: (_posterConfig.imageBase64 != null && _posterConfig.imageBase64!.isNotEmpty)
                      ? Image.memory(
                          base64Decode(_posterConfig.imageBase64!),
                          width: double.infinity,
                          fit: BoxFit.contain,
                        )
                      : Image.asset(
                          'assets/images/poster_elnara.jpg',
                          width: double.infinity,
                          fit: BoxFit.contain,
                        ),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: InkWell(
                    onTap: () => Navigator.pop(ctx),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, color: Colors.white, size: 19),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser?.role == 'admin') {
      final activeAdmin = (_currentUser!.id != 'staff-admin')
          ? StaffProfileModel(
              role: 'admin',
              namaTampilan: _currentUser!.namaLengkap,
              username: _currentUser!.username,
              password: _currentUser!.password,
              fotoBase64: _adminProfile.fotoBase64,
            )
          : _adminProfile;
      return AdminPortalScreen(
        daftarPendaftaran: _daftarPendaftaran,
        antreanBerjalan: _antreanBerjalan,
        unreadNotif: _unreadAdminNotif,
        adminProfile: activeAdmin,
        posterConfig: _posterConfig,
        berandaSlides: _berandaSlides,
        onClearNotif: () async {
          setState(() => _unreadAdminNotif = 0);
          await ElnaraStorage.saveUnreadNotif(0);
        },
        onUpdate: (String? newRunningQueue) async {
          setState(() {
            if (newRunningQueue != null) _antreanBerjalan = newRunningQueue;
          });
          await ElnaraStorage.savePendaftaranState(
            daftar: _daftarPendaftaran,
            antreanBerjalan: _antreanBerjalan,
          );
        },
        onUpdateProfile: (updated) async {
          setState(() => _adminProfile = updated);
          await ElnaraStorage.saveStaffProfile(updated);
        },
        onUpdatePoster: (updated) async {
          setState(() => _posterConfig = updated);
          await ElnaraStorage.savePosterConfig(updated);
        },
        onUpdateSlides: (updated) async {
          setState(() => _berandaSlides = updated);
          await ElnaraStorage.saveBerandaSlides(updated);
        },
        onLogout: _logoutCurrentUser,
      );
    }

    if (_currentUser?.role == 'dokter') {
      final activeDokter = (_currentUser!.id != 'staff-dokter')
          ? StaffProfileModel(
              role: 'dokter',
              namaTampilan: _currentUser!.namaLengkap,
              username: _currentUser!.username,
              password: _currentUser!.password,
              fotoBase64: _dokterProfile.fotoBase64,
            )
          : _dokterProfile;
      return DokterPortalScreen(
        daftarPendaftaran: _daftarPendaftaran,
        antreanBerjalan: _antreanBerjalan,
        unreadNotif: _unreadAdminNotif,
        dokterProfile: activeDokter,
        posterConfig: _posterConfig,
        onClearNotif: () async {
          setState(() => _unreadAdminNotif = 0);
          await ElnaraStorage.saveUnreadNotif(0);
        },
        onUpdate: (String? newRunningQueue) async {
          setState(() {
            if (newRunningQueue != null) _antreanBerjalan = newRunningQueue;
          });
          await ElnaraStorage.savePendaftaranState(
            daftar: _daftarPendaftaran,
            antreanBerjalan: _antreanBerjalan,
          );
        },
        onUpdateProfile: (updated) async {
          setState(() => _dokterProfile = updated);
          await ElnaraStorage.saveStaffProfile(updated);
        },
        onUpdatePoster: (updated) async {
          setState(() => _posterConfig = updated);
          await ElnaraStorage.savePosterConfig(updated);
        },
        onLogout: _logoutCurrentUser,
      );
    }

    final screens = [
      BerandaScreen(
        daftarPaket: _daftarPaket,
        daftarDokter: _daftarDokter,
        berandaSlides: _berandaSlides,
        nomorAntreanUser: _activePendaftaran?.noAntrean ?? 'A-00',
        antreanBerjalan: _antreanBerjalan,
        currentUser: _currentUser,
        onOpenAuth: () => _openAuthScreen(),
        onLogout: _logoutCurrentUser,
        onPilihPaket: (paket) => _navigateToDaftar(paket: paket),
        onGoToDaftar: () => _navigateToDaftar(),
        onGoToTiket: () => setState(() => _currentIndex = 3),
      ),
      PaketBiayaScreen(
        daftarPaket: _daftarPaket,
        programSosialPaket: _programSosialPaket,
        onPilihPaket: (paket) => _navigateToDaftar(paket: paket),
      ),
      PendaftaranScreen(
        daftarPaket: _daftarPaket,
        programSosialPaket: _programSosialPaket,
        daftarDokter: _daftarDokter,
        daftarPendaftaran: _daftarPendaftaran,
        preselectedPaket: _selectedPaketForForm,
        preselectedDokter: _selectedDokterForForm,
        currentUser: _currentUser,
        nextNoAntrean: _nextQueueCode,
        nextUrutan: _antreanCounter + 1,
        onSuccess: _onPendaftaranSuccess,
      ),
      TiketPembayaranScreen(
        daftarPendaftaran: _daftarPendaftaran,
        onStatusUpdated: () {
          setState(() {});
          _saveState();
        },
        onGoToDaftar: () => _navigateToDaftar(),
      ),
    ];

    final safeIndex = _currentIndex.clamp(0, screens.length - 1);

    return Scaffold(
      body: screens[safeIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: safeIndex,
          onTap: (index) {
            if (index == 2 && _currentUser == null) {
              _promptLoginRequiredForDaftar();
              return;
            }
            setState(() => _currentIndex = index);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF1D4ED8), // Royal Blue Sesuai Website
          unselectedItemColor: const Color(0xFF94A3B8),
          selectedFontSize: 11,
          unselectedFontSize: 10,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.style_outlined),
              activeIcon: Icon(Icons.style_rounded),
              label: 'Paket & Biaya',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.edit_note_rounded),
              activeIcon: Icon(Icons.edit_note_sharp),
              label: 'Daftar',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.confirmation_number_outlined),
              activeIcon: Icon(Icons.confirmation_number_rounded),
              label: 'Tiket',
            ),
          ],
        ),
      ),
    );
  }

}

// ============================================================================
// TOP BAR INFO KHAS WEBSITE (RAJABASA, BUKA SETIAP HARI & TOMBOL LOGIN TERPADU)
// ============================================================================
Widget buildWebsiteTopBar(
  BuildContext context, {
  AppAccountModel? currentUser,
  VoidCallback? onOpenAuth,
  VoidCallback? onLogout,
}) {
  return Container(
    width: double.infinity,
    color: const Color(0xFF0B1E3D), // Deep Space Navy sesuai warna latar logo Elnara
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    child: Row(
      children: [
        const Icon(Icons.location_on, color: Colors.lightBlueAccent, size: 12),
        const SizedBox(width: 4),
        const Expanded(
          child: Text(
            'Rajabasa Raya, Bandar Lampung | Buka Setiap Hari: 07.00 - 21.00 WIB',
            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (onOpenAuth != null) ...[
          const SizedBox(width: 8),
          if (currentUser == null)
            InkWell(
              onTap: onOpenAuth,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0EA5E9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.login_rounded, size: 12, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'Login',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            InkWell(
              onTap: onLogout,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF15803D),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_rounded, size: 12, color: Colors.white),
                    const SizedBox(width: 4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 86),
                      child: Text(
                        currentUser.namaLengkap,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.logout_rounded, size: 11, color: Color(0xFFDCFCE7)),
                  ],
                ),
              ),
            ),
        ],
      ],
    ),
  );
}

// ============================================================================
// 1. HALAMAN BERANDA (TEMA PLANET & CELESTIAL SPACE SESUAI GAMBAR 2)
// ============================================================================
class BerandaScreen extends StatelessWidget {
  final List<PaketModel> daftarPaket;
  final List<DokterModel> daftarDokter;
  final List<BerandaSlideModel> berandaSlides;
  final String nomorAntreanUser;
  final String antreanBerjalan;
  final AppAccountModel? currentUser;
  final VoidCallback? onOpenAuth;
  final VoidCallback? onLogout;
  final Function(PaketModel) onPilihPaket;
  final VoidCallback onGoToDaftar;
  final VoidCallback onGoToTiket;

  const BerandaScreen({
    super.key,
    required this.daftarPaket,
    required this.daftarDokter,
    required this.berandaSlides,
    required this.nomorAntreanUser,
    required this.antreanBerjalan,
    this.currentUser,
    this.onOpenAuth,
    this.onLogout,
    required this.onPilihPaket,
    required this.onGoToDaftar,
    required this.onGoToTiket,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: true,
        child: Column(
          children: [
            // Header atas tetap diam (sticky) saat halaman di-scroll ke bawah
            buildWebsiteTopBar(
              context,
              currentUser: currentUser,
              onOpenAuth: onOpenAuth,
              onLogout: onLogout,
            ),
            _buildSpaceNavbar(context),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _AutoImageSliderSection(slides: berandaSlides),
                    _buildHeroPlanetSection(context),
                    _buildPanduanSesi(),
                    _buildAlurPendaftaranRapi(),
                    _buildProfilDokterKlinikSection(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  // Navbar dengan logo astronot & planet (Khusus Customer)
  Widget _buildSpaceNavbar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF1D4ED8), width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0EA5E9).withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo_elnara.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'RUMAH SUNAT ',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0B1E3D),
                        ),
                      ),
                      Text(
                        'ELNARA',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0EA5E9),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'KLINIK EL MEDIKA • SUNAT TANPA SUNTIK',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Button Nomor Antrean (Otomatis sesuai antrean pendaftaran user & dikelola Admin)
          InkWell(
            onTap: onGoToTiket,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF93C5FD)),
              ),
              child: Row(
                children: [
                  const Text('🪐', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 5),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Antrean',
                        style: TextStyle(fontSize: 8.5, color: Color(0xFF475569), fontWeight: FontWeight.bold),
                      ),
                      Text(
                        nomorAntreanUser,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  // Hero Section Tema Space Navy & Sky Blue + Bintang Putih Bergerak (Selaras Logo Elnara)
  Widget _buildHeroPlanetSection(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0B1E3D), // Deep Space Navy (warna lingkaran logo)
            Color(0xFF1D4ED8), // Royal Blue
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            const Positioned.fill(child: _AnimatedStarfieldBackground()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Elemen unik planet, bintang & roket yang bergerak-gerak sesuai tema logo
                  const _AnimatedSpaceElements(),
                  const SizedBox(height: 8),

                  // Headline Utama Selaras Warna Logo
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        height: 1.25,
                      ),
                      children: [
                        TextSpan(
                          text: 'Khitan Nyaman, ',
                          style: TextStyle(color: Colors.white),
                        ),
                        TextSpan(
                          text: 'Bebas Rasa Takut ',
                          style: TextStyle(color: Color(0xFF38BDF8)),
                        ),
                        TextSpan(
                          text: '& Cepat Sembuh.',
                          style: TextStyle(color: Color(0xFFFACC15)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Deskripsi
                  const Text(
                    'Selamat datang di Rumah Sunat Elnara (Klinik El Medika Rajabasa Raya). Menghadirkan pengalaman sunat modern yang aman, estetik, nyaman, dan ramah anak.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFFDBEAFE),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3 Keunggulan Utama Badges (Tema Glassmorphic Space)
                  Row(
                    children: [
                      _buildFeatureBadge('🎯', 'Tanpa Jahit', const Color(0xFF38BDF8)),
                      const SizedBox(width: 8),
                      _buildFeatureBadge('🚿', 'Bebas Mandi', const Color(0xFF34D399)),
                      const SizedBox(width: 8),
                      _buildFeatureBadge('🏡', 'Bisa di Rumah', const Color(0xFFFACC15)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tombol CTA Daftar Sekarang (Sky Blue & Kuning Bintang)
                  ElevatedButton(
                    onPressed: onGoToDaftar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0EA5E9),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 4,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.edit_calendar_rounded, size: 18),
                        SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Daftar Sunat Online Sekarang',
                              maxLines: 1,
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildFeatureBadge(String emoji, String text, Color accent) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withOpacity(0.55), width: 1.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  // Panduan Alur & Sesi Layanan
  Widget _buildPanduanSesi() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'JADWAL PRAKTIK KLINIK',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1E293B),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Setiap Hari • 07:00 - 21:00 WIB',
                    style: TextStyle(fontSize: 10, color: Colors.blue),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '☀️ Praktek Pagi',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '08:00 - 12:00 WIB',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
                      ),
                      Text('Dr. Andrianus Mooy', style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🌙 Praktek Sore - Malam',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF15803D),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '15:00 - 21:00 WIB',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
                      ),
                      Text('Anak, Dewasa & Homecare', style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Alur Pendaftaran Rapi 1 Baris Horizontal
  Widget _buildAlurPendaftaranRapi() {
    const steps = [
      {'num': '1', 'emoji': '🪐', 'title': 'Pilih Paket', 'sub': 'Klinik / Rumah'},
      {'num': '2', 'emoji': '📝', 'title': 'Isi Formulir', 'sub': 'Data & Jadwal'},
      {'num': '3', 'emoji': '💬', 'title': 'Konfirmasi WA', 'sub': 'Kirim E-Tiket'},
      {'num': '4', 'emoji': '✅', 'title': 'Verifikasi', 'sub': 'Siap Tindakan'},
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFBFDBFE)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('🚀', style: TextStyle(fontSize: 15)),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'ALUR PENDAFTARAN SUNAT ONLINE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0B1E3D),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: steps.asMap().entries.map((entry) {
              final idx = entry.key;
              final s = entry.value;
              final isLast = idx == steps.length - 1;
              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Color(0xFF0B1E3D), Color(0xFF1D4ED8)],
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  s['num']!,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10.5),
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(s['emoji']!, style: const TextStyle(fontSize: 15)),
                            const SizedBox(height: 3),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                s['title']!,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                              ),
                            ),
                            const SizedBox(height: 1),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                s['sub']!,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                style: const TextStyle(fontSize: 8.5, color: Color(0xFF64748B)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!isLast)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2),
                        child: Icon(Icons.chevron_right_rounded, size: 14, color: Color(0xFF93C5FD)),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // Profil Dokter, Jadwal Praktek & Layanan Klinik (Dipindah dari Menu Jadwal Dokter ke Beranda)
  Widget _buildProfilDokterKlinikSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('👨‍⚕️', style: TextStyle(fontSize: 16)),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'PROFIL DOKTER & JADWAL KLINIK',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0B1E3D),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: const Row(
              children: [
                Text('🩺', style: TextStyle(fontSize: 22)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Seluruh dokter sunat Rumah Sunat Elnara memiliki Surat Tanda Registrasi (STR) aktif dan tersertifikasi penanganan ramah anak.',
                    style: TextStyle(fontSize: 11, color: Color(0xFF14532D), height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          ...daftarDokter.map((doc) => Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1D4ED8).withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF0B1E3D), Color(0xFF1D4ED8)],
                        ),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
                      ),
                      child: Row(
                        children: [
                          doc.id == 1
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.asset(
                                    'assets/images/dokter_mooy.jpg',
                                    width: 72,
                                    height: 88,
                                    fit: BoxFit.cover,
                                    alignment: Alignment.topCenter,
                                  ),
                                )
                              : Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Center(child: Text('👨‍⚕️', style: TextStyle(fontSize: 34))),
                                ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  doc.nama,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  doc.spesialisasi,
                                  style: const TextStyle(fontSize: 11, color: Color(0xFFBFDBFE)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.location_on_rounded, size: 16, color: Color(0xFFEF4444)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Lokasi Praktek: ${doc.str}',
                                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Hari Bertugas', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                      const SizedBox(height: 2),
                                      Text(doc.hari, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 6,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: Text('Jam Praktek Pagi & Sore-Malam', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                      ),
                                      const SizedBox(height: 2),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          '${doc.jamPagi} • ${doc.jamSore}',
                                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Tentang Dokter & Klinik:',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Color(0xFF0B1E3D)),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Berpengalaman menangani sunat modern anak, bayi, dewasa, pasien gemuk, fimosis, serta layanan dokter umum di Klinik El Medika Rajabasa Raya dengan pendekatan ramah, profesional, dan nyaman.',
                            style: TextStyle(fontSize: 11, color: Color(0xFF475569), height: 1.45),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),

          const Text(
            'LAYANAN MEDIS KLINIK EL MEDIKA',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Color(0xFF0B1E3D), letterSpacing: 0.4),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildClinicServiceBox('🩹', 'Sunat\nModern', const Color(0xFFEFF6FF), const Color(0xFF1D4ED8)),
              const SizedBox(width: 6),
              _buildClinicServiceBox('🦴', 'Suntik\nSendi', const Color(0xFFFEF2F2), const Color(0xFFDC2626)),
              const SizedBox(width: 6),
              _buildClinicServiceBox('💧', 'Infus\nMedis', const Color(0xFFF0FDF4), const Color(0xFF15803D)),
              const SizedBox(width: 6),
              _buildClinicServiceBox('🩺', 'Bedah\nMinor', const Color(0xFFFAF5FF), const Color(0xFF7E22CE)),
              const SizedBox(width: 6),
              _buildClinicServiceBox('🏡', 'Home\ncare', const Color(0xFFFFF7ED), const Color(0xFFEA580C)),
            ],
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0B1E3D),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Icon(Icons.verified_user_rounded, color: Color(0xFFFACC15), size: 20),
                      SizedBox(height: 4),
                      Text('Pelayanan\nProfesional', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Icon(Icons.groups_rounded, color: Color(0xFF38BDF8), size: 20),
                      SizedBox(height: 4),
                      Text('Ramah &\nTerpercaya', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Icon(Icons.location_on_rounded, color: Color(0xFF34D399), size: 20),
                      SizedBox(height: 4),
                      Text('Lokasi\nStrategis', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClinicServiceBox(String emoji, String title, Color bg, Color fg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: fg.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: fg, height: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

// ============================================================================
// SLIDE GAMBAR OTOMATIS BERANDA (DIKELOLA ADMIN, BERGANTI OTOMATIS)
// ============================================================================
class _AutoImageSliderSection extends StatefulWidget {
  final List<BerandaSlideModel> slides;

  const _AutoImageSliderSection({required this.slides});

  @override
  State<_AutoImageSliderSection> createState() => _AutoImageSliderSectionState();
}

class _AutoImageSliderSectionState extends State<_AutoImageSliderSection>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _autoController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _autoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _advanceSlide();
          if (mounted) _autoController.forward(from: 0);
        }
      });
    if (widget.slides.length > 1) {
      _autoController.forward();
    }
  }

  void _advanceSlide() {
    if (!mounted || widget.slides.length <= 1 || !_pageController.hasClients) return;
    final next = (_currentPage + 1) % widget.slides.length;
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  @override
  void didUpdateWidget(covariant _AutoImageSliderSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.slides.length != oldWidget.slides.length ||
        (widget.slides.isNotEmpty &&
            oldWidget.slides.isNotEmpty &&
            widget.slides.first.id != oldWidget.slides.first.id)) {
      _currentPage = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
      _autoController.stop();
      if (widget.slides.length > 1) {
        _autoController.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _autoController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 210,
          width: double.infinity,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: widget.slides.length,
                onPageChanged: (idx) {
                  setState(() => _currentPage = idx);
                  if (widget.slides.length > 1) {
                    _autoController.forward(from: 0);
                  }
                },
                itemBuilder: (_, idx) {
                  final s = widget.slides[idx];
                  if (s.imageBase64 != null && s.imageBase64!.isNotEmpty) {
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.memory(
                          base64Decode(s.imageBase64!),
                          fit: BoxFit.cover,
                        ),
                        if (s.judul.isNotEmpty || s.subjudul.isNotEmpty)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(14, 24, 14, 22),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.65),
                                  ],
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (s.judul.isNotEmpty)
                                    Text(
                                      s.judul,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  if (s.subjudul.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      s.subjudul,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 11),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  }

                  if (s.fallbackAsset != null && s.fallbackAsset!.isNotEmpty) {
                    return Image.asset(
                      s.fallbackAsset!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    );
                  }

                  return Container(color: const Color(0xFF0B1E3D));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 2. HALAMAN PAKET & BIAYA (LENGKAP SEMUA PAKET)
// ============================================================================
class PaketBiayaScreen extends StatelessWidget {
  final List<PaketModel> daftarPaket;
  final PaketModel programSosialPaket;
  final Function(PaketModel) onPilihPaket;

  const PaketBiayaScreen({
    super.key,
    required this.daftarPaket,
    required this.programSosialPaket,
    required this.onPilihPaket,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Paket & Tarif Sunat', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: const Row(
                children: [
                  Text('🪐', style: TextStyle(fontSize: 20)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tersedia 3 paket utama (Hemat, Premium, Khusus) + Program Sosial GRATIS untuk yatim piatu & tidak mampu.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF1E3A8A)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...daftarPaket.map((paket) => _buildFullCard(context, paket)),
            _buildFullCard(context, programSosialPaket, isSocial: true),
          ],
        ),
      ),
    );
  }


  Widget _buildFullCard(BuildContext context, PaketModel paket, {bool isSocial = false}) {
    final formattedHarga = paket.harga == 0
        ? 'GRATIS'
        : 'Rp ${paket.harga.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSocial ? const Color(0xFFF0FDF4) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isSocial ? const Color(0xFF86EFAC) : const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    paket.badge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formattedHarga,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            paket.nama,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 4),
          Text(
            paket.metode,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0284C7)),
          ),
          const SizedBox(height: 6),
          Text(
            paket.deskripsi,
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), height: 1.35),
          ),
          const SizedBox(height: 12),
          const Text('Fasilitas & Benefit Termasuk:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          ...paket.fasilitas.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(f, style: const TextStyle(fontSize: 11, color: Color(0xFF334155))),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton(
              onPressed: () => onPilihPaket(paket),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D4ED8),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Pilih Paket Ini & Isi Formulir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }

}

// ============================================================================
// 3. HALAMAN PENDAFTARAN LENGKAP
// (NAMA, UMUR, TGL LAHIR, JADWAL, KLINIK/RUMAH, PAKET, DOKTER)
// ============================================================================
class PendaftaranScreen extends StatefulWidget {
  final List<PaketModel> daftarPaket;
  final PaketModel programSosialPaket;
  final List<DokterModel> daftarDokter;
  final List<PendaftaranModel> daftarPendaftaran;
  final PaketModel? preselectedPaket;
  final DokterModel? preselectedDokter;
  final AppAccountModel? currentUser;
  final String nextNoAntrean;
  final int nextUrutan;
  final Function(PendaftaranModel) onSuccess;

  const PendaftaranScreen({
    super.key,
    required this.daftarPaket,
    required this.programSosialPaket,
    required this.daftarDokter,
    required this.daftarPendaftaran,
    this.preselectedPaket,
    this.preselectedDokter,
    this.currentUser,
    required this.nextNoAntrean,
    required this.nextUrutan,
    required this.onSuccess,
  });

  @override
  State<PendaftaranScreen> createState() => _PendaftaranScreenState();
}

class _PendaftaranScreenState extends State<PendaftaranScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namaAnakController = TextEditingController();
  final _nikController = TextEditingController();
  final _beratController = TextEditingController();
  final _tinggiController = TextEditingController();
  final _namaOrtuController = TextEditingController();
  final _waController = TextEditingController();
  final _alamatController = TextEditingController();
  final _patokanMapsController = TextEditingController();
  final _catatanController = TextEditingController();

  DateTime? _tanggalLahir;
  int _usiaTahun = 0;
  int _usiaBulan = 0;

  DateTime _tanggalTindakan = DateTime.now().add(const Duration(days: 1));
  String _sesiWaktu = 'Sesi Pagi (08:00 - 12:00 WIB)';
  String _lokasiTindakan = 'Di Klinik (Rumah Sunat Elnara)'; // Pilihan: Klinik / Rumah
  String _metodePembayaran = 'Bayar di Tempat';
  String _selectedBank = 'BCA Virtual Account';

  static const Map<String, String> _bankVaPrefixes = {
    'BCA Virtual Account': '8808',
    'BNI Virtual Account': '8810',
    'BRI Virtual Account': '8888',
    'Mandiri Virtual Account': '8900',
  };

  bool get _isHomeCarePaketKhusus =>
      _selectedPaket?.id == 3 && isHomeCareLocation(_lokasiTindakan);

  String _buildVaNumber(String bank, int urutan) {
    final prefix = _bankVaPrefixes[bank] ?? '8808';
    return '$prefix 2478 1018 ${urutan.toString().padLeft(4, '0')}';
  }

  // Sub-opsi Paket Khusus (dapat dicentang lebih dari 1 kategori)
  static const List<Map<String, dynamic>> _opsiKhusus = [
    {'nama': 'Bayi', 'harga': 1200000},
    {'nama': 'Perbaikan', 'harga': 1500000},
    {'nama': 'Fimosis', 'harga': 1700000},
    {'nama': 'Gemuk', 'harga': 1700000},
    {'nama': 'Dewasa', 'harga': 2000000},
  ];
  final List<String> _selectedKategoriKhusus = ['Bayi'];

  int get _hargaKhusus {
    if (_selectedKategoriKhusus.isEmpty) return 1200000;
    int maxHarga = 0;
    for (final op in _opsiKhusus) {
      if (_selectedKategoriKhusus.contains(op['nama'])) {
        final h = op['harga'] as int;
        if (h > maxHarga) maxHarga = h;
      }
    }
    return maxHarga == 0 ? 1200000 : maxHarga;
  }

  String get _kategoriKhususLabel => _opsiKhusus
      .map((op) => op['nama'] as String)
      .where((nama) => _selectedKategoriKhusus.contains(nama))
      .join(', ');

  PaketModel? _selectedPaket;
  DokterModel? _selectedDokter;

  @override
  void initState() {
    super.initState();
    _selectedPaket = widget.preselectedPaket ?? widget.daftarPaket.first;
    _selectedDokter = widget.preselectedDokter ?? widget.daftarDokter.first;
    _syncLokasiByPaket();

    // Kosongkan form di awal dan muat draft otomatis jika pengguna pernah mengisi data
    _loadDraft();

    _namaAnakController.addListener(_saveDraft);
    _nikController.addListener(_saveDraft);
    _beratController.addListener(_saveDraft);
    _tinggiController.addListener(_saveDraft);
    _namaOrtuController.addListener(_saveDraft);
    _waController.addListener(_saveDraft);
    _alamatController.addListener(_saveDraft);
    _patokanMapsController.addListener(_saveDraft);
    _catatanController.addListener(_saveDraft);
  }

  @override
  void didUpdateWidget(covariant PendaftaranScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.preselectedPaket != null && widget.preselectedPaket?.id != oldWidget.preselectedPaket?.id) {
      setState(() {
        _selectedPaket = widget.preselectedPaket;
        _syncLokasiByPaket();
      });
    }
    if (widget.preselectedDokter != null && widget.preselectedDokter?.id != oldWidget.preselectedDokter?.id) {
      setState(() {
        _selectedDokter = widget.preselectedDokter;
      });
    }
    if (widget.currentUser?.id != oldWidget.currentUser?.id && widget.currentUser != null) {
      if (_namaOrtuController.text.trim().isEmpty) {
        _namaOrtuController.text = widget.currentUser!.namaLengkap;
      }
      if (_waController.text.trim().isEmpty && widget.currentUser!.noWhatsapp.isNotEmpty) {
        _waController.text = widget.currentUser!.noWhatsapp;
      }
    }
  }

  void _syncLokasiByPaket() {
    if (_selectedPaket?.id != 3) {
      _lokasiTindakan = 'Di Klinik (Rumah Sunat Elnara)';
    }
    if (!_isHomeCarePaketKhusus) {
      _metodePembayaran = 'Bayar di Tempat';
    }
  }

  int get _effectiveHarga {
    if (_selectedPaket?.id == 3) return _hargaKhusus;
    return _selectedPaket?.harga ?? 0;
  }

  Map<String, int> _buildDateCounts() {
    final counts = <String, int>{};
    for (final p in widget.daftarPendaftaran) {
      final key = '${p.tanggalTindakan.year}-${p.tanggalTindakan.month}-${p.tanggalTindakan.day}';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  int _countForDate(DateTime d) {
    final key = '${d.year}-${d.month}-${d.day}';
    return _buildDateCounts()[key] ?? 0;
  }

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _namaAnakController.text = prefs.getString('draft_nama_anak') ?? '';
      _nikController.text = prefs.getString('draft_nik') ?? '';
      _beratController.text = prefs.getString('draft_berat') ?? '';
      _tinggiController.text = prefs.getString('draft_tinggi') ?? '';
      final savedNamaOrtu = prefs.getString('draft_nama_ortu') ?? '';
      final savedWa = prefs.getString('draft_wa') ?? '';
      _namaOrtuController.text = savedNamaOrtu.isNotEmpty
          ? savedNamaOrtu
          : (widget.currentUser?.namaLengkap ?? '');
      _waController.text = savedWa.isNotEmpty
          ? savedWa
          : (widget.currentUser?.noWhatsapp ?? '');
      _alamatController.text = prefs.getString('draft_alamat') ?? '';
      _patokanMapsController.text = prefs.getString('draft_patokan_maps') ?? '';
      _catatanController.text = prefs.getString('draft_catatan') ?? '';

      final savedLahir = prefs.getString('draft_tgl_lahir');
      if (savedLahir != null && savedLahir.isNotEmpty) {
        final parsed = DateTime.tryParse(savedLahir);
        if (parsed != null) {
          _hitungUmur(parsed, save: false);
        }
      }

      if (widget.preselectedPaket == null) {
        final savedLokasi = prefs.getString('draft_lokasi');
        if (savedLokasi != null && _selectedPaket?.id == 3) {
          _lokasiTindakan = savedLokasi;
        }
      }

      final savedKategoriList = prefs.getStringList('draft_kategori_khusus');
      if (savedKategoriList != null && savedKategoriList.isNotEmpty) {
        _selectedKategoriKhusus
          ..clear()
          ..addAll(savedKategoriList);
      }

      final savedSesi = prefs.getString('draft_sesi');
      if (savedSesi != null) _sesiWaktu = savedSesi;

      final savedTglTindakan = prefs.getString('draft_tgl_tindakan');
      if (savedTglTindakan != null) {
        final parsedT = DateTime.tryParse(savedTglTindakan);
        if (parsedT != null) _tanggalTindakan = parsedT;
      }

      final savedMetode = prefs.getString('draft_metode_bayar');
      final savedBank = prefs.getString('draft_bank_name');
      if (savedBank != null && _bankVaPrefixes.containsKey(savedBank)) {
        _selectedBank = savedBank;
      }
      if (savedMetode != null && _isHomeCarePaketKhusus &&
          (savedMetode == 'Bayar di Tempat' || savedMetode == 'Via Bank' || savedMetode == 'QRIS')) {
        _metodePembayaran = savedMetode;
      } else {
        _metodePembayaran = 'Bayar di Tempat';
      }
    });
  }

  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('draft_nama_anak', _namaAnakController.text);
    await prefs.setString('draft_nik', _nikController.text);
    await prefs.setString('draft_berat', _beratController.text);
    await prefs.setString('draft_tinggi', _tinggiController.text);
    await prefs.setString('draft_nama_ortu', _namaOrtuController.text);
    await prefs.setString('draft_wa', _waController.text);
    await prefs.setString('draft_alamat', _alamatController.text);
    await prefs.setString('draft_patokan_maps', _patokanMapsController.text);
    await prefs.setString('draft_catatan', _catatanController.text);
    await prefs.setString('draft_tgl_lahir', _tanggalLahir?.toIso8601String() ?? '');
    await prefs.setString('draft_lokasi', _lokasiTindakan);
    await prefs.setStringList('draft_kategori_khusus', _selectedKategoriKhusus);
    await prefs.setString('draft_metode_bayar', _metodePembayaran);
    await prefs.setString('draft_bank_name', _selectedBank);
    await prefs.setString('draft_sesi', _sesiWaktu);
    await prefs.setString('draft_tgl_tindakan', _tanggalTindakan.toIso8601String());
  }

  Future<void> _clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in [
      'draft_nama_anak',
      'draft_nik',
      'draft_berat',
      'draft_tinggi',
      'draft_nama_ortu',
      'draft_wa',
      'draft_alamat',
      'draft_patokan_maps',
      'draft_catatan',
      'draft_tgl_lahir',
      'draft_lokasi',
      'draft_kategori_khusus',
      'draft_metode_bayar',
      'draft_sesi',
      'draft_tgl_tindakan',
    ]) {
      await prefs.remove(key);
    }
  }

  void _hitungUmur(DateTime lahir, {bool save = true}) {
    final now = DateTime.now();
    int tahun = now.year - lahir.year;
    int bulan = now.month - lahir.month;
    if (now.day < lahir.day) {
      bulan--;
    }
    if (bulan < 0) {
      tahun--;
      bulan += 12;
    }
    setState(() {
      _tanggalLahir = lahir;
      _usiaTahun = tahun;
      _usiaBulan = bulan;
    });
    if (save) _saveDraft();
  }

  Future<void> _pilihTanggalLahir() async {
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 350),
          child: _SpaceDatePickerModal(
            title: 'Pilih Tanggal Lahir Anak',
            emoji: '🎂',
            initialDate: _tanggalLahir ?? DateTime(2017, 1, 1),
            firstDate: DateTime(1960),
            lastDate: DateTime.now(),
          ),
        ),
      ),
    );
    if (picked != null) {
      _hitungUmur(picked);
    }
  }

  Future<void> _pilihTanggalTindakan() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 350),
          child: _SpaceDatePickerModal(
            title: 'Pilih Tanggal Pelaksanaan Sunat',
            emoji: '🪐',
            initialDate: _tanggalTindakan.isBefore(today) ? today : _tanggalTindakan,
            firstDate: today,
            lastDate: today.add(const Duration(days: 60)),
            dateCounts: _buildDateCounts(),
            maxPerDay: 5,
          ),
        ),
      ),
    );
    if (picked != null) {
      setState(() {
        _tanggalTindakan = picked;
      });
      _saveDraft();
    }
  }

  void _submitPendaftaran() {
    if (!_formKey.currentState!.validate()) return;
    if (_tanggalLahir == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih tanggal lahir anak')),
      );
      return;
    }
    if (_selectedPaket?.id == 3 && _selectedKategoriKhusus.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan centang minimal 1 kategori Paket Khusus')),
      );
      return;
    }

    if (_countForDate(_tanggalTindakan) >= 5) {
      final tgl = '${_tanggalTindakan.day}-${_tanggalTindakan.month}-${_tanggalTindakan.year}';
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Row(
            children: [
              Icon(Icons.event_busy_rounded, color: Color(0xFFD97706)),
              SizedBox(width: 8),
              Expanded(
                child: Text('Jadwal Tanggal Penuh', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
          content: Text(
            'Mohon maaf Bapak/Ibu, kuota tindakan pada tanggal $tgl sudah penuh (maksimal 5 pasien per hari). Silakan pilih tanggal lain yang masih tersedia. Terima kasih atas pengertiannya.',
            style: const TextStyle(fontSize: 12.5, height: 1.4),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D4ED8), foregroundColor: Colors.white),
              child: const Text('Pilih Tanggal Lain'),
            ),
          ],
        ),
      );
      return;
    }

    final urutanStr = widget.nextUrutan.toString().padLeft(3, '0');
    final isKhusus = _selectedPaket?.id == 3;
    final kategoriStr = _kategoriKhususLabel;
    final namaPaketFinal = isKhusus ? 'Paket Khusus ($kategoriStr)' : _selectedPaket!.nama;

    const effectiveMetode = 'Bayar di Tempat';
    final effectiveBankName = effectiveMetode == 'Via Bank'
        ? _selectedBank
        : (effectiveMetode == 'QRIS' ? 'QRIS Elnara' : 'Bayar di Tempat');
    final effectiveMetodeLabel = effectiveMetode == 'Via Bank'
        ? 'Via Bank ($_selectedBank)'
        : effectiveMetode;
    final vaNumber = _buildVaNumber(_selectedBank, widget.nextUrutan);

    final pendaftaranBaru = PendaftaranModel(
      noPendaftaran: 'ELN-${DateTime.now().year}${DateTime.now().month.toString().padLeft(2, '0')}${DateTime.now().day.toString().padLeft(2, '0')}-$urutanStr',
      noAntrean: widget.nextNoAntrean,
      namaAnak: _namaAnakController.text.trim(),
      nik: _nikController.text.trim(),
      tanggalLahir: _tanggalLahir!,
      usiaTahun: _usiaTahun,
      usiaBulan: _usiaBulan,
      beratBadan: _beratController.text.trim(),
      tinggiBadan: _tinggiController.text.trim(),
      namaOrtu: _namaOrtuController.text.trim(),
      noWhatsapp: _waController.text.trim(),
      alamat: _alamatController.text.trim(),
      patokanMaps: isHomeCareLocation(_lokasiTindakan) ? _patokanMapsController.text.trim() : '',
      lokasiTindakan: _lokasiTindakan,
      namaPaket: namaPaketFinal,
      kategoriKhusus: isKhusus ? kategoriStr : '',
      totalBiaya: _effectiveHarga,
      namaDokter: _selectedDokter!.nama,
      tanggalTindakan: _tanggalTindakan,
      sesiWaktu: _sesiWaktu,
      catatanMedis: _catatanController.text.trim(),
      virtualAccount: vaNumber,
      bankName: effectiveBankName,
      metodePembayaran: effectiveMetodeLabel,
      isPaid: false,
    );

    _clearDraft();
    widget.onSuccess(pendaftaranBaru);
  }

  @override
  Widget build(BuildContext context) {
    final isPaketKhusus = _selectedPaket?.id == 3;
    final isHomeCare = isHomeCareLocation(_lokasiTindakan);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Formulir Pendaftaran Sunat', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner Info Pendaftaran
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Row(
                  children: [
                    Text('📝', style: TextStyle(fontSize: 22)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Pilih paket terlebih dahulu. Paket Hemat, Premium, dan Program Sosial hanya melayani Di Klinik. Untuk layanan Di Rumah (Home Care), silakan pilih Paket Khusus.',
                        style: TextStyle(fontSize: 11, color: Color(0xFF1E3A8A)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // --------------------------------------------------------------
              // SEKSI 1: PILIH PAKET DULU -> TAMPILKAN LOKASI KLINIK / HOMECARE
              // --------------------------------------------------------------
              const Text(
                '1. PILIHAN PAKET & LOKASI TINDAKAN',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(height: 10),

              _buildSelectorCard(
                emoji: _paketEmoji(_selectedPaket),
                label: 'Paket Sunat Pilihan',
                title: _selectedPaket?.nama ?? 'Pilih Paket',
                subtitle: _selectedPaket != null
                    ? '${_formatRupiah(_effectiveHarga)} • ${_selectedPaket!.badge}'
                    : '',
                onTap: _showPaketPicker,
              ),
              const SizedBox(height: 12),

              if (isPaketKhusus) ...[
                // Checklist Kategori Paket Khusus (Multi-pilih, disusun ke bawah)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Centang Kategori Paket Khusus (bisa lebih dari 1):',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Color(0xFF0B1E3D)),
                      ),
                      const SizedBox(height: 8),
                      Column(
                        children: _opsiKhusus.map((op) {
                          final nama = op['nama'] as String;
                          final harga = op['harga'] as int;
                          final active = _selectedKategoriKhusus.contains(nama);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Material(
                              color: active ? const Color(0xFF1D4ED8) : const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    if (_selectedKategoriKhusus.contains(nama)) {
                                      _selectedKategoriKhusus.remove(nama);
                                    } else {
                                      _selectedKategoriKhusus.add(nama);
                                    }
                                  });
                                  _saveDraft();
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: active ? const Color(0xFF1D4ED8) : const Color(0xFFCBD5E1)),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        active ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                                        size: 17,
                                        color: active ? Colors.white : const Color(0xFF64748B),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          nama,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.bold,
                                            color: active ? Colors.white : const Color(0xFF0F172A),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      if (_selectedKategoriKhusus.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Dipilih (${_selectedKategoriKhusus.length}): $_kategoriKhususLabel • Biaya: ${_formatRupiah(_hargaKhusus)}',
                          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF1D4ED8)),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                const Text(
                  'Pilih Lokasi Tindakan:',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildLocationChoice(
                        icon: '🏥',
                        title: 'Di Klinik',
                        subtitle: 'Rumah Sunat Elnara Rajabasa',
                        isSelected: !isHomeCare,
                        onTap: () {
                          setState(() {
                            _lokasiTindakan = 'Di Klinik (Rumah Sunat Elnara)';
                            _metodePembayaran = 'Bayar di Tempat';
                          });
                          _saveDraft();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildLocationChoice(
                        icon: '🏠',
                        title: 'Di Rumah (Home Care)',
                        subtitle: 'Tim medis datang ke rumah',
                        isSelected: isHomeCare,
                        onTap: () {
                          setState(() => _lokasiTindakan = 'Di Rumah (Home Visit / Home Care)');
                          _saveDraft();
                        },
                      ),
                    ),
                  ],
                ),
              ] else ...[
                // Lokasi Terkunci Khusus Di Klinik untuk Hemat, Premium, & Program Sosial
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: const Row(
                    children: [
                      Text('🏥', style: TextStyle(fontSize: 20)),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lokasi Tindakan: Di Klinik (Rumah Sunat Elnara)',
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Color(0xFF166534)),
                            ),
                            Text(
                              'Paket ini khusus dilakukan di Klinik El Medika Rajabasa Raya.',
                              style: TextStyle(fontSize: 10, color: Color(0xFF15803D)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // --------------------------------------------------------------
              // SEKSI 2: DATA IDENTITAS ANAK
              // --------------------------------------------------------------
              const Text(
                '2. DATA IDENTITAS ANAK',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _namaAnakController,
                decoration: _inputDecoration('Nama Lengkap Anak', Icons.person),
                validator: (val) => val == null || val.isEmpty ? 'Nama anak wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _nikController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration('NIK Anak (Sesuai KK/KIA)', Icons.credit_card),
              ),
              const SizedBox(height: 12),

              // Tanggal Lahir & Kalkulasi Umur Otomatis
              InkWell(
                onTap: _pilihTanggalLahir,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.cake_outlined, color: Color(0xFF2563EB), size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Tanggal Lahir Anak', style: TextStyle(fontSize: 10, color: Colors.grey)),
                            Text(
                              _tanggalLahir == null
                                  ? 'Pilih Tanggal Lahir...'
                                  : '${_tanggalLahir!.day}-${_tanggalLahir!.month}-${_tanggalLahir!.year}',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Usia: $_usiaTahun Thn $_usiaBulan Bln',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Berat Badan & Tinggi Badan (Opsional)
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _beratController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('Berat Badan kg (Opsional)', Icons.monitor_weight_outlined),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _tinggiController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('Tinggi Badan cm (Opsional)', Icons.height_rounded),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // --------------------------------------------------------------
              // SEKSI 3: DATA ORANG TUA / WALI
              // --------------------------------------------------------------
              const Text(
                '3. DATA ORANG TUA / WALI',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _namaOrtuController,
                decoration: _inputDecoration('Nama Orang Tua / Wali', Icons.supervisor_account),
                validator: (val) => val == null || val.isEmpty ? 'Nama orang tua wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _waController,
                keyboardType: TextInputType.phone,
                decoration: _inputDecoration('Nomor WhatsApp Aktif (Notifikasi Tiket)', Icons.phone),
                validator: (val) => val == null || val.isEmpty ? 'Nomor WhatsApp wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _alamatController,
                minLines: 1,
                maxLines: 3,
                textAlignVertical: TextAlignVertical.center,
                decoration: _inputDecoration('Alamat Domisili Lengkap', Icons.home),
                validator: (val) => val == null || val.isEmpty ? 'Alamat wajib diisi' : null,
              ),
              if (isHomeCare) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _patokanMapsController,
                  decoration: _inputDecoration('Patokan Lokasi Rumah (Contoh: Dekat Masjid / Gang Mawar)', Icons.location_on_outlined),
                  validator: (val) => val == null || val.isEmpty ? 'Patokan lokasi wajib diisi untuk Home Care' : null,
                ),
                const SizedBox(height: 6),
                const Text(
                  'ℹ️ Link Google Maps / Share Location dapat dikirimkan langsung setelah klik Konfirmasi WA.',
                  style: TextStyle(fontSize: 10.5, color: Color(0xFF1D4ED8), fontStyle: FontStyle.italic),
                ),
              ],
              const SizedBox(height: 20),

              // --------------------------------------------------------------
              // SEKSI 4: JADWAL & KUOTA HARIAN (MAKS 5/HARI)
              // --------------------------------------------------------------
              const Text(
                '4. JADWAL TINDAKAN (MAKS 5 PASIEN/HARI)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(height: 10),

              InkWell(
                onTap: _pilihTanggalTindakan,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.calendar_month_rounded, color: Color(0xFF1D4ED8), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Tanggal Pelaksanaan Sunat', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                            const SizedBox(height: 2),
                            Text(
                              '${_tanggalTindakan.day}-${_tanggalTindakan.month}-${_tanggalTindakan.year}',
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Ubah',
                          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              const Text(
                'Pilih Sesi Waktu Pelayanan:',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildLocationChoice(
                      icon: '☀️',
                      title: 'Sesi Pagi',
                      subtitle: '08:00 - 12:00 WIB',
                      isSelected: _sesiWaktu == 'Sesi Pagi (08:00 - 12:00 WIB)',
                      onTap: () {
                        setState(() => _sesiWaktu = 'Sesi Pagi (08:00 - 12:00 WIB)');
                        _saveDraft();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildLocationChoice(
                      icon: '🌙',
                      title: 'Sesi Sore / Malam',
                      subtitle: '15:00 - 21:00 WIB',
                      isSelected: _sesiWaktu == 'Sesi Sore / Malam (15:00 - 21:00 WIB)',
                      onTap: () {
                        setState(() => _sesiWaktu = 'Sesi Sore / Malam (15:00 - 21:00 WIB)');
                        _saveDraft();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _catatanController,
                maxLines: 2,
                decoration: _inputDecoration('Catatan Riwayat Medis / Alergi (Opsional)', Icons.note_alt_outlined),
              ),
              const SizedBox(height: 20),

              // --------------------------------------------------------------
              // SEKSI 5: METODE PEMBAYARAN
              // (Bayar di Tempat untuk umum; Bayar di Tempat / Via Bank / QRIS khusus Paket Khusus Home Care)
              // --------------------------------------------------------------
              const Text(
                '5. METODE PEMBAYARAN',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8)),
              ),
              const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF93C5FD), width: 1.3),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1D4ED8).withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(child: Text('💵', style: TextStyle(fontSize: 22))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Metode Pembayaran',
                              style: TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Bayar di Tempat',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isHomeCare
                                  ? 'Pembayaran dilakukan di tempat saat tim medis tiba di rumah'
                                  : 'Pembayaran hanya dilakukan di tempat saat datang ke Klinik El Medika',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'DI TEMPAT',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF15803D)),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // Tombol Submit
              ElevatedButton(
                onPressed: _submitPendaftaran,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 4,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Daftar', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildPaymentMethodOption({
    required String value,
    required String emoji,
    required String title,
    required String subtitle,
  }) {
    final selected = _metodePembayaran == value;
    return Material(
      color: selected ? const Color(0xFFEFF6FF) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () {
          setState(() => _metodePembayaran = value);
          _saveDraft();
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? const Color(0xFF1D4ED8) : const Color(0xFFCBD5E1),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selected ? Colors.white : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Text(emoji, style: const TextStyle(fontSize: 20))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: selected ? const Color(0xFF1E3A8A) : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 10.5, color: Color(0xFF475569)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                color: selected ? const Color(0xFF1D4ED8) : const Color(0xFF94A3B8),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _paketEmoji(PaketModel? p) {
    switch (p?.id) {
      case 1:
        return '⚡';
      case 2:
        return '🪐';
      case 3:
        return '👶';
      case 4:
        return '🏡';
      case 5:
        return '🩹';
      case 6:
      case 7:
        return '🩺';
      case 8:
        return '🚀';
      case 9:
        return '🤝';
      default:
        return '🪐';
    }
  }

  String _formatRupiah(int harga) {
    if (harga == 0) return 'GRATIS';
    final str = harga.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $str';
  }


  Widget _buildSelectorCard({
    required String emoji,
    required String label,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF93C5FD), width: 1.3),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1D4ED8).withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Pilih', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8))),
                  SizedBox(width: 2),
                  Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF1D4ED8)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  void _showPaketPicker() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 8)),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('🪐', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Pilih Paket Sunat',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.pop(ctx),
                        borderRadius: BorderRadius.circular(20),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Termasuk bius tanpa jarum suntik & kontrol pasca tindakan.',
                    style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 12),
                  ...[...widget.daftarPaket, widget.programSosialPaket].map((paket) {
                    final selected = _selectedPaket?.id == paket.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedPaket = paket;
                            _syncLokasiByPaket();
                          });
                          _saveDraft();
                          Navigator.pop(ctx);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: selected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? const Color(0xFF1D4ED8) : const Color(0xFFE2E8F0),
                              width: selected ? 1.8 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFFBFDBFE)),
                                ),
                                child: Center(child: Text(_paketEmoji(paket), style: const TextStyle(fontSize: 19))),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      paket.nama,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: selected ? const Color(0xFF1E3A8A) : const Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFDBEAFE),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            paket.badge,
                                            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                                          ),
                                        ),
                                        Text(
                                          _formatRupiah(paket.harga),
                                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                color: selected ? const Color(0xFF1D4ED8) : const Color(0xFF94A3B8),
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildLocationChoice({
    required String icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? const Color(0xFF1D4ED8) : const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 9.5, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }


  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
      prefixIcon: Icon(icon, size: 18, color: const Color(0xFF2563EB)),
      prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 38),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
      ),
    );
  }

}

// ============================================================================
// 5. HALAMAN PEMBAYARAN (QR CODE / VIRTUAL ACCOUNT) & TIKET ANTREAN
// ============================================================================
class TiketPembayaranScreen extends StatefulWidget {
  final List<PendaftaranModel> daftarPendaftaran;
  final VoidCallback onStatusUpdated;
  final VoidCallback onGoToDaftar;

  const TiketPembayaranScreen({
    super.key,
    required this.daftarPendaftaran,
    required this.onStatusUpdated,
    required this.onGoToDaftar,
  });

  @override
  State<TiketPembayaranScreen> createState() => _TiketPembayaranScreenState();
}

class _TiketPembayaranScreenState extends State<TiketPembayaranScreen> {
  final Map<String, GlobalKey> _ticketKeys = {};
  final Map<String, GlobalKey> _qrisKeys = {};

  GlobalKey _getTicketKey(String noPendaftaran) {
    return _ticketKeys.putIfAbsent(noPendaftaran, () => GlobalKey());
  }

  GlobalKey _getQrisKey(String noPendaftaran) {
    return _qrisKeys.putIfAbsent(noPendaftaran, () => GlobalKey());
  }

  Future<void> _salinVirtualAccount(PendaftaranModel p) async {
    final cleanVa = p.virtualAccount.replaceAll(' ', '');
    await Clipboard.setData(ClipboardData(text: cleanVa));
    await ElnaraStorage.setPendingExternalPayment(p.noPendaftaran);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nomor Virtual Account $cleanVa disalin! Setelah transfer & kembali ke aplikasi, status akan dikonfirmasi.'),
        backgroundColor: const Color(0xFF1D4ED8),
      ),
    );
  }

  Future<void> _unduhQrisPng(PendaftaranModel p) async {
    try {
      final key = _getQrisKey(p.noPendaftaran);
      final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sedang menyiapkan gambar QRIS, silakan coba sesaat lagi.'),
            backgroundColor: Color(0xFFD97706),
          ),
        );
        return;
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final Uint8List pngBytes = byteData.buffer.asUint8List();

      final fileName = 'QRIS-${p.noPendaftaran}.png';
      final downloaded = await downloadTicketPng(pngBytes, fileName);
      await ElnaraStorage.setPendingExternalPayment(p.noPendaftaran);

      if (!mounted) return;
      if (downloaded) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('QRIS ${p.noPendaftaran} berhasil disimpan sebagai gambar PNG (Pictures/Elnara)!'),
            backgroundColor: const Color(0xFF15803D),
          ),
        );
      } else {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Text(
              'Gambar QRIS PNG (${p.noPendaftaran})',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(pngBytes),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Gambar QRIS PNG siap! Simpan atau scan gambar ini lewat aplikasi pembayaran Anda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
                  ),
                ],
              ),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan gambar QRIS PNG: $e'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  Future<void> _tandaiPembayaranBerhasil(PendaftaranModel p) async {
    setState(() {
      p.isPaid = true;
    });
    widget.onStatusUpdated();
    await ElnaraStorage.setPendingExternalPayment(null);
    await ElnaraStorage.markPaidAcknowledged(p.noPendaftaran);
    if (!mounted) return;
    await showPembayaranBerhasilDialog(context, p);
  }

  Future<void> _unduhTiketPng(PendaftaranModel p) async {
    try {
      final key = _getTicketKey(p.noPendaftaran);
      final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sedang menyiapkan gambar tiket, silakan coba sesaat lagi.'),
            backgroundColor: Color(0xFFD97706),
          ),
        );
        return;
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final Uint8List pngBytes = byteData.buffer.asUint8List();

      final fileName = 'ETiket-${p.noPendaftaran}-${p.noAntrean}.png';
      final downloaded = await downloadTicketPng(pngBytes, fileName);

      if (!mounted) return;
      if (downloaded) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('E-Tiket ${p.namaAnak} (${p.noAntrean}) berhasil diunduh sebagai PNG!'),
            backgroundColor: const Color(0xFF15803D),
          ),
        );
      } else {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Text(
              'E-Tiket PNG (${p.noAntrean})',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(pngBytes),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Gambar E-Tiket PNG siap! Anda dapat melakukan screenshot atau simpan gambar ini sebagai bukti antrean.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
                  ),
                ],
              ),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuat gambar PNG tiket: $e'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  String _formatHarga(int totalBiaya) {
    return totalBiaya.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
  String _buildTiketWaTemplate(PendaftaranModel p) {
    final tgl = '${p.tanggalTindakan.day}-${p.tanggalTindakan.month}-${p.tanggalTindakan.year}';
    final hargaStr = p.totalBiaya == 0
        ? 'GRATIS (Program Sosial)'
        : 'Rp ${p.totalBiaya.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
    final statusBayar = p.isPaid ? 'LUNAS (${p.metodePembayaran})' : 'Bayar di Tempat (${p.metodePembayaran})';
    final bbTb = (p.beratBadan.isNotEmpty || p.tinggiBadan.isNotEmpty)
        ? 'BB / TB          : ${p.beratBadan.isEmpty ? '-' : '${p.beratBadan} kg'} / ${p.tinggiBadan.isEmpty ? '-' : '${p.tinggiBadan} cm'}\n'
        : '';
    final homeCareLine = isHomeCareLocation(p.lokasiTindakan)
        ? 'Patokan Rumah    : ${p.patokanMaps.isEmpty ? '-' : p.patokanMaps}\n'
          'Share Lokasi Maps: (Saya lampirkan link Google Maps lokasi rumah di chat ini)\n'
        : '';

    return '*KONFIRMASI TIKET RUMAH SUNAT ELNARA*\n'
        'No. Pendaftaran  : ${p.noPendaftaran}\n'
        'No. Antrean      : ${p.noAntrean}\n'
        'Nama Pasien Anak : ${p.namaAnak}\n'
        'Usia Pasien      : ${p.usiaTahun} Tahun ${p.usiaBulan} Bulan\n'
        '$bbTb'
        'Nama Ortu / Wali : ${p.namaOrtu}\n'
        'Nomor WhatsApp   : ${p.noWhatsapp}\n'
        'Lokasi Tindakan  : ${p.lokasiTindakan}\n'
        'Paket Pilihan    : ${p.namaPaket}\n'
        'Dokter Bertugas  : ${p.namaDokter}\n'
        'Jadwal & Sesi    : $tgl • ${p.sesiWaktu}\n'
        'Alamat Pasien    : ${p.alamat}\n'
        '$homeCareLine'
        'Metode Pembayaran: ${p.metodePembayaran}\n'
        'Total Biaya      : $hargaStr\n'
        'Status Pembayaran: $statusBayar\n\n'
        'Mohon konfirmasi pendaftaran & info rekening / pembayaran di tempat. Terima kasih.';
  }

  Future<void> _kirimKonfirmasiWhatsApp(PendaftaranModel p) async {
    final pesan = _buildTiketWaTemplate(p);
    await Clipboard.setData(ClipboardData(text: pesan));
    final uri = Uri.parse('https://wa.me/6285783323019?text=${Uri.encodeComponent(pesan)}');
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Template pesan tiket disalin. Silakan tempel ke WhatsApp 0857-8332-3019.'),
          backgroundColor: Color(0xFF15803D),
        ),
      );
    }
  }

  Future<void> _kirimBatalWhatsApp(PendaftaranModel p) async {
    final pesan = '*KONFIRMASI PEMBATALAN PENDAFTARAN*\n'
        'No. Pendaftaran : ${p.noPendaftaran}\n'
        'No. Antrean     : ${p.noAntrean}\n'
        'Nama Pasien     : ${p.namaAnak}\n'
        'Nama Ortu/Wali  : ${p.namaOrtu}\n\n'
        'Mohon maaf, saya mengonfirmasi tidak jadi melanjutkan pendaftaran ini. Mohon dibantu hapus data antrean. Terima kasih.';
    await Clipboard.setData(ClipboardData(text: pesan));
    final uri = Uri.parse('https://wa.me/6285783323019?text=${Uri.encodeComponent(pesan)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Template pembatalan WA disiapkan & disalin ke clipboard.'),
        backgroundColor: Color(0xFFDC2626),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final tickets = widget.daftarPendaftaran;

    if (tickets.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Tiket & Pembayaran', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF0F172A),
          elevation: 1,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🪐', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                const Text(
                  'Belum Ada Pendaftaran Aktif',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Nomor antrean Anda saat ini masih A-00. Silakan isi formulir pendaftaran terlebih dahulu untuk mendapatkan nomor antrean dan metode pembayaran.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: widget.onGoToDaftar,
                  icon: const Icon(Icons.edit_document, size: 18),
                  label: const Text('Daftar Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D4ED8),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tickets.length > 1
              ? 'Daftar E-Tiket (${tickets.length} Pasien)'
              : (tickets.first.isPaid ? 'Tiket Antrean Pasien' : 'Pembayaran & Tiket Antrean'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 1,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              onPressed: widget.onGoToDaftar,
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 16, color: Color(0xFF1D4ED8)),
              label: const Text(
                'Daftar Lagi',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1D4ED8)),
              ),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFEFF6FF),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner tambah pendaftaran anak lain (misal anak kedua / anak tetangga)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.family_restroom_rounded, color: Color(0xFF1D4ED8), size: 22),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ingin Daftarkan Anak Lainnya?',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF1E3A8A)),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Tiket terbaru tampil paling atas, tiket sebelumnya tersimpan rapi di bawah.',
                          style: TextStyle(fontSize: 10.5, color: Color(0xFF334155)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: widget.onGoToDaftar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D4ED8),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('+ Daftar', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Render semua E-Tiket secara vertikal (terbaru paling atas, sebelumnya di bawah)
            for (int idx = 0; idx < tickets.length; idx++) ...[
              if (idx > 0) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      Expanded(child: Divider(color: Color(0xFFCBD5E1))),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          'E-TIKET PENDAFTARAN SEBELUMNYA',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF64748B),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Color(0xFFCBD5E1))),
                    ],
                  ),
                ),
              ],
              if (tickets.length > 1 && idx == 0) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D4ED8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '✨ E-TIKET TERBARU',
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
              tickets[idx].isPaid
                  ? _buildTiketAntreanSection(tickets[idx], _formatHarga(tickets[idx].totalBiaya))
                  : _buildPembayaranSection(tickets[idx], _formatHarga(tickets[idx].totalBiaya)),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }


  // ==========================================================================
  // TAMPILAN SETELAH DAFTAR: KONFIRMASI WA & PEMBAYARAN DI TEMPAT (KLINIK/RUMAH)
  // ==========================================================================
  Widget _buildPembayaranSection(PendaftaranModel p, String formattedHarga) {
    final isHomeCare = isHomeCareLocation(p.lokasiTindakan);
    final tgl = '${p.tanggalTindakan.day}-${p.tanggalTindakan.month}-${p.tanggalTindakan.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Kartu Ringkasan Pendaftaran & Nomor Antrean (siap capture PNG via RepaintBoundary)
        RepaintBoundary(
          key: _getTicketKey(p.noPendaftaran),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFBFDBFE), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                // Header Gradasi Space
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1E3A8A), Color(0xFF1D4ED8)],
                    ),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Text('🪐', style: TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.noPendaftaran,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                                  ),
                                  const Text(
                                    'E-Tiket Rumah Sunat Elnara',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: Color(0xFFBFDBFE), fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'ANTREAN: ${p.noAntrean}',
                          style: const TextStyle(color: Color(0xFF1D4ED8), fontWeight: FontWeight.w900, fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildTicketRow('Nama Pasien Anak', p.namaAnak),
                      _buildTicketRow('Usia Pasien', '${p.usiaTahun} Tahun ${p.usiaBulan} Bulan'),
                      if (p.beratBadan.isNotEmpty || p.tinggiBadan.isNotEmpty)
                        _buildTicketRow(
                          'Berat / Tinggi Badan',
                          '${p.beratBadan.isEmpty ? '-' : '${p.beratBadan} kg'} / ${p.tinggiBadan.isEmpty ? '-' : '${p.tinggiBadan} cm'}',
                        ),
                      _buildTicketRow('Nama Orang Tua / Wali', p.namaOrtu),
                      _buildTicketRow('Nomor WhatsApp', p.noWhatsapp),
                      _buildTicketRow('Lokasi Tindakan', p.lokasiTindakan),
                      _buildTicketRow('Paket Pilihan', p.namaPaket),
                      _buildTicketRow('Dokter Bertugas', p.namaDokter),
                      _buildTicketRow('Jadwal & Sesi', '$tgl • ${p.sesiWaktu}'),
                      _buildTicketRow('Alamat Pasien', p.alamat),
                      if (isHomeCare && p.patokanMaps.isNotEmpty)
                        _buildTicketRow('Patokan Lokasi', '${p.patokanMaps} (Kirim link Maps di WA)'),
                      _buildTicketRow('Metode Pembayaran', p.metodePembayaran),
                      _buildTicketRow('Total Biaya', p.totalBiaya == 0 ? 'GRATIS' : 'Rp $formattedHarga'),
                      const Divider(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Text(
                          isHomeCare
                              ? '🏡 Panggilan ke Rumah • Bayar di Tempat saat tim medis tiba'
                              : '🏥 Klinik El Medika Rajabasa Raya • Bayar di Tempat / Konfirmasi WA',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1E3A8A)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Info & Tombol Aksi: Konfirmasi WA + Unduh Tiket (PNG)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isHomeCare
                    ? 'Kirim E-Tiket ke WA Klinik atau Unduh PNG:'
                    : 'Kirim E-Tiket ke WA Klinik atau Unduh sebagai Bukti PNG:',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: ElevatedButton.icon(
                      onPressed: () => _kirimKonfirmasiWhatsApp(p),
                      icon: const Icon(Icons.chat_rounded, size: 17),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Konfirmasi WA',
                          maxLines: 1,
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 46),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 5,
                    child: OutlinedButton.icon(
                      onPressed: () => _unduhTiketPng(p),
                      icon: const Icon(Icons.download_rounded, size: 17),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Unduh Tiket',
                          maxLines: 1,
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1D4ED8),
                        side: const BorderSide(color: Color(0xFF1D4ED8), width: 1.5),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 46),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Center(
                child: TextButton.icon(
                  onPressed: () => _kirimBatalWhatsApp(p),
                  icon: const Icon(Icons.cancel_outlined, size: 15, color: Color(0xFFDC2626)),
                  label: const Text(
                    'Tidak Jadi / Batalkan Pendaftaran via WA',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFDC2626)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ==================================================================
        // KARTU PEMBAYARAN VIRTUAL ACCOUNT / QRIS (KHUSUS HOME CARE PAKET KHUSUS)
        // ==================================================================
        if (p.metodePembayaran.startsWith('Via Bank')) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF93C5FD), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🏦', style: TextStyle(fontSize: 19)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Transfer Virtual Account • ${p.bankName}',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Nomor Virtual Account', style: TextStyle(fontSize: 10, color: Color(0xFF475569))),
                            const SizedBox(height: 3),
                            Text(
                              p.virtualAccount,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Total Bayar: ${p.totalBiaya == 0 ? 'GRATIS' : 'Rp $formattedHarga'}',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1D4ED8)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => _salinVirtualAccount(p),
                        icon: const Icon(Icons.copy_rounded, size: 15),
                        label: const Text('Salin VA', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1D4ED8),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Salin nomor Virtual Account di atas lalu lakukan transfer dari aplikasi m-Banking Anda. Setelah kembali ke aplikasi, konfirmasi status pembayaran.',
                  style: TextStyle(fontSize: 10.5, color: Color(0xFF475569), height: 1.35),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _tandaiPembayaranBerhasil(p),
                    icon: const Icon(Icons.check_circle_rounded, size: 17),
                    label: const Text('Saya Sudah Bayar', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF15803D),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else if (p.metodePembayaran == 'QRIS') ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF93C5FD), width: 1.5),
            ),
            child: Column(
              children: [
                RepaintBoundary(
                  key: _getQrisKey(p.noPendaftaran),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B1E3D),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'QRIS • RUMAH SUNAT ELNARA',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'NMID: ID1026000833201 • Klinik El Medika',
                          style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 10),
                        CustomPaint(
                          size: const Size(150, 150),
                          painter: _QrCodePainter(seed: 'QRIS-ELNARA-${p.noPendaftaran}-${p.totalBiaya}'),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          p.totalBiaya == 0 ? 'GRATIS' : 'Rp $formattedHarga',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8)),
                        ),
                        Text(
                          'Order: ${p.noPendaftaran}',
                          style: const TextStyle(fontSize: 10, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _unduhQrisPng(p),
                        icon: const Icon(Icons.download_rounded, size: 17),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Download QRIS (PNG)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1D4ED8),
                          side: const BorderSide(color: Color(0xFF1D4ED8), width: 1.5),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _tandaiPembayaranBerhasil(p),
                        icon: const Icon(Icons.check_circle_rounded, size: 17),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Saya Sudah Bayar', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF15803D),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],

        // STATUS MENUNGGU KONFIRMASI ADMIN
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.hourglass_top_rounded, color: Color(0xFFD97706), size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Menunggu Pembayaran di Tempat & Konfirmasi Admin',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF92400E)),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Setelah pembayaran di tempat dikonfirmasi oleh Admin klinik, Tiket Antrean Digital beserta QR Check-in akan langsung tampil di sini.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF78350F), height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  // ==========================================================================
  // TAMPILAN SETELAH BAYAR: LANGSUNG TAMPILKAN TIKET ANTREAN DIGITAL
  // ==========================================================================
  Widget _buildTiketAntreanSection(PendaftaranModel p, String formattedHarga) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Banner Status Lunas
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF15803D), Color(0xFF16A34A)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.verified_rounded, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PEMBAYARAN BERHASIL • LUNAS',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Metode: ${p.metodePembayaran} • ${p.totalBiaya == 0 ? 'GRATIS' : 'Rp $formattedHarga'}',
                      style: const TextStyle(color: Color(0xFFDCFCE7), fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        const Text(
          'TIKET ANTREAN DIGITAL PASIEN',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
        ),
        const SizedBox(height: 10),

        RepaintBoundary(
          key: _getTicketKey(p.noPendaftaran),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Header Tiket
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Text('🪐', style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                p.noPendaftaran,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E3A8A)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1D4ED8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'NO ANTREAN: ${p.noAntrean}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),

                // Detail Pasien
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildTicketRow('Nama Pasien Anak', p.namaAnak),
                      _buildTicketRow('Usia Pasien', '${p.usiaTahun} Tahun ${p.usiaBulan} Bulan'),
                      if (p.beratBadan.isNotEmpty || p.tinggiBadan.isNotEmpty)
                        _buildTicketRow(
                          'Berat / Tinggi Badan',
                          '${p.beratBadan.isEmpty ? '-' : '${p.beratBadan} kg'} / ${p.tinggiBadan.isEmpty ? '-' : '${p.tinggiBadan} cm'}',
                        ),
                      _buildTicketRow('Nama Orang Tua / Wali', p.namaOrtu),
                      _buildTicketRow('Nomor WhatsApp', p.noWhatsapp),
                      _buildTicketRow('Lokasi Tindakan', p.lokasiTindakan),
                      _buildTicketRow('Paket Pilihan', p.namaPaket),
                      _buildTicketRow('Dokter Bertugas', p.namaDokter),
                      _buildTicketRow(
                        'Jadwal & Sesi',
                        '${p.tanggalTindakan.day}-${p.tanggalTindakan.month}-${p.tanggalTindakan.year} • ${p.sesiWaktu}',
                      ),
                      _buildTicketRow('Alamat Pasien', p.alamat),
                      if (isHomeCareLocation(p.lokasiTindakan) && p.patokanMaps.isNotEmpty)
                        _buildTicketRow('Patokan Lokasi', p.patokanMaps),
                      _buildTicketRow('Status Pembayaran', 'LUNAS (${p.metodePembayaran})'),
                      const Divider(height: 24),

                      // QR Code Check-in Tiket
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            CustomPaint(
                              size: const Size(110, 110),
                              painter: _QrCodePainter(seed: 'TIKET-${p.noPendaftaran}-${p.noAntrean}'),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${p.noPendaftaran} • ${p.noAntrean}',
                              style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 11.5),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Tunjukkan tiket antrean ini kepada petugas klinik saat kedatangan',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Konfirmasi via WhatsApp & Unduh PNG
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isHomeCareLocation(p.lokasiTindakan)
                    ? '🏡 Panggilan ke Rumah (Home Care)'
                    : '🏥 Konfirmasi Kehadiran ke WhatsApp Klinik',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: Color(0xFF166534)),
              ),
              const SizedBox(height: 4),
              Text(
                isHomeCareLocation(p.lokasiTindakan)
                    ? 'Kirim detail tiket & alamat rumah Anda langsung ke WhatsApp Admin Klinik agar tim medis segera menuju lokasi sesuai jadwal.'
                    : 'Klik Konfirmasi WA untuk mengirim detail tiket ke WhatsApp Klinik (0857-8332-3019) atau Unduh Tiket (PNG) untuk disimpan.',
                style: const TextStyle(fontSize: 11, color: Color(0xFF15803D), height: 1.4),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: ElevatedButton.icon(
                      onPressed: () => _kirimKonfirmasiWhatsApp(p),
                      icon: const Icon(Icons.chat_rounded, size: 17),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Konfirmasi WA',
                          maxLines: 1,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 46),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 5,
                    child: OutlinedButton.icon(
                      onPressed: () => _unduhTiketPng(p),
                      icon: const Icon(Icons.download_rounded, size: 17),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Unduh Tiket',
                          maxLines: 1,
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1D4ED8),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF1D4ED8), width: 1.5),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 46),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }


  Widget _buildTicketRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          ),
          const Text(': ', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          Expanded(
            flex: 6,
            child: Text(
              value,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
          ),
        ],
      ),
    );
  }

}

Future<void> showPembayaranBerhasilDialog(BuildContext context, PendaftaranModel p) async {
  final formattedHarga = p.totalBiaya == 0
      ? 'GRATIS'
      : 'Rp ${p.totalBiaya.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  await showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 24, offset: const Offset(0, 10)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF15803D), Color(0xFF16A34A)],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.verified_rounded, color: Colors.white, size: 46),
                    SizedBox(height: 8),
                    Text(
                      'Pembayaran Berhasil',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Terima kasih, pembayaran Anda telah diterima & lunas.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFDCFCE7), fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _buildSuccessRow('No. Pendaftaran', p.noPendaftaran),
                    _buildSuccessRow('No. Antrean', p.noAntrean),
                    _buildSuccessRow('Nama Pasien', p.namaAnak),
                    _buildSuccessRow('Metode Bayar', p.metodePembayaran),
                    _buildSuccessRow('Total Bayar', formattedHarga),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1D4ED8),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Lihat E-Tiket Antrean', style: TextStyle(fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _buildSuccessRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
        ),
        const Text(': ', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
        Expanded(
          flex: 6,
          child: Text(
            value,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
          ),
        ),
      ],
    ),
  );
}

/// Custom painter deterministik untuk menampilkan pola QR Code yang rapi tanpa dependensi eksternal.
class _QrCodePainter extends CustomPainter {
  final String seed;

  _QrCodePainter({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    const int gridCount = 21;
    final double cellSize = size.width / gridCount;
    final Paint darkPaint = Paint()..color = const Color(0xFF0F172A);
    final Paint whitePaint = Paint()..color = Colors.white;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), whitePaint);

    void drawFinder(int startRow, int startCol) {
      for (int r = 0; r < 7; r++) {
        for (int c = 0; c < 7; c++) {
          final isBorder = r == 0 || r == 6 || c == 0 || c == 6;
          final isCenter = r >= 2 && r <= 4 && c >= 2 && c <= 4;
          if (isBorder || isCenter) {
            canvas.drawRect(
              Rect.fromLTWH((startCol + c) * cellSize, (startRow + r) * cellSize, cellSize, cellSize),
              darkPaint,
            );
          }
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(0, gridCount - 7);
    drawFinder(gridCount - 7, 0);

    int hash = 0;
    for (int i = 0; i < seed.length; i++) {
      hash = (hash * 31 + seed.codeUnitAt(i)) & 0x7fffffff;
    }

    for (int r = 0; r < gridCount; r++) {
      for (int c = 0; c < gridCount; c++) {
        final inTopLeft = r < 8 && c < 8;
        final inTopRight = r < 8 && c >= gridCount - 8;
        final inBottomLeft = r >= gridCount - 8 && c < 8;
        if (inTopLeft || inTopRight || inBottomLeft) continue;

        final val = (hash ^ (r * 37 + c * 73) ^ (r * c * 13)) % 7;
        if (val < 3) {
          canvas.drawRect(
            Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize),
            darkPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrCodePainter oldDelegate) => oldDelegate.seed != seed;
}

// ============================================================================
// CUSTOM SPACE CALENDAR MODAL (PENGGANTI DATE PICKER BAWAAN)
// ============================================================================
class _SpaceDatePickerModal extends StatefulWidget {
  final String title;
  final String emoji;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final Map<String, int>? dateCounts;
  final int maxPerDay;

  const _SpaceDatePickerModal({
    required this.title,
    required this.emoji,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    this.dateCounts,
    this.maxPerDay = 999,
  });

  @override
  State<_SpaceDatePickerModal> createState() => _SpaceDatePickerModalState();
}

class _SpaceDatePickerModalState extends State<_SpaceDatePickerModal> {
  late DateTime _selectedDate;
  late DateTime _displayedMonth;

  static const List<String> _namaBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static const List<String> _namaBulanSingkat = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static const List<String> _namaHariPenuh = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
  ];

  static const List<String> _hariSingkat = [
    'Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime(widget.initialDate.year, widget.initialDate.month, widget.initialDate.day);
    if (_selectedDate.isBefore(widget.firstDate)) {
      _selectedDate = DateTime(widget.firstDate.year, widget.firstDate.month, widget.firstDate.day);
    } else if (_selectedDate.isAfter(widget.lastDate)) {
      _selectedDate = DateTime(widget.lastDate.year, widget.lastDate.month, widget.lastDate.day);
    }
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month);
  }

  String _formatIndoDate(DateTime d) {
    final hari = _namaHariPenuh[d.weekday - 1];
    final bulan = _namaBulan[d.month - 1];
    return '$hari, ${d.day} $bulan ${d.year}';
  }

  bool _isDisabled(DateTime day) {
    final first = DateTime(widget.firstDate.year, widget.firstDate.month, widget.firstDate.day);
    final last = DateTime(widget.lastDate.year, widget.lastDate.month, widget.lastDate.day);
    return day.isBefore(first) || day.isAfter(last);
  }

  void _setFlexibleDate(int year, int month, int day) {
    final maxDay = DateUtils.getDaysInMonth(year, month);
    var candidate = DateTime(year, month, day.clamp(1, maxDay));
    final first = DateTime(widget.firstDate.year, widget.firstDate.month, widget.firstDate.day);
    final last = DateTime(widget.lastDate.year, widget.lastDate.month, widget.lastDate.day);
    if (candidate.isBefore(first)) candidate = first;
    if (candidate.isAfter(last)) candidate = last;
    setState(() {
      _selectedDate = candidate;
      _displayedMonth = DateTime(candidate.year, candidate.month);
    });
  }

  void _changeMonth(int delta) {
    final nextMonth = DateTime(_displayedMonth.year, _displayedMonth.month + delta);
    _setFlexibleDate(nextMonth.year, nextMonth.month, _selectedDate.day);
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(_displayedMonth.year, _displayedMonth.month);
    final firstWeekday = DateTime(_displayedMonth.year, _displayedMonth.month, 1).weekday;
    // weekday: 1=Mon..7=Sun -> Sunday=0 offset
    final leadingEmpty = firstWeekday % 7;

    final years = <int>[];
    for (int y = widget.lastDate.year; y >= widget.firstDate.year; y--) {
      years.add(y);
    }

    final validMonths = <int>[];
    for (int m = 1; m <= 12; m++) {
      final monthStart = DateTime(_selectedDate.year, m, 1);
      final monthEnd = DateTime(_selectedDate.year, m, DateUtils.getDaysInMonth(_selectedDate.year, m));
      final first = DateTime(widget.firstDate.year, widget.firstDate.month, widget.firstDate.day);
      final last = DateTime(widget.lastDate.year, widget.lastDate.month, widget.lastDate.day);
      if (!monthEnd.isBefore(first) && !monthStart.isAfter(last)) {
        validMonths.add(m);
      }
    }
    if (!validMonths.contains(_selectedDate.month)) {
      validMonths.add(_selectedDate.month);
      validMonths.sort();
    }

    final validDays = <int>[];
    final maxDaySelected = DateUtils.getDaysInMonth(_selectedDate.year, _selectedDate.month);
    for (int d = 1; d <= maxDaySelected; d++) {
      final dateObj = DateTime(_selectedDate.year, _selectedDate.month, d);
      if (!_isDisabled(dateObj)) {
        validDays.add(d);
      }
    }
    if (!validDays.contains(_selectedDate.day)) {
      validDays.add(_selectedDate.day);
      validDays.sort();
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Space Gradasi Biru
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E3A8A), Color(0xFF1D4ED8)],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(widget.emoji, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(20),
                      child: const Icon(Icons.close_rounded, color: Colors.white70, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _formatIndoDate(_selectedDate),
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Pemilih Fleksibel Tanggal, Bulan, dan Tahun Secara Langsung
                  Row(
                    children: [
                      // Pilih Tanggal
                      Expanded(
                        flex: 3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFBFDBFE)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _selectedDate.day,
                              isExpanded: true,
                              isDense: true,
                              menuMaxHeight: 280,
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Color(0xFF0B1E3D)),
                              items: validDays
                                  .map((d) => DropdownMenuItem<int>(
                                        value: d,
                                        child: Text('Tgl $d', overflow: TextOverflow.ellipsis),
                                      ))
                                  .toList(),
                              onChanged: (d) {
                                if (d != null) _setFlexibleDate(_selectedDate.year, _selectedDate.month, d);
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Pilih Bulan
                      Expanded(
                        flex: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFBFDBFE)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _selectedDate.month,
                              isExpanded: true,
                              isDense: true,
                              menuMaxHeight: 280,
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Color(0xFF1E3A8A)),
                              items: validMonths
                                  .map((m) => DropdownMenuItem<int>(
                                        value: m,
                                        child: Text(_namaBulanSingkat[m - 1], overflow: TextOverflow.ellipsis),
                                      ))
                                  .toList(),
                              onChanged: (m) {
                                if (m != null) _setFlexibleDate(_selectedDate.year, m, _selectedDate.day);
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Pilih Tahun
                      Expanded(
                        flex: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF93C5FD)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _selectedDate.year,
                              isExpanded: true,
                              isDense: true,
                              menuMaxHeight: 280,
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8)),
                              items: years
                                  .map((y) => DropdownMenuItem<int>(
                                        value: y,
                                        child: Text('$y', overflow: TextOverflow.ellipsis),
                                      ))
                                  .toList(),
                              onChanged: (y) {
                                if (y != null) _setFlexibleDate(y, _selectedDate.month, _selectedDate.day);
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Navigasi Cepat Bulan Sebelumnya / Berikutnya
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => _changeMonth(-1),
                        icon: const Icon(Icons.chevron_left_rounded, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFF1F5F9),
                          foregroundColor: const Color(0xFF1E3A8A),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${_namaBulan[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _changeMonth(1),
                        icon: const Icon(Icons.chevron_right_rounded, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFF1F5F9),
                          foregroundColor: const Color(0xFF1E3A8A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Header Nama Hari
                  Row(
                    children: _hariSingkat.map((h) {
                      return Expanded(
                        child: Center(
                          child: Text(
                            h,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: h == 'Min' ? const Color(0xFFEF4444) : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),

                  // Grid Tanggal
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                    ),
                    itemCount: leadingEmpty + daysInMonth,
                    itemBuilder: (_, index) {
                      if (index < leadingEmpty) return const SizedBox.shrink();
                      final dayNum = index - leadingEmpty + 1;
                      final date = DateTime(_displayedMonth.year, _displayedMonth.month, dayNum);
                      final disabled = _isDisabled(date);
                      final countKey = '${date.year}-${date.month}-${date.day}';
                      final countOnDay = widget.dateCounts?[countKey] ?? 0;
                      final isFull = countOnDay >= widget.maxPerDay;
                      final isSelected = date.year == _selectedDate.year &&
                          date.month == _selectedDate.month &&
                          date.day == _selectedDate.day;
                      final now = DateTime.now();
                      final isToday = date.year == now.year && date.month == now.month && date.day == now.day;

                      return InkWell(
                        onTap: disabled
                            ? null
                            : () {
                                if (isFull) {
                                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Mohon maaf, jadwal tanggal ${date.day}-${date.month}-${date.year} sudah penuh (${widget.maxPerDay}/${widget.maxPerDay} pasien). Silakan pilih tanggal lain.',
                                      ),
                                      backgroundColor: const Color(0xFFDC2626),
                                    ),
                                  );
                                  return;
                                }
                                setState(() => _selectedDate = date);
                              },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? const LinearGradient(colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)])
                                : null,
                            color: isFull
                                ? const Color(0xFFFEE2E2)
                                : (isSelected
                                    ? null
                                    : (isToday ? const Color(0xFFEFF6FF) : Colors.transparent)),
                            shape: BoxShape.circle,
                            border: isToday && !isSelected
                                ? Border.all(color: const Color(0xFF93C5FD), width: 1.5)
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              '$dayNum',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isSelected || isToday ? FontWeight.w900 : FontWeight.w600,
                                decoration: isFull ? TextDecoration.lineThrough : null,
                                color: disabled
                                    ? const Color(0xFFCBD5E1)
                                    : (isFull
                                        ? const Color(0xFFDC2626)
                                        : (isSelected ? Colors.white : const Color(0xFF0F172A))),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  // Tombol Aksi Bawah
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF475569),
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            minimumSize: const Size(0, 44),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Batal', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context, _selectedDate),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1D4ED8),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 44),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 2,
                          ),
                          child: const Text('Pilih Tanggal', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

}

// ============================================================================
// ELEMEN PLANET, BINTANG & ROKET BERGERAK-GERAK (TEMA LOGO ELNARA)
// ============================================================================
class _AnimatedSpaceElements extends StatefulWidget {
  const _AnimatedSpaceElements();

  @override
  State<_AnimatedSpaceElements> createState() => _AnimatedSpaceElementsState();
}

class _AnimatedSpaceElementsState extends State<_AnimatedSpaceElements>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value * 2 * math.pi;
        return SizedBox(
          height: 30,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Transform.translate(
                offset: Offset(math.sin(t) * 3, math.cos(t) * 3),
                child: const Text('✨', style: TextStyle(fontSize: 14)),
              ),
              const SizedBox(width: 10),
              Transform.translate(
                offset: Offset(0, math.sin(t + 1.0) * 4),
                child: Transform.rotate(
                  angle: math.sin(t) * 0.14,
                  child: const Text('🪐', style: TextStyle(fontSize: 20)),
                ),
              ),
              const SizedBox(width: 10),
              Transform.translate(
                offset: Offset(math.cos(t) * 2.5, math.sin(t + 2.0) * 3),
                child: const Text('⭐', style: TextStyle(fontSize: 13)),
              ),
              const SizedBox(width: 10),
              Transform.translate(
                offset: Offset(math.sin(t + 0.5) * 4, math.cos(t + 1.5) * 3.5),
                child: const Text('🚀', style: TextStyle(fontSize: 17)),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================================
// BINTANG PUTIH BERKELIP & BERGERAK DI DALAM LATAR HERO
// ============================================================================
class _AnimatedStarfieldBackground extends StatefulWidget {
  const _AnimatedStarfieldBackground();

  @override
  State<_AnimatedStarfieldBackground> createState() => _AnimatedStarfieldBackgroundState();
}

class _AnimatedStarfieldBackgroundState extends State<_AnimatedStarfieldBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _StarfieldPainter(progress: _controller.value),
        );
      },
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  final double progress;
  _StarfieldPainter({required this.progress});

  static const List<List<double>> _stars = [
    [0.06, 0.14, 2.2, 0.0],
    [0.14, 0.42, 1.6, 1.2],
    [0.22, 0.18, 2.6, 2.5],
    [0.31, 0.65, 1.8, 0.7],
    [0.40, 0.12, 2.0, 3.1],
    [0.48, 0.38, 1.5, 1.9],
    [0.57, 0.22, 2.5, 4.2],
    [0.64, 0.55, 1.7, 2.2],
    [0.72, 0.15, 2.3, 0.4],
    [0.80, 0.46, 1.9, 3.6],
    [0.88, 0.28, 2.4, 1.5],
    [0.94, 0.60, 1.6, 5.0],
    [0.11, 0.78, 2.1, 2.8],
    [0.27, 0.85, 1.5, 4.1],
    [0.52, 0.82, 2.0, 1.1],
    [0.75, 0.78, 2.2, 3.9],
    [0.90, 0.84, 1.8, 0.9],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;
    for (int i = 0; i < _stars.length; i++) {
      final s = _stars[i];
      final dx = (s[0] * size.width) + math.sin(t + s[3]) * 5;
      final dy = (s[1] * size.height) + math.cos(t + s[3] * 1.3) * 4;
      final twinkle = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(t * 2 + s[3]));
      final paint = Paint()..color = Colors.white.withOpacity(twinkle);
      canvas.drawCircle(Offset(dx, dy), s[2], paint);

      // Tambah kilau bintang 4 titik pada bintang yang lebih besar
      if (s[2] >= 2.2) {
        final glowPaint = Paint()
          ..color = Colors.white.withOpacity(twinkle * 0.7)
          ..strokeWidth = 1.0;
        canvas.drawLine(Offset(dx - 4.5, dy), Offset(dx + 4.5, dy), glowPaint);
        canvas.drawLine(Offset(dx, dy - 4.5), Offset(dx, dy + 4.5), glowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter oldDelegate) => oldDelegate.progress != progress;
}
