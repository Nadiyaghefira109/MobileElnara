import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'elnara_data.dart';
import 'image_picker_helper.dart';

// Helper tampilan avatar profil staf (foto base64 -> asset fallback -> emoji)
Widget buildStaffAvatar({
  required StaffProfileModel profile,
  double radius = 20,
  String? defaultAsset,
}) {
  if (profile.fotoBase64 != null && profile.fotoBase64!.isNotEmpty) {
    try {
      final bytes = base64Decode(profile.fotoBase64!);
      return CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        backgroundImage: MemoryImage(bytes),
      );
    } catch (_) {}
  }
  if (defaultAsset != null) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFE0F2FE),
      child: ClipOval(
        child: Image.asset(
          defaultAsset,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      ),
    );
  }
  return CircleAvatar(
    radius: radius,
    backgroundColor: Colors.white24,
    child: Text(
      profile.role == 'dokter' ? '👨‍⚕️' : '🛡️',
      style: TextStyle(fontSize: radius * 0.95),
    ),
  );
}

// ============================================================================
// PORTAL LOGIN & REGISTRASI TERPADU (CUSTOMER, DOKTER & ADMIN)
// Semua peran masuk melalui 1 halaman login/registrasi di dalam aplikasi.
// ============================================================================
class StaffPortalRootScreen extends StatefulWidget {
  final VoidCallback? onOpenCustomerSite;
  final String? noticeMessage;
  final bool initialRegisterMode;
  final String initialRegisterRole;
  final ValueChanged<AppAccountModel>? onAuthenticated;

  const StaffPortalRootScreen({
    super.key,
    this.onOpenCustomerSite,
    this.noticeMessage,
    this.initialRegisterMode = false,
    this.initialRegisterRole = 'customer',
    this.onAuthenticated,
  });

  @override
  State<StaffPortalRootScreen> createState() => _StaffPortalRootScreenState();
}

