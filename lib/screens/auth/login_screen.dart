import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../mahasiswa/dashboard_screen.dart' as mahasiswa;
import '../konselor/dashboard_screen.dart' as konselor;
import '../admin/dashboard_screen.dart' as admin;

class LoginScreen extends StatefulWidget {
  final String role;
  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;
  String? errorMessage;

  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.07),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  /// Fungsi logout yang sesungguhnya. Dipanggil dari topbar / sidebar
  /// setelah user memilih "Keluar". Sebelumnya `onLogout` tidak pernah
  /// diisi saat membuat DashboardScreen, jadi tombol "Keluar" tidak
  /// melakukan apa pun.
  ///
  /// TODO: kalau ApiService menyimpan token/session (mis. lewat
  /// SharedPreferences), hapus token itu di sini sebelum navigasi,
  /// misalnya:
  ///   await ApiService.logout();
  /// atau
  ///   final prefs = await SharedPreferences.getInstance();
  ///   await prefs.clear();
  void _handleLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(role: widget.role),
      ),
      (route) => false,
    );
  }

  Future<void> _login() async {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      setState(() => errorMessage = 'Username dan password tidak boleh kosong.');
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.login(
        usernameController.text,
        passwordController.text,
        widget.role,
      );

      print('LOGIN RESPONSE: $response');

      if (!mounted) return;

      if (response['success'] == true) {
        final userData = response['user'] ?? {};

        final dashboardData = await ApiService.getDashboard(userData['id']);

        final namaUser =
            dashboardData['nama_user'] ?? userData['name'] ?? 'User';

        Widget destination;
        switch (widget.role) {
          case 'konselor':
            destination = konselor.DashboardScreen(
              namaUser: namaUser,
              // TODO: kalau konselor.DashboardScreen sudah punya parameter
              // onLogout, isi juga di sini: onLogout: _handleLogout,
            );
            break;
          case 'admin':
            destination = admin.DashboardScreen(
              namaUser: namaUser,
              // TODO: kalau admin.DashboardScreen sudah punya parameter
              // onLogout, isi juga di sini: onLogout: _handleLogout,
            );
            break;
          default:
            destination = mahasiswa.DashboardScreen(
              userId: userData['id'],
              namaUser: namaUser,
              profileComplete: dashboardData['profile_complete'] ?? false,
              totalKonseling: dashboardData['total_konseling'] ?? 0,
              sesiMendatang: dashboardData['sesi_mendatang'] ?? 0,
              pengajuanTerakhir: dashboardData['pengajuan_terakhir'] != null
                  ? mahasiswa.PengajuanKonseling.fromJson(
                      dashboardData['pengajuan_terakhir'],
                    )
                  : null,
              jadwalAktif:
                  (dashboardData['jadwal_aktif'] as List<dynamic>?)
                          ?.map(
                            (e) => mahasiswa.PengajuanKonseling.fromJson(e),
                          )
                          .toList() ??
                      [],
              // Sebelumnya tidak diisi sama sekali -> tombol "Keluar" di
              // sidebar/topbar mahasiswa tidak berfungsi. Sekarang diisi
              // dengan _handleLogout di atas.
              onLogout: _handleLogout,
            );
        }

        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            pageBuilder: (_, anim, __) => destination,
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 300),
          ),
          (route) => false,
        );
      } else {
        print('ERROR MESSAGE: ${response['message']}');
        setState(() {
          errorMessage = response['message']?.toString() ??
              'Username atau password salah.';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Tidak dapat terhubung ke server. Coba lagi.';
      });
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECEFF3),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: FadeTransition(
              opacity: _fadeIn,
              child: SlideTransition(
                position: _slideUp,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ── BRAND BAR ──
                      Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0xFF6D5B8C),
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(6)),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 18),
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/images/SIKOMA-Logo1.png',
                              height: 40,
                              width: 40,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'S I K O M A',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Sistem Informasi Konseling Mahasiswa',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // ── CARD ──
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFE4E7ED)),
                          borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(6)),
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── TITLE ──
                            const Text(
                              'Masuk ke Akun Anda',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF111827),
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Masukkan kredensial untuk melanjutkan',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF9098A8),
                              ),
                            ),
                            const SizedBox(height: 22),

                            // ── ERROR NOTICE ──
                            if (errorMessage != null) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFDF2F2),
                                  border: const Border(
                                    left: BorderSide(
                                        color: Color(0xFFE53E3E), width: 4),
                                    top: BorderSide(
                                        color: Color(0xFFF5C6C6)),
                                    right: BorderSide(
                                        color: Color(0xFFF5C6C6)),
                                    bottom: BorderSide(
                                        color: Color(0xFFF5C6C6)),
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.info_outline,
                                        size: 15, color: Color(0xFFE53E3E)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        errorMessage!,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF9B2C2C),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // ── USERNAME ──
                            const _FieldLabel(label: 'Username'),
                            const SizedBox(height: 6),
                            _InputField(
                              controller: usernameController,
                              hint: 'Masukkan username Anda',
                              prefixIcon: Icons.mail_outline,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 14),

                            // ── PASSWORD ──
                            const _FieldLabel(label: 'Password'),
                            const SizedBox(height: 6),
                            _InputField(
                              controller: passwordController,
                              hint: 'Masukkan password Anda',
                              prefixIcon: Icons.lock_outline,
                              obscure: obscurePassword,
                              onToggleObscure: () => setState(
                                  () => obscurePassword = !obscurePassword),
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _login(),
                            ),
                            const SizedBox(height: 20),

                            // ── SUBMIT ──
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6D5B8C),
                                  disabledBackgroundColor:
                                      const Color(0xFFB8ADCC),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'MASUK',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ── FOOTER ──
                      const SizedBox(height: 20),
                      Text(
                        '© ${DateTime.now().year} Sistem Informasi Konseling Mahasiswa',
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFFC2CEDF)),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Color(0xFF374151),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final bool obscure;
  final VoidCallback? onToggleObscure;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  const _InputField({
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    this.obscure = false,
    this.onToggleObscure,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      style: const TextStyle(fontSize: 13, color: Color(0xFF111827)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFB8C0CC), fontSize: 13),
        prefixIcon:
            Icon(prefixIcon, size: 16, color: const Color(0xFF9098A8)),
        suffixIcon: onToggleObscure != null
            ? IconButton(
                onPressed: onToggleObscure,
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 16,
                  color: const Color(0xFF9098A8),
                ),
              )
            : null,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE4E7ED)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
              const BorderSide(color: Color(0xFF3B6FD4), width: 1.5),
        ),
      ),
    );
  }
}