class _StaffPortalRootScreenState extends State<StaffPortalRootScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  final _regNamaCtrl = TextEditingController();
  final _regWaCtrl = TextEditingController();
  final _regUserCtrl = TextEditingController();
  final _regPassCtrl = TextEditingController();

  bool _obscure = true;
  bool _regObscure = true;
  bool _loading = false;
  late bool _isRegisterMode;
  late String _registerRole; // 'customer', 'dokter', 'admin'
  String? _loggedInRole; // null = form auth, 'admin', 'dokter'
  AppAccountModel? _loggedInAccount;

  List<PendaftaranModel> _daftarPendaftaran = [];
  String _antreanBerjalan = 'A-00';
  int _unreadNotif = 0;
  StaffProfileModel _adminProfile = StaffProfileModel.defaultAdmin();
  StaffProfileModel _dokterProfile = StaffProfileModel.defaultDokter();
  PosterConfigModel _posterConfig = PosterConfigModel();
  List<BerandaSlideModel> _berandaSlides = BerandaSlideModel.defaultSlides();

  @override
  void initState() {
    super.initState();
    _isRegisterMode = widget.initialRegisterMode;
    _registerRole = widget.initialRegisterRole;
    _loadAll();
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _regNamaCtrl.dispose();
    _regWaCtrl.dispose();
    _regUserCtrl.dispose();
    _regPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    final daftar = await ElnaraStorage.loadPendaftaran();
    final running = await ElnaraStorage.loadAntreanBerjalan();
    final unread = await ElnaraStorage.loadUnreadNotif();
    final adminP = await ElnaraStorage.loadStaffProfile('admin');
    final dokterP = await ElnaraStorage.loadStaffProfile('dokter');
    final poster = await ElnaraStorage.loadPosterConfig();
    final slides = await ElnaraStorage.loadBerandaSlides();
    if (!mounted) return;
    setState(() {
      _daftarPendaftaran = daftar;
      _antreanBerjalan = running;
      _unreadNotif = unread;
      _adminProfile = adminP;
      _dokterProfile = dokterP;
      _posterConfig = poster;
      _berandaSlides = slides;
      _loading = false;
    });
  }

  Future<void> _completeAuthentication(AppAccountModel account) async {
    await ElnaraStorage.saveCurrentUser(account);
    if (!mounted) return;
    if (widget.onAuthenticated != null) {
      widget.onAuthenticated!(account);
      return;
    }

    if (account.role == 'admin' || account.role == 'dokter') {
      setState(() {
        _loggedInAccount = account;
        _loggedInRole = account.role;
      });
    } else if (widget.onOpenCustomerSite != null) {
      widget.onOpenCustomerSite!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context, account);
    }
  }

  Future<void> _handleLogin() async {
    final u = _userCtrl.text.trim();
    final p = _passCtrl.text.trim();

    if (u.isEmpty || p.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan Username dan Password / PIN terlebih dahulu.'),
          backgroundColor: Color(0xFFD97706),
        ),
      );
      return;
    }

    final matched = await ElnaraStorage.authenticate(u, p);
    if (!mounted) return;

    if (matched == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username atau Password/PIN tidak cocok. Jika belum punya akun, silakan Registrasi.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    _userCtrl.clear();
    _passCtrl.clear();
    await _completeAuthentication(matched);
  }

  Future<void> _handleRegister() async {
    final nama = _regNamaCtrl.text.trim();
    final wa = _regWaCtrl.text.trim();
    final user = _regUserCtrl.text.trim();
    final pass = _regPassCtrl.text.trim();

    if (nama.isEmpty || user.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama lengkap, username, dan password wajib diisi.'),
          backgroundColor: Color(0xFFD97706),
        ),
      );
      return;
    }
    if (_registerRole == 'customer' && wa.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nomor WhatsApp wajib diisi untuk registrasi customer.'),
          backgroundColor: Color(0xFFD97706),
        ),
      );
      return;
    }
    if (pass.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password / PIN minimal 4 karakter.'),
          backgroundColor: Color(0xFFD97706),
        ),
      );
      return;
    }

    final account = AppAccountModel(
      id: 'acc-${DateTime.now().millisecondsSinceEpoch}',
      role: _registerRole,
      namaLengkap: nama,
      username: user,
      password: pass,
      noWhatsapp: wa,
    );

    final err = await ElnaraStorage.registerAccount(account);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
      return;
    }

    _regNamaCtrl.clear();
    _regWaCtrl.clear();
    _regUserCtrl.clear();
    _regPassCtrl.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Registrasi ${_roleLabel(_registerRole)} berhasil! Selamat datang, $nama.'),
        backgroundColor: const Color(0xFF15803D),
      ),
    );

    await _completeAuthentication(account);
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Admin';
      case 'dokter':
        return 'Dokter';
      default:
        return 'Customer';
    }
  }

  Future<void> _logout() async {
    await ElnaraStorage.saveCurrentUser(null);
    if (!mounted) return;
    setState(() {
      _loggedInRole = null;
      _loggedInAccount = null;
    });
    _loadAll();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0B1E3D),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF38BDF8)),
        ),
      );
    }

    if (_loggedInRole == 'admin') {
      final activeAdmin = (_loggedInAccount != null && _loggedInAccount!.id != 'staff-admin')
          ? StaffProfileModel(
              role: 'admin',
              namaTampilan: _loggedInAccount!.namaLengkap,
              username: _loggedInAccount!.username,
              password: _loggedInAccount!.password,
              fotoBase64: _adminProfile.fotoBase64,
            )
          : _adminProfile;
      return AdminPortalScreen(
        daftarPendaftaran: _daftarPendaftaran,
        antreanBerjalan: _antreanBerjalan,
        unreadNotif: _unreadNotif,
        adminProfile: activeAdmin,
        posterConfig: _posterConfig,
        berandaSlides: _berandaSlides,
        onClearNotif: () async {
          setState(() => _unreadNotif = 0);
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
        onLogout: _logout,
      );
    }

    if (_loggedInRole == 'dokter') {
      final activeDokter = (_loggedInAccount != null && _loggedInAccount!.id != 'staff-dokter')
          ? StaffProfileModel(
              role: 'dokter',
              namaTampilan: _loggedInAccount!.namaLengkap,
              username: _loggedInAccount!.username,
              password: _loggedInAccount!.password,
              fotoBase64: _dokterProfile.fotoBase64,
            )
          : _dokterProfile;
      return DokterPortalScreen(
        daftarPendaftaran: _daftarPendaftaran,
        antreanBerjalan: _antreanBerjalan,
        unreadNotif: _unreadNotif,
        dokterProfile: activeDokter,
        posterConfig: _posterConfig,
        onClearNotif: () async {
          setState(() => _unreadNotif = 0);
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
        onLogout: _logout,
      );
    }

    final hasBack = widget.onOpenCustomerSite != null || Navigator.canPop(context);

    // Halaman Login & Registrasi Terpadu (Customer, Dokter & Admin)
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF060E22), Color(0xFF0B1E3D), Color(0xFF1D4ED8)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -40,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.14),
                ),
              ),
            ),
            Positioned(
              bottom: -70,
              left: -50,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF0EA5E9).withValues(alpha: 0.12),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: const Color(0xFF93C5FD).withValues(alpha: 0.45),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.28),
                            blurRadius: 30,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Header Portal Login & Registrasi
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF0B1E3D), Color(0xFF1E3A8A), Color(0xFF1D4ED8)],
                              ),
                              borderRadius: BorderRadius.vertical(top: Radius.circular(27)),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 66,
                                  height: 66,
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFF38BDF8), width: 2.5),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF38BDF8).withValues(alpha: 0.45),
                                        blurRadius: 16,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: Image.asset('assets/images/logo_elnara.png', fit: BoxFit.contain),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Login & Registrasi Akun',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                const Text(
                                  'Rumah Sunat Elnara • Klinik El Medika',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Color(0xFFBFDBFE), fontSize: 11.5),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.55)),
                                  ),
                                  child: const FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '✨ Akun Terpadu Customer, Dokter & Admin',
                                      style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (widget.noticeMessage != null && widget.noticeMessage!.isNotEmpty) ...[
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    margin: const EdgeInsets.only(bottom: 14),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: const Color(0xFFF59E0B), width: 1.2),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFD97706),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Icon(Icons.lock_person_rounded, color: Colors.white, size: 17),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Harus Login Terlebih Dahulu',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w900,
                                                  color: Color(0xFF92400E),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                widget.noticeMessage!,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Color(0xFF78350F),
                                                  height: 1.35,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                // Toggle Masuk (Login) vs Registrasi Akun
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => setState(() => _isRegisterMode = false),
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 180),
                                            padding: const EdgeInsets.symmetric(vertical: 10),
                                            decoration: BoxDecoration(
                                              color: !_isRegisterMode ? const Color(0xFF1D4ED8) : Colors.transparent,
                                              borderRadius: BorderRadius.circular(10),
                                              boxShadow: !_isRegisterMode
                                                  ? [
                                                      BoxShadow(
                                                        color: const Color(0xFF1D4ED8).withValues(alpha: 0.28),
                                                        blurRadius: 8,
                                                        offset: const Offset(0, 2),
                                                      ),
                                                    ]
                                                  : null,
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.login_rounded,
                                                  size: 15,
                                                  color: !_isRegisterMode ? Colors.white : const Color(0xFF475569),
                                                ),
                                                const SizedBox(width: 5),
                                                Text(
                                                  'Masuk',
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: !_isRegisterMode ? Colors.white : const Color(0xFF475569),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => setState(() => _isRegisterMode = true),
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 180),
                                            padding: const EdgeInsets.symmetric(vertical: 10),
                                            decoration: BoxDecoration(
                                              color: _isRegisterMode ? const Color(0xFF1D4ED8) : Colors.transparent,
                                              borderRadius: BorderRadius.circular(10),
                                              boxShadow: _isRegisterMode
                                                  ? [
                                                      BoxShadow(
                                                        color: const Color(0xFF1D4ED8).withValues(alpha: 0.28),
                                                        blurRadius: 8,
                                                        offset: const Offset(0, 2),
                                                      ),
                                                    ]
                                                  : null,
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.person_add_alt_1_rounded,
                                                  size: 15,
                                                  color: _isRegisterMode ? Colors.white : const Color(0xFF475569),
                                                ),
                                                const SizedBox(width: 5),
                                                Text(
                                                  'Registrasi',
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: _isRegisterMode ? Colors.white : const Color(0xFF475569),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),

                                if (!_isRegisterMode) ...[
                                  TextField(
                                    controller: _userCtrl,
                                    textInputAction: TextInputAction.next,
                                    decoration: _authInputDecoration(
                                      label: 'Username',
                                      hint: 'Username Customer, Dokter, atau Admin',
                                      icon: Icons.person_outline_rounded,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _passCtrl,
                                    obscureText: _obscure,
                                    onSubmitted: (_) => _handleLogin(),
                                    decoration: _authInputDecoration(
                                      label: 'Password / PIN',
                                      hint: 'Masukkan password / PIN akun',
                                      icon: Icons.lock_outline_rounded,
                                      suffixIcon: IconButton(
                                        onPressed: () => setState(() => _obscure = !_obscure),
                                        icon: Icon(
                                          _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                          size: 18,
                                          color: const Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  ElevatedButton.icon(
                                    onPressed: _handleLogin,
                                    icon: const Icon(Icons.login_rounded, size: 19),
                                    label: const Text(
                                      'Login',
                                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1D4ED8),
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(double.infinity, 50),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                      elevation: 3,
                                    ),
                                  ),
                              const SizedBox(height: 10),
                              Center(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  alignment: WrapAlignment.center,
                                  children: [
                                    const Text(
                                      'Belum punya akun? ',
                                      style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                                    ),
                                    TextButton(
                                      onPressed: () => setState(() => _isRegisterMode = true),
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text(
                                        'Registrasi Sekarang',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF1D4ED8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              const Text(
                                'Daftar Sebagai:',
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF334155)),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _buildRoleChip('customer', 'Customer', Icons.person_rounded),
                                  const SizedBox(width: 6),
                                  _buildRoleChip('dokter', 'Dokter', Icons.medical_services_rounded),
                                  const SizedBox(width: 6),
                                  _buildRoleChip('admin', 'Admin', Icons.admin_panel_settings_rounded),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _regNamaCtrl,
                                textInputAction: TextInputAction.next,
                                decoration: _authInputDecoration(
                                  label: _registerRole == 'customer' ? 'Nama Lengkap / Orang Tua' : 'Nama Lengkap',
                                  hint: _registerRole == 'customer'
                                      ? 'Misal: Ibu Ani / Bpk. Budi'
                                      : 'Masukkan nama lengkap Anda',
                                  icon: Icons.badge_outlined,
                                ),
                              ),
                              if (_registerRole == 'customer') ...[
                                const SizedBox(height: 10),
                                TextField(
                                  controller: _regWaCtrl,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                  decoration: _authInputDecoration(
                                    label: 'Nomor WhatsApp Aktif',
                                    hint: 'Misal: 081234567890',
                                    icon: Icons.phone_outlined,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              TextField(
                                controller: _regUserCtrl,
                                textInputAction: TextInputAction.next,
                                decoration: _authInputDecoration(
                                  label: 'Username Baru',
                                  hint: 'Buat username untuk login',
                                  icon: Icons.alternate_email_rounded,
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _regPassCtrl,
                                obscureText: _regObscure,
                                onSubmitted: (_) => _handleRegister(),
                                decoration: _authInputDecoration(
                                  label: 'Password / PIN',
                                  hint: 'Minimal 4 karakter',
                                  icon: Icons.lock_outline_rounded,
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(() => _regObscure = !_regObscure),
                                    icon: Icon(
                                      _regObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                      size: 18,
                                      color: const Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _handleRegister,
                                icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'Registrasi ${_roleLabel(_registerRole)} & Masuk',
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF15803D),
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(double.infinity, 48),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 2,
                                ),
                              ),
                            ],

                            if (hasBack) ...[
                              const SizedBox(height: 10),
                              Center(
                                child: TextButton.icon(
                                  onPressed: () {
                                    if (widget.onOpenCustomerSite != null) {
                                      widget.onOpenCustomerSite!();
                                    } else if (Navigator.canPop(context)) {
                                      Navigator.pop(context);
                                    }
                                  },
                                  icon: const Icon(Icons.public_rounded, size: 15, color: Color(0xFF475569)),
                                  label: const Text(
                                    'Kembali ke Halaman Beranda',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF475569)),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    ),
    );
  }

  Widget _buildRoleChip(String roleValue, String label, IconData icon) {
    final active = _registerRole == roleValue;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _registerRole = roleValue),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? const Color(0xFF1D4ED8) : const Color(0xFFCBD5E1),
              width: active ? 1.6 : 1,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 14, color: active ? const Color(0xFF1D4ED8) : const Color(0xFF64748B)),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: active ? const Color(0xFF1D4ED8) : const Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _authInputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(fontSize: 12),
      hintStyle: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
      prefixIcon: Icon(icon, size: 19, color: const Color(0xFF1D4ED8)),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      isDense: true,
    );
  }
}

// ============================================================================
// DIALOG NOTIFIKASI PENDAFTARAN MASUK (UNTUK ADMIN & DOKTER)
// ============================================================================
void showNotifikasiMasukDialog(
  BuildContext context,
  List<PendaftaranModel> daftarPendaftaran,
) {
  final recent = daftarPendaftaran.take(12).toList();
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 520),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 24, offset: const Offset(0, 10)),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.notifications_active_rounded, color: Color(0xFF1D4ED8), size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notifikasi Pendaftaran Masuk',
                          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                        ),
                        Text(
                          'Daftar pasien yang sudah melakukan pendaftaran',
                          style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(ctx),
                    child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (recent.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    children: [
                      Icon(Icons.notifications_off_outlined, size: 36, color: Color(0xFF94A3B8)),
                      SizedBox(height: 8),
                      Text('Belum ada pendaftaran pasien baru.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ],
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: recent.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final item = recent[i];
                      final tgl = '${item.tanggalTindakan.day}-${item.tanggalTindakan.month}-${item.tanggalTindakan.year}';
                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1D4ED8),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item.noAntrean,
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${item.namaAnak} (Wali: ${item.namaOrtu})',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.namaPaket} • $tgl • ${item.lokasiTindakan}',
                                    style: const TextStyle(fontSize: 10.5, color: Color(0xFF475569)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.isPaid ? '✓ Sudah Lunas (${item.statusTindakan})' : '⏳ Menunggu Verifikasi / Bayar di Tempat',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: item.isPaid ? const Color(0xFF15803D) : const Color(0xFFD97706),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 42),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// ============================================================================
// PORTAL ADMIN KLINIK EL MEDIKA
// ============================================================================
class AdminPortalScreen extends StatefulWidget {
  final List<PendaftaranModel> daftarPendaftaran;
  final String antreanBerjalan;
  final int unreadNotif;
  final StaffProfileModel adminProfile;
  final PosterConfigModel posterConfig;
  final List<BerandaSlideModel> berandaSlides;
  final VoidCallback onClearNotif;
  final Future<void> Function(String? newRunningQueue) onUpdate;
  final Future<void> Function(StaffProfileModel updated) onUpdateProfile;
  final Future<void> Function(PosterConfigModel updated) onUpdatePoster;
  final Future<void> Function(List<BerandaSlideModel> updated) onUpdateSlides;
  final VoidCallback onLogout;

  const AdminPortalScreen({
    super.key,
    required this.daftarPendaftaran,
    required this.antreanBerjalan,
    required this.unreadNotif,
    required this.adminProfile,
    required this.posterConfig,
    required this.berandaSlides,
    required this.onClearNotif,
    required this.onUpdate,
    required this.onUpdateProfile,
    required this.onUpdatePoster,
    required this.onUpdateSlides,
    required this.onLogout,
  });

  @override
  State<AdminPortalScreen> createState() => _AdminPortalScreenState();
}

class _AdminPortalScreenState extends State<AdminPortalScreen> {
  String _filter = 'semua'; // 'semua', 'belum', 'lunas'
  String _activeMenu = 'antrean'; // 'antrean', 'riwayat', 'poster', 'slides', 'profil'
  late String _currentRunningQueue;
  late int _unreadCount;

  @override
  void initState() {
    super.initState();
    _currentRunningQueue = widget.antreanBerjalan;
    _unreadCount = widget.unreadNotif;
  }

  @override
  void didUpdateWidget(covariant AdminPortalScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.unreadNotif != oldWidget.unreadNotif) {
      _unreadCount = widget.unreadNotif;
    }
    if (widget.antreanBerjalan != oldWidget.antreanBerjalan) {
      _currentRunningQueue = widget.antreanBerjalan;
    }
  }

  void _ubahAntreanBerjalan(int delta) {
    final numPart = int.tryParse(_currentRunningQueue.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
    final nextNum = (numPart + delta).clamp(1, 999);
    setState(() {
      _currentRunningQueue = 'A-${nextNum.toString().padLeft(2, '0')}';
    });
    widget.onUpdate(_currentRunningQueue);
  }

  void _konfirmasiPembayaranAdmin(PendaftaranModel item) {
    setState(() {
      item.isPaid = true;
    });
    widget.onUpdate(null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pembayaran ${item.namaAnak} (${item.noAntrean}) dikonfirmasi LUNAS! Tiket pasien aktif.'),
        backgroundColor: const Color(0xFF15803D),
      ),
    );
  }

  Future<void> _balasWaPasien(PendaftaranModel item) async {
    final tgl = '${item.tanggalTindakan.day}-${item.tanggalTindakan.month}-${item.tanggalTindakan.year}';
    final harga = item.totalBiaya.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    final balasan = isHomeCareLocation(item.lokasiTindakan)
        ? 'Halo Bapak/Ibu ${item.namaOrtu}, terima kasih telah mendaftar di *Rumah Sunat Elnara (Klinik El Medika)*.\n\n'
          'Pendaftaran atas nama *${item.namaAnak}* (${item.noPendaftaran} • Antrean *${item.noAntrean}*) dengan metode pembayaran *${item.metodePembayaran}* (Rp $harga) telah kami terima.\n\n'
          'Silakan bersiap di alamat (${item.alamat}) pada *$tgl • ${item.sesiWaktu}*. Tim medis kami akan datang sesuai jadwal untuk tindakan & konfirmasi pembayaran di tempat. Terima kasih!'
        : 'Halo Bapak/Ibu ${item.namaOrtu}, terima kasih telah mendaftar di *Rumah Sunat Elnara (Klinik El Medika)*.\n\n'
          'Pendaftaran atas nama *${item.namaAnak}* (${item.noPendaftaran} • Antrean *${item.noAntrean}*) dengan metode pembayaran *${item.metodePembayaran}* (Rp $harga) telah kami terima.\n\n'
          'Silakan langsung datang ke *Klinik Rumah Sunat Elnara (Rajabasa Raya)* pada *$tgl • ${item.sesiWaktu}* untuk konfirmasi & pembayaran di tempat. Terima kasih!';

    await Clipboard.setData(ClipboardData(text: balasan));
    var waNum = item.noWhatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    if (waNum.startsWith('0')) {
      waNum = '62${waNum.substring(1)}';
    }
    final uri = Uri.parse('https://wa.me/$waNum?text=${Uri.encodeComponent(balasan)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Template balasan WA disiapkan & disalin ke clipboard.'),
        backgroundColor: Color(0xFF15803D),
      ),
    );
  }

  void _editNomorAntreanPasien(PendaftaranModel item) {
    final ctrl = TextEditingController(text: item.noAntrean);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Atur Nomor Antrean (${item.namaAnak})', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Nomor Antrean (contoh: A-06)',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final val = ctrl.text.trim();
              if (val.isNotEmpty) {
                setState(() => item.noAntrean = val);
                widget.onUpdate(null);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _hapusPendaftaran(PendaftaranModel item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.delete_forever_rounded, color: Color(0xFFDC2626)),
            SizedBox(width: 8),
            Text('Hapus Pendaftaran?', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          ],
        ),
        content: Text(
          'Hapus data pendaftaran ${item.namaAnak} (${item.noAntrean}) karena tidak jadi / dibatalkan?',
          style: const TextStyle(fontSize: 12.5),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
            onPressed: () {
              setState(() => widget.daftarPendaftaran.remove(item));
              widget.onUpdate(null);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Pendaftaran ${item.namaAnak} (${item.noAntrean}) berhasil dihapus.'),
                  backgroundColor: const Color(0xFFDC2626),
                ),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  String _appBarTitle() {
    switch (_activeMenu) {
      case 'riwayat':
        return 'Riwayat Pendaftaran Selesai';
      case 'poster':
        return 'Kelola Poster Pembuka';
      case 'slides':
        return 'Kelola Slide Gambar Beranda';
      case 'profil':
        return 'Profil & Keamanan Admin';
      default:
        return 'Portal Admin Klinik El Medika';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeList = widget.daftarPendaftaran.where((e) => e.statusTindakan != 'Selesai').toList();
    final selesaiList = widget.daftarPendaftaran.where((e) => e.statusTindakan == 'Selesai').toList();

    final total = activeList.length;
    final belumBayar = activeList.where((e) => !e.isPaid).length;
    final sudahLunas = activeList.where((e) => e.isPaid).length;

    final filteredList = (_activeMenu == 'riwayat' ? selesaiList : activeList).where((item) {
      if (_activeMenu == 'riwayat') return true;
      if (_filter == 'belum') return !item.isPaid;
      if (_filter == 'lunas') return item.isPaid;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      drawer: Drawer(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 44, 18, 18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF0B1E3D), Color(0xFF1D4ED8)]),
              ),
              child: Row(
                children: [
                  buildStaffAvatar(profile: widget.adminProfile, radius: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.adminProfile.namaTampilan,
                          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@${widget.adminProfile.username} • Administrator',
                          style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.queue_rounded, color: Color(0xFF1D4ED8)),
              title: const Text('Antrean Aktif & Bayar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              trailing: CircleAvatar(
                radius: 12,
                backgroundColor: const Color(0xFFEFF6FF),
                child: Text('${activeList.length}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8))),
              ),
              selected: _activeMenu == 'antrean',
              onTap: () {
                setState(() => _activeMenu = 'antrean');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history_rounded, color: Color(0xFF15803D)),
              title: const Text('Riwayat Pendaftaran Selesai', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              trailing: CircleAvatar(
                radius: 12,
                backgroundColor: const Color(0xFFDCFCE7),
                child: Text('${selesaiList.length}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
              ),
              selected: _activeMenu == 'riwayat',
              onTap: () {
                setState(() => _activeMenu = 'riwayat');
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.campaign_rounded, color: Color(0xFFD97706)),
              title: const Text('Edit Poster Pembuka', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              selected: _activeMenu == 'poster',
              onTap: () {
                setState(() => _activeMenu = 'poster');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.collections_rounded, color: Color(0xFF0284C7)),
              title: const Text('Slide Gambar Beranda', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              selected: _activeMenu == 'slides',
              onTap: () {
                setState(() => _activeMenu = 'slides');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.manage_accounts_rounded, color: Color(0xFF4338CA)),
              title: const Text('Profil & Keamanan Akun', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              selected: _activeMenu == 'profil',
              onTap: () {
                setState(() => _activeMenu = 'profil');
                Navigator.pop(context);
              },
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Color(0xFFDC2626)),
              title: const Text('Keluar Portal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFFDC2626))),
              onTap: () {
                Navigator.pop(context);
                widget.onLogout();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_appBarTitle(), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900)),
            const Text('Admin Rumah Sunat Elnara', style: TextStyle(fontSize: 10.5, color: Color(0xFFBFDBFE))),
          ],
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                onPressed: () {
                  setState(() => _unreadCount = 0);
                  widget.onClearNotif();
                  showNotifikasiMasukDialog(context, widget.daftarPendaftaran);
                },
                tooltip: 'Notifikasi Pendaftaran Masuk',
                icon: const Icon(Icons.notifications_rounded, color: Colors.white, size: 22),
              ),
              if (_unreadCount > 0)
                Positioned(
                  right: 6,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF1E3A8A), width: 1.5),
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      _unreadCount > 9 ? '9+' : '$_unreadCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: InkWell(
              onTap: () => setState(() => _activeMenu = 'profil'),
              borderRadius: BorderRadius.circular(20),
              child: buildStaffAvatar(profile: widget.adminProfile, radius: 16),
            ),
          ),
        ],
      ),
      body: _buildBody(filteredList, total, belumBayar, sudahLunas),
    );
  }

  Widget _buildBody(List<PendaftaranModel> filteredList, int total, int belumBayar, int sudahLunas) {
    if (_activeMenu == 'poster') {
      return KelolaPosterPanel(
        poster: widget.posterConfig,
        onSave: widget.onUpdatePoster,
      );
    }
    if (_activeMenu == 'slides') {
      return KelolaSlideBerandaPanel(
        slides: widget.berandaSlides,
        onSave: widget.onUpdateSlides,
      );
    }
    if (_activeMenu == 'profil') {
      return EditStaffProfilePanel(
        profile: widget.adminProfile,
        onSave: widget.onUpdateProfile,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Panel Kontrol Antrean Berjalan
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1E3A8A), Color(0xFF1D4ED8)]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ANTREAN KLINIK BERJALAN',
                      style: TextStyle(color: Color(0xFFBFDBFE), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text('🪐 ', style: TextStyle(fontSize: 22)),
                        Text(
                          _currentRunningQueue,
                          style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _ubahAntreanBerjalan(-1),
                      style: IconButton.styleFrom(backgroundColor: Colors.white24, foregroundColor: Colors.white),
                      icon: const Icon(Icons.remove_rounded),
                      tooltip: 'Mundur Antrean',
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _ubahAntreanBerjalan(1),
                      icon: const Icon(Icons.campaign_rounded, size: 18),
                      label: const Text('Panggil Berikutnya', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1D4ED8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Statistik Ringkas
          Row(
            children: [
              _buildStatCard('Total Daftar', '$total', const Color(0xFF1D4ED8)),
              const SizedBox(width: 8),
              _buildStatCard('Menunggu Bayar', '$belumBayar', const Color(0xFFD97706)),
              const SizedBox(width: 8),
              _buildStatCard('Lunas / Aktif', '$sudahLunas', const Color(0xFF15803D)),
            ],
          ),
          const SizedBox(height: 16),

          if (_activeMenu == 'antrean') ...[
            Row(
              children: [
                _buildFilterChip('Semua ($total)', 'semua'),
                const SizedBox(width: 8),
                _buildFilterChip('Menunggu ($belumBayar)', 'belum'),
                const SizedBox(width: 8),
                _buildFilterChip('Lunas ($sudahLunas)', 'lunas'),
              ],
            ),
            const SizedBox(height: 12),
          ],

          if (filteredList.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Center(
                child: Text(
                  'Belum ada data pendaftaran pada kategori ini.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ),
            )
          else
            ...filteredList.map((item) => _buildAdminPatientCard(item)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String key) {
    final active = _filter == key;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: active ? Colors.white : const Color(0xFF1E3A8A),
        ),
      ),
      selected: active,
      selectedColor: const Color(0xFF1D4ED8),
      backgroundColor: Colors.white,
      onSelected: (_) => setState(() => _filter = key),
    );
  }

  Widget _buildAdminPatientCard(PendaftaranModel item) {
    final formattedHarga = item.totalBiaya.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    final tgl = '${item.tanggalTindakan.day}-${item.tanggalTindakan.month}-${item.tanggalTindakan.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: item.isPaid ? const Color(0xFFBBF7D0) : const Color(0xFFFDE68A)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => _editNomorAntreanPasien(item),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF93C5FD)),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '🪐 ${item.noAntrean}',
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Color(0xFF1D4ED8)),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.edit, size: 12, color: Color(0xFF1D4ED8)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.noPendaftaran,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: item.isPaid ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.isPaid ? '✓ LUNAS' : '⏳ MENUNGGU BAYAR',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        color: item.isPaid ? const Color(0xFF15803D) : const Color(0xFFB45309),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () => _hapusPendaftaran(item),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFDC2626)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${item.namaAnak} (${item.usiaTahun} Thn ${item.usiaBulan} Bln)',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 3),
          Text(
            'Wali: ${item.namaOrtu} • WA: ${item.noWhatsapp}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF475569)),
          ),
          Text(
            '${item.namaPaket} • ${item.totalBiaya == 0 ? 'GRATIS' : 'Rp $formattedHarga'} (${item.metodePembayaran})',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A)),
          ),
          Text(
            'Lokasi: ${item.lokasiTindakan} • $tgl • ${item.sesiWaktu}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 12),

          if (!item.isPaid) ...[
            OutlinedButton.icon(
              onPressed: () => _balasWaPasien(item),
              icon: const Icon(Icons.reply_rounded, size: 17),
              label: const Text(
                'Balas WA Pasien (Datang ke Klinik)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF15803D),
                side: const BorderSide(color: Color(0xFF16A34A)),
                minimumSize: const Size(double.infinity, 40),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => _konfirmasiPembayaranAdmin(item),
              icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
              label: const Text(
                'Konfirmasi Pembayaran Selesai',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF15803D),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ] else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Status Tindakan:',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _buildStatusButton(item, 'Menunggu Verifikasi', Icons.schedule_rounded, const Color(0xFFD97706)),
                    const SizedBox(width: 6),
                    _buildStatusButton(item, 'Sedang Tindakan', Icons.medical_services_outlined, const Color(0xFF1D4ED8)),
                    const SizedBox(width: 6),
                    _buildStatusButton(item, 'Selesai', Icons.check_circle_outline_rounded, const Color(0xFF15803D)),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStatusButton(PendaftaranModel item, String status, IconData icon, Color activeColor) {
    final active = item.statusTindakan == status;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => item.statusTindakan = status);
          widget.onUpdate(null);
          if (status == 'Selesai') {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${item.namaAnak} (${item.noAntrean}) selesai & dipindahkan ke "Riwayat Pendaftaran Selesai".'),
                backgroundColor: const Color(0xFF15803D),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: active ? activeColor : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: active ? activeColor : const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13, color: active ? Colors.white : const Color(0xFF64748B)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  status,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: active ? Colors.white : const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// PORTAL DOKTER (MELIHAT PENDAFTAR, KELOLA ANTREAN & TINDAKAN, EDIT POSTER, PROFIL)
// ============================================================================
class DokterPortalScreen extends StatefulWidget {
  final List<PendaftaranModel> daftarPendaftaran;
  final String antreanBerjalan;
  final int unreadNotif;
  final StaffProfileModel dokterProfile;
  final PosterConfigModel posterConfig;
  final VoidCallback onClearNotif;
  final Future<void> Function(String? newRunningQueue) onUpdate;
  final Future<void> Function(StaffProfileModel updated) onUpdateProfile;
  final Future<void> Function(PosterConfigModel updated) onUpdatePoster;
  final VoidCallback onLogout;

  const DokterPortalScreen({
    super.key,
    required this.daftarPendaftaran,
    required this.antreanBerjalan,
    required this.unreadNotif,
    required this.dokterProfile,
    required this.posterConfig,
    required this.onClearNotif,
    required this.onUpdate,
    required this.onUpdateProfile,
    required this.onUpdatePoster,
    required this.onLogout,
  });

  @override
  State<DokterPortalScreen> createState() => _DokterPortalScreenState();
}

class _DokterPortalScreenState extends State<DokterPortalScreen> {
  String _activeMenu = 'pasien'; // 'pasien', 'riwayat', 'poster', 'profil'
  late String _currentRunningQueue;
  late int _unreadCount;

  @override
  void initState() {
    super.initState();
    _currentRunningQueue = widget.antreanBerjalan;
    _unreadCount = widget.unreadNotif;
  }

  @override
  void didUpdateWidget(covariant DokterPortalScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.unreadNotif != oldWidget.unreadNotif) {
      _unreadCount = widget.unreadNotif;
    }
    if (widget.antreanBerjalan != oldWidget.antreanBerjalan) {
      _currentRunningQueue = widget.antreanBerjalan;
    }
  }

  void _ubahAntreanBerjalan(int delta) {
    final numPart = int.tryParse(_currentRunningQueue.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
    final nextNum = (numPart + delta).clamp(1, 999);
    setState(() {
      _currentRunningQueue = 'A-${nextNum.toString().padLeft(2, '0')}';
    });
    widget.onUpdate(_currentRunningQueue);
  }

  String _title() {
    switch (_activeMenu) {
      case 'riwayat':
        return 'Riwayat Tindakan Selesai';
      case 'poster':
        return 'Kelola Poster Pembuka';
      case 'profil':
        return 'Profil & Keamanan Dokter';
      default:
        return 'Portal Dokter • Pasien & Antrean';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeList = widget.daftarPendaftaran.where((e) => e.statusTindakan != 'Selesai').toList();
    final selesaiList = widget.daftarPendaftaran.where((e) => e.statusTindakan == 'Selesai').toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF0F9FF),
      drawer: Drawer(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 44, 18, 18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF0B1E3D), Color(0xFF0369A1)]),
              ),
              child: Row(
                children: [
                  buildStaffAvatar(
                    profile: widget.dokterProfile,
                    radius: 26,
                    defaultAsset: 'assets/images/dokter_mooy.jpg',
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.dokterProfile.namaTampilan,
                          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@${widget.dokterProfile.username} • Dokter Klinik',
                          style: const TextStyle(color: Color(0xFFBAE6FD), fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.medical_information_rounded, color: Color(0xFF0369A1)),
              title: const Text('Daftar Pasien & Antrean', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              trailing: CircleAvatar(
                radius: 12,
                backgroundColor: const Color(0xFFE0F2FE),
                child: Text('${activeList.length}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0369A1))),
              ),
              selected: _activeMenu == 'pasien',
              onTap: () {
                setState(() => _activeMenu = 'pasien');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.task_alt_rounded, color: Color(0xFF15803D)),
              title: const Text('Riwayat Tindakan Selesai', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              trailing: CircleAvatar(
                radius: 12,
                backgroundColor: const Color(0xFFDCFCE7),
                child: Text('${selesaiList.length}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
              ),
              selected: _activeMenu == 'riwayat',
              onTap: () {
                setState(() => _activeMenu = 'riwayat');
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.campaign_rounded, color: Color(0xFFD97706)),
              title: const Text('Edit Poster Pembuka', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              selected: _activeMenu == 'poster',
              onTap: () {
                setState(() => _activeMenu = 'poster');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.manage_accounts_rounded, color: Color(0xFF4338CA)),
              title: const Text('Profil & Keamanan Akun', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              selected: _activeMenu == 'profil',
              onTap: () {
                setState(() => _activeMenu = 'profil');
                Navigator.pop(context);
              },
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Color(0xFFDC2626)),
              title: const Text('Keluar Portal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFFDC2626))),
              onTap: () {
                Navigator.pop(context);
                widget.onLogout();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_title(), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900)),
            Text(widget.dokterProfile.namaTampilan, style: const TextStyle(fontSize: 10.5, color: Color(0xFFBAE6FD))),
          ],
        ),
        backgroundColor: const Color(0xFF0369A1),
        foregroundColor: Colors.white,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                onPressed: () {
                  setState(() => _unreadCount = 0);
                  widget.onClearNotif();
                  showNotifikasiMasukDialog(context, widget.daftarPendaftaran);
                },
                tooltip: 'Notifikasi Pendaftar',
                icon: const Icon(Icons.notifications_rounded, color: Colors.white, size: 22),
              ),
              if (_unreadCount > 0)
                Positioned(
                  right: 6,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF0369A1), width: 1.5),
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      _unreadCount > 9 ? '9+' : '$_unreadCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: InkWell(
              onTap: () => setState(() => _activeMenu = 'profil'),
              borderRadius: BorderRadius.circular(20),
              child: buildStaffAvatar(
                profile: widget.dokterProfile,
                radius: 16,
                defaultAsset: 'assets/images/dokter_mooy.jpg',
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(activeList, selesaiList),
    );
  }

  Widget _buildBody(List<PendaftaranModel> activeList, List<PendaftaranModel> selesaiList) {
    if (_activeMenu == 'poster') {
      return KelolaPosterPanel(
        poster: widget.posterConfig,
        onSave: widget.onUpdatePoster,
      );
    }
    if (_activeMenu == 'profil') {
      return EditStaffProfilePanel(
        profile: widget.dokterProfile,
        defaultAsset: 'assets/images/dokter_mooy.jpg',
        onSave: widget.onUpdateProfile,
      );
    }

    final listToShow = _activeMenu == 'riwayat' ? selesaiList : activeList;
    final menungguCount = activeList.where((e) => e.statusTindakan == 'Menunggu Verifikasi').length;
    final tindakanCount = activeList.where((e) => e.statusTindakan == 'Sedang Tindakan').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Panel Kontrol Antrean Untuk Dokter
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0B1E3D), Color(0xFF0369A1)]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ANTREAN TINDAKAN SAAT INI',
                      style: TextStyle(color: Color(0xFFBAE6FD), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text('🩺 ', style: TextStyle(fontSize: 22)),
                        Text(
                          _currentRunningQueue,
                          style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _ubahAntreanBerjalan(-1),
                      style: IconButton.styleFrom(backgroundColor: Colors.white24, foregroundColor: Colors.white),
                      icon: const Icon(Icons.remove_rounded),
                      tooltip: 'Mundur Antrean',
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _ubahAntreanBerjalan(1),
                      icon: const Icon(Icons.campaign_rounded, size: 18),
                      label: const Text('Panggil Pasien', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF0369A1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Statistik Medis Pasien
          Row(
            children: [
              _dokterStat('Pasien Aktif', '${activeList.length}', const Color(0xFF0369A1)),
              const SizedBox(width: 8),
              _dokterStat('Menunggu', '$menungguCount', const Color(0xFFD97706)),
              const SizedBox(width: 8),
              _dokterStat('Tindakan', '$tindakanCount', const Color(0xFF1D4ED8)),
              const SizedBox(width: 8),
              _dokterStat('Selesai', '${selesaiList.length}', const Color(0xFF15803D)),
            ],
          ),
          const SizedBox(height: 16),

          Text(
            _activeMenu == 'riwayat' ? 'RIWAYAT PASIEN SELESAI DITINDAK' : 'DAFTAR PASIEN YANG MENDAFTAR',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF0B1E3D), letterSpacing: 0.4),
          ),
          const SizedBox(height: 10),

          if (listToShow.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFBAE6FD)),
              ),
              child: const Center(
                child: Text(
                  'Belum ada pasien terdaftar di daftar ini.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ),
            )
          else
            ...listToShow.map((item) => _buildDokterPatientCard(item)),
        ],
      ),
    );
  }

  Widget _dokterStat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFBAE6FD)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 9.5, color: Color(0xFF475569), fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _buildDokterPatientCard(PendaftaranModel item) {
    final tgl = '${item.tanggalTindakan.day}-${item.tanggalTindakan.month}-${item.tanggalTindakan.year}';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBAE6FD)),
        boxShadow: [
          BoxShadow(color: const Color(0xFF0369A1).withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0369A1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Antrean ${item.noAntrean}',
                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.noPendaftaran,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: item.isPaid ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.isPaid ? '✓ Lunas' : '⏳ Belum Bayar',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: item.isPaid ? const Color(0xFF15803D) : const Color(0xFFB45309),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${item.namaAnak} • ${item.usiaTahun} Thn ${item.usiaBulan} Bln',
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: Color(0xFF0B1E3D)),
          ),
          if (item.beratBadan.isNotEmpty || item.tinggiBadan.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'BB / TB: ${item.beratBadan.isEmpty ? '-' : '${item.beratBadan} kg'} / ${item.tinggiBadan.isEmpty ? '-' : '${item.tinggiBadan} cm'}',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0369A1)),
            ),
          ],
          const SizedBox(height: 4),
          Text('Orang Tua / Wali: ${item.namaOrtu} (WA: ${item.noWhatsapp})', style: const TextStyle(fontSize: 11.5, color: Color(0xFF334155))),
          Text('Paket Sunat: ${item.namaPaket}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8))),
          Text('Jadwal: $tgl • ${item.sesiWaktu}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF334155))),
          Text('Lokasi: ${item.lokasiTindakan} • Alamat: ${item.alamat}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          if (item.patokanMaps.isNotEmpty)
            Text('Patokan Home Care: ${item.patokanMaps}', style: const TextStyle(fontSize: 11, color: Color(0xFF0369A1), fontWeight: FontWeight.w600)),
          if (item.catatanMedis.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 6),
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Text(
                'Catatan Medis: ${item.catatanMedis}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF92400E)),
              ),
            ),
          const SizedBox(height: 12),
          const Text('Perbarui Status Tindakan:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
          const SizedBox(height: 6),
          Row(
            children: [
              _dokterStatusBtn(item, 'Menunggu Verifikasi', Icons.schedule_rounded, const Color(0xFFD97706)),
              const SizedBox(width: 6),
              _dokterStatusBtn(item, 'Sedang Tindakan', Icons.medical_services_outlined, const Color(0xFF0369A1)),
              const SizedBox(width: 6),
              _dokterStatusBtn(item, 'Selesai', Icons.check_circle_outline_rounded, const Color(0xFF15803D)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dokterStatusBtn(PendaftaranModel item, String status, IconData icon, Color activeColor) {
    final active = item.statusTindakan == status;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => item.statusTindakan = status);
          widget.onUpdate(null);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Status ${item.namaAnak} diperbarui menjadi "$status".'),
              backgroundColor: activeColor,
            ),
          );
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: active ? activeColor : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: active ? activeColor : const Color(0xFFCBD5E1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13, color: active ? Colors.white : const Color(0xFF64748B)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  status,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: active ? Colors.white : const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// PANEL BERSAMA: EDIT PROFIL & KEAMANAN (USERNAME, PASSWORD, FOTO PROFIL)
// ============================================================================
class EditStaffProfilePanel extends StatefulWidget {
  final StaffProfileModel profile;
  final String? defaultAsset;
  final Future<void> Function(StaffProfileModel updated) onSave;

  const EditStaffProfilePanel({
    super.key,
    required this.profile,
    this.defaultAsset,
    required this.onSave,
  });

  @override
  State<EditStaffProfilePanel> createState() => _EditStaffProfilePanelState();
}

class _EditStaffProfilePanelState extends State<EditStaffProfilePanel> {
  late TextEditingController _namaCtrl;
  late TextEditingController _userCtrl;
  late TextEditingController _passCtrl;
  String? _fotoBase64;
  bool _obscure = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.profile.namaTampilan);
    _userCtrl = TextEditingController(text: widget.profile.username);
    _passCtrl = TextEditingController(text: widget.profile.password);
    _fotoBase64 = widget.profile.fotoBase64;
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _gantiFoto() async {
    final base64Img = await pickImageAsBase64();
    if (base64Img == null || !mounted) return;
    setState(() => _fotoBase64 = base64Img);
  }

  Future<void> _simpan() async {
    final nama = _namaCtrl.text.trim();
    final user = _userCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (nama.isEmpty || user.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama, Username, dan Password/PIN tidak boleh kosong.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final updated = StaffProfileModel(
      role: widget.profile.role,
      namaTampilan: nama,
      username: user,
      password: pass,
      fotoBase64: _fotoBase64,
    );
    await widget.onSave(updated);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil, foto & kredensial akun berhasil diperbarui!'),
        backgroundColor: Color(0xFF15803D),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewModel = StaffProfileModel(
      role: widget.profile.role,
      namaTampilan: _namaCtrl.text,
      username: _userCtrl.text,
      password: _passCtrl.text,
      fotoBase64: _fotoBase64,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  buildStaffAvatar(
                    profile: previewModel,
                    radius: 48,
                    defaultAsset: widget.defaultAsset,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _gantiFoto,
                        icon: const Icon(Icons.photo_camera_rounded, size: 17),
                        label: const Text('Upload / Ubah Foto', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1D4ED8),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      if (_fotoBase64 != null && _fotoBase64!.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () => setState(() => _fotoBase64 = null),
                          icon: const Icon(Icons.delete_outline_rounded, size: 17, color: Color(0xFFDC2626)),
                          label: const Text('Hapus Foto', style: TextStyle(fontSize: 12, color: Color(0xFFDC2626))),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFFCA5A5)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 28),
            const Text(
              'Pengaturan Akun & Privasi Login',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 4),
            const Text(
              'Anda dapat mengganti nama tampilan, username, dan password/PIN sewaktu-waktu demi keamanan & privasi pemegang akun.',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _namaCtrl,
              decoration: InputDecoration(
                labelText: 'Nama Tampilan',
                prefixIcon: const Icon(Icons.badge_outlined, size: 19),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _userCtrl,
              decoration: InputDecoration(
                labelText: 'Username Login Baru',
                prefixIcon: const Icon(Icons.person_outline_rounded, size: 19),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Password / PIN Baru',
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 19),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _saving ? null : _simpan,
              icon: const Icon(Icons.save_rounded, size: 19),
              label: Text(
                _saving ? 'Menyimpan...' : 'Simpan Perubahan Profil',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF15803D),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PANEL BERSAMA: KELOLA POSTER PEMBUKA (DAPAT DIEDIT ADMIN & DOKTER)
// ============================================================================
class KelolaPosterPanel extends StatefulWidget {
  final PosterConfigModel poster;
  final Future<void> Function(PosterConfigModel updated) onSave;

  const KelolaPosterPanel({
    super.key,
    required this.poster,
    required this.onSave,
  });

  @override
  State<KelolaPosterPanel> createState() => _KelolaPosterPanelState();
}

class _KelolaPosterPanelState extends State<KelolaPosterPanel> {
  late bool _isActive;
  late TextEditingController _judulCtrl;
  late TextEditingController _deskCtrl;
  late TextEditingController _ctaCtrl;
  String? _imageBase64;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _isActive = widget.poster.isActive;
    _judulCtrl = TextEditingController(text: widget.poster.judul);
    _deskCtrl = TextEditingController(text: widget.poster.deskripsi);
    _ctaCtrl = TextEditingController(text: widget.poster.ctaText);
    _imageBase64 = widget.poster.imageBase64;
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _deskCtrl.dispose();
    _ctaCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihGambarPoster() async {
    final b64 = await pickImageAsBase64();
    if (b64 == null || !mounted) return;
    setState(() => _imageBase64 = b64);
  }

  Future<void> _simpanPoster() async {
    setState(() => _saving = true);
    final updated = PosterConfigModel(
      isActive: _isActive,
      judul: _judulCtrl.text.trim().isEmpty ? 'Sunat Nyaman Tanpa Jarum Suntik!' : _judulCtrl.text.trim(),
      deskripsi: _deskCtrl.text.trim(),
      ctaText: _ctaCtrl.text.trim().isEmpty ? 'Daftar Sekarang' : _ctaCtrl.text.trim(),
      imageBase64: _imageBase64,
    );
    await widget.onSave(updated);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Poster pembuka berhasil diperbarui! Perubahan langsung aktif saat aplikasi dibuka.'),
        backgroundColor: Color(0xFF15803D),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Poster Pembuka Aplikasi',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 4),
            const Text(
              'Poster ini otomatis muncul pertama kali saat pasien membuka website/aplikasi. Dapat diedit oleh Admin dan Dokter.',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tampilkan Poster Saat Aplikasi Dibuka', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
            ),
            const Divider(),
            const Text('Gambar Poster:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_imageBase64 != null && _imageBase64!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  base64Decode(_imageBase64!),
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              )
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/images/poster_elnara.jpg',
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _pilihGambarPoster,
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: const Text('Upload Gambar Poster', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D4ED8),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                if (_imageBase64 != null && _imageBase64!.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _imageBase64 = null),
                    icon: const Icon(Icons.restore_rounded, size: 17, color: Color(0xFFDC2626)),
                    label: const Text('Pakai Poster Default', style: TextStyle(fontSize: 12, color: Color(0xFFDC2626))),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _judulCtrl,
              decoration: InputDecoration(
                labelText: 'Judul Poster',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _deskCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Keterangan / Deskripsi Poster',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _ctaCtrl,
              decoration: InputDecoration(
                labelText: 'Teks Tombol Aksi (CTA)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _saving ? null : _simpanPoster,
              icon: const Icon(Icons.save_rounded, size: 19),
              label: Text(
                _saving ? 'Menyimpan...' : 'Simpan Poster Pembuka',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF15803D),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PANEL ADMIN: KELOLA SLIDE GAMBAR BERANDA (OTOMATIS BERUBAH DI BERANDA)
// ============================================================================
class KelolaSlideBerandaPanel extends StatefulWidget {
  final List<BerandaSlideModel> slides;
  final Future<void> Function(List<BerandaSlideModel> updated) onSave;

  const KelolaSlideBerandaPanel({
    super.key,
    required this.slides,
    required this.onSave,
  });

  @override
  State<KelolaSlideBerandaPanel> createState() => _KelolaSlideBerandaPanelState();
}

class _KelolaSlideBerandaPanelState extends State<KelolaSlideBerandaPanel> {
  late List<BerandaSlideModel> _items;

  @override
  void initState() {
    super.initState();
    _items = List<BerandaSlideModel>.from(widget.slides);
  }

  Future<void> _tambahSlideFoto() async {
    final b64 = await pickImageAsBase64();
    if (b64 == null || !mounted) return;

    final judulCtrl = TextEditingController();
    final subCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Tambah Slide Beranda', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(base64Decode(b64), height: 140, width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: judulCtrl,
                decoration: const InputDecoration(
                  labelText: 'Judul / Keterangan Singkat (Opsional)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: subCtrl,
                decoration: const InputDecoration(
                  labelText: 'Sub-judul (Opsional)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D4ED8), foregroundColor: Colors.white),
            onPressed: () async {
              final baru = BerandaSlideModel(
                id: 'slide-${DateTime.now().millisecondsSinceEpoch}',
                judul: judulCtrl.text.trim(),
                subjudul: subCtrl.text.trim(),
                imageBase64: b64,
              );
              setState(() {
                // Jika sebelumnya hanya memakai slide bawaan (tanpa foto upload Admin),
                // pertahankan atau letakkan slide baru di urutan paling depan agar langsung tampil.
                _items.insert(0, baru);
              });
              await widget.onSave(_items);
              if (ctx.mounted) Navigator.pop(ctx);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Foto slide ditambahkan & otomatis aktif bergantian di Beranda!'),
                  backgroundColor: Color(0xFF15803D),
                ),
              );
            },
            child: const Text('Tambahkan ke Beranda'),
          ),
        ],
      ),
    );
  }

  Future<void> _hapusSlide(int index) async {
    setState(() => _items.removeAt(index));
    await widget.onSave(_items);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Slide dihapus dari Beranda.'),
        backgroundColor: Color(0xFFDC2626),
      ),
    );
  }

  Future<void> _resetDefault() async {
    setState(() => _items = BerandaSlideModel.defaultSlides());
    await widget.onSave(_items);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Slide dikembalikan ke bawaan klinik.'),
        backgroundColor: Color(0xFF1D4ED8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Slide Gambar Otomatis Beranda',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Setiap gambar yang dimasukkan Admin di sini akan langsung menggantikan & berganti otomatis di carousel Beranda pasien.',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _tambahSlideFoto,
                        icon: const Icon(Icons.add_photo_alternate_rounded, size: 19),
                        label: const Text('Tambah Foto Slide', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1D4ED8),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 46),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _resetDefault,
                      icon: const Icon(Icons.restore_rounded, size: 17),
                      label: const Text('Reset', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_items.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Belum ada slide gambar. Klik "Tambah Foto Slide" di atas.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ),
            )
          else
            ...List.generate(_items.length, (i) {
              final s = _items[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (s.imageBase64 != null && s.imageBase64!.isNotEmpty)
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                        child: Image.memory(
                          base64Decode(s.imageBase64!),
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    else if (s.fallbackAsset != null && s.fallbackAsset!.isNotEmpty)
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                        child: Image.asset(
                          s.fallbackAsset!,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Slide #${i + 1}',
                              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.judul.isEmpty ? '(Tanpa judul)' : s.judul,
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                ),
                                if (s.subjudul.isNotEmpty)
                                  Text(
                                    s.subjudul,
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _hapusSlide(i),
                            icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC2626)),
                            tooltip: 'Hapus Slide',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
