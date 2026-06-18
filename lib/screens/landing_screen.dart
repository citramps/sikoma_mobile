import 'package:flutter/material.dart';
import 'auth/login_screen.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => const LoginScreen(role: 'mahasiswa'),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECEFF3),
      body: SafeArea(
        child: Column(
          children: [
            // ── NAVBAR ──
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE4E7ED)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/SIKOMA-Logo2.png',
                        height: 28,
                        width: 28,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 8),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'S I K O M A',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6D5B8C),
                              letterSpacing: 1.0,
                            ),
                          ),
                          SizedBox(height: 1),
                          Text(
                            'Sistem Informasi Konseling Mahasiswa',
                            style: TextStyle(
                              fontSize: 9,
                              color: Color(0xFF9098A9),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: _goToLogin,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6D5B8C),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        'Masuk',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── BODY ──
            Expanded(
              child: SingleChildScrollView(
                child: FadeTransition(
                  opacity: _fadeIn,
                  child: SlideTransition(
                    position: _slideUp,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // HERO
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border:
                                  Border.all(color: const Color(0xFFE4E7ED)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 12),
                                const Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Sistem Informasi\nKonseling ',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF111827),
                                          height: 1.3,
                                          letterSpacing: -0.4,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Mahasiswa',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF6D5B8C),
                                          height: 1.3,
                                          letterSpacing: -0.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'SIKOMA memfasilitasi pengajuan konseling, pengelolaan jadwal, dan pemantauan layanan secara terintegrasi dalam satu sistem.',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF6B7585),
                                    height: 1.7,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 10),

                          // TENTANG
                          _SectionHeader(
                            label: 'TENTANG SIKOMA',
                            title: 'Konseling yang Mudah,\nTerstruktur, dan Terintegrasi',
                            desc:
                                'Dikembangkan untuk membantu mahasiswa mengakses layanan konseling kesehatan mental secara lebih mudah dan terdokumentasi.',
                          ),

                          const SizedBox(height: 10),

                          _RoleInfoCard(
                            badge: 'MAHASISWA',
                            badgeColor: const Color(0xFFEEF3FF),
                            badgeTextColor: const Color(0xFF2A55B8),
                            badgeIcon: _IconMahasiswa(),
                            title: 'Akses Layanan Konseling',
                            desc:
                                'Mahasiswa dapat mengajukan konseling dan memilih jadwal yang sesuai.',
                            items: const [
                              'Ajukan konseling',
                              'Pilih konselor & jadwal',
                              'Pantau status pengajuan',
                              'Lihat riwayat sesi',
                            ],
                          ),

                          const SizedBox(height: 10),

                          _RoleInfoCard(
                            badge: 'KONSELOR',
                            badgeColor: const Color(0xFFEDFAF4),
                            badgeTextColor: const Color(0xFF1A8C5B),
                            badgeIcon: _IconKonselor(),
                            title: 'Kelola Sesi Konseling',
                            desc:
                                'Konselor dapat mengatur jadwal dan mengelola data sesi konseling mahasiswa.',
                            items: const [
                              'Atur ketersediaan jadwal',
                              'Terima atau tolak pengajuan',
                              'Catat hasil sesi',
                              'Pantau histori konseling',
                            ],
                          ),

                          const SizedBox(height: 10),

                          _RoleInfoCard(
                            badge: 'ADMINISTRATOR',
                            badgeColor: const Color(0xFFF3F4F6),
                            badgeTextColor: const Color(0xFF374151),
                            badgeIcon: _IconAdmin(),
                            title: 'Manajemen Sistem',
                            desc:
                                'Admin memantau seluruh aktivitas layanan konseling dan mengelola data pengguna.',
                            items: const [
                              'Monitoring seluruh pengajuan',
                              'Manajemen pengguna',
                              'Laporan & statistik',
                              'Konfigurasi sistem',
                            ],
                          ),

                          const SizedBox(height: 10),

                          // ALUR
                          _AlurSection(),

                          const SizedBox(height: 20),

                          // FOOTER
                          Center(
                            child: Text(
                              '© ${DateTime.now().year} Sistem Informasi Konseling Kesehatan Mental Mahasiswa',
                              style: const TextStyle(
                                fontSize: 9.5,
                                color: Color(0xFFC2CEDF),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),

                          const SizedBox(height: 8),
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
}

// ── SECTION HEADER ──
class _SectionHeader extends StatelessWidget {
  final String label, title, desc;
  const _SectionHeader(
      {required this.label, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE4E7ED)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF6D5B8C),
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
              height: 1.35,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            desc,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF9098A9),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ── ROLE INFO CARD ──
class _RoleInfoCard extends StatelessWidget {
  final String badge, title, desc;
  final Color badgeColor, badgeTextColor;
  final Widget badgeIcon;
  final List<String> items;

  const _RoleInfoCard({
    required this.badge,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.badgeIcon,
    required this.title,
    required this.desc,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE4E7ED)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                badgeIcon,
                const SizedBox(width: 5),
                Text(
                  badge,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    color: badgeTextColor,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF9098A9),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(color: Color(0xFFF0F2F5), height: 1),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: Color(0xFFC2CEDF),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6B7585),
                    ),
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

// ── ALUR SECTION ──
class _AlurSection extends StatelessWidget {
  const _AlurSection();

  static const _steps = [
    _AlurData('01', 'Login', 'Masuk menggunakan akun institusi'),
    _AlurData('02', 'Lengkapi Profil', 'Isi data diri dan kebutuhan konseling'),
    _AlurData('03', 'Pilih Konselor', 'Temukan konselor yang sesuai'),
    _AlurData('04', 'Pilih Jadwal', 'Tentukan waktu sesi yang tersedia'),
    _AlurData('05', 'Ajukan Permohonan', 'Kirim pengajuan dan tunggu konfirmasi'),
    _AlurData('06', 'Sesi Konseling', 'Jalani sesi bersama konselor'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE4E7ED)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF0F2F5)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'ALUR PENGGUNAAN',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6D5B8C),
                    letterSpacing: 1.0,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Enam Langkah Menuju\nSesi Konseling',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                    height: 1.35,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Proses sederhana dan terstruktur dari awal hingga selesai.',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF9098A9),
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),

          // Steps
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: List.generate(_steps.length, (i) {
                final step = _steps[i];
                final isLast = i == _steps.length - 1;
                return _AlurStepRow(
                  num: step.num,
                  name: step.name,
                  sub: step.sub,
                  isLast: isLast,
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlurData {
  final String num, name, sub;
  const _AlurData(this.num, this.name, this.sub);
}

class _AlurStepRow extends StatelessWidget {
  final String num, name, sub;
  final bool isLast;

  const _AlurStepRow({
    required this.num,
    required this.name,
    required this.sub,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left: circle + line
          SizedBox(
            width: 56,
            child: Column(
              children: [
                const SizedBox(height: 14),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isLast
                        ? const Color(0xFF6D5B8C)
                        : const Color(0xFFF0ECF8),
                    border: Border.all(
                      color: isLast
                          ? const Color(0xFF6D5B8C)
                          : const Color(0xFFC9BCDF),
                      width: 1.5,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      num,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: isLast
                            ? Colors.white
                            : const Color(0xFF6D5B8C),
                      ),
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: const Color(0xFFE8E2F3),
                    ),
                  ),
              ],
            ),
          ),

          // Right: content
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(top: 14, bottom: 14, right: 16),
              decoration: isLast
                  ? null
                  : const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFF5F5F7)),
                      ),
                    ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF9098A9),
                    ),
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

// ── BADGE ICONS ──
class _IconMahasiswa extends StatelessWidget {
  const _IconMahasiswa();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 10,
      height: 10,
      child: CustomPaint(painter: _MahasiswaPainter()),
    );
  }
}

class _MahasiswaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2A55B8)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final s = size.width;
    // hat top
    final path1 = Path()
      ..moveTo(0, s * 0.45)
      ..lineTo(s * 0.5, s * 0.15)
      ..lineTo(s, s * 0.45)
      ..lineTo(s * 0.5, s * 0.75)
      ..close();
    canvas.drawPath(path1, paint);
    // brim
    canvas.drawLine(Offset(0, s * 0.45), Offset(s, s * 0.45), paint);
    // tassel line
    canvas.drawLine(Offset(s, s * 0.45), Offset(s, s * 0.72), paint);
    canvas.drawLine(Offset(s, s * 0.72), Offset(s, s * 0.85), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _IconKonselor extends StatelessWidget {
  const _IconKonselor();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 10,
      height: 10,
      child: CustomPaint(painter: _KonselorPainter()),
    );
  }
}

class _KonselorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A8C5B)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final s = size.width;
    // head circle
    canvas.drawCircle(Offset(s * 0.5, s * 0.3), s * 0.2, paint);
    // body arc
    final path = Path()
      ..moveTo(0, s)
      ..quadraticBezierTo(0, s * 0.6, s * 0.5, s * 0.6)
      ..quadraticBezierTo(s, s * 0.6, s, s);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _IconAdmin extends StatelessWidget {
  const _IconAdmin();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 10,
      height: 10,
      child: CustomPaint(painter: _AdminPainter()),
    );
  }
}

class _AdminPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF374151)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final s = size.width;
    final path = Path()
      ..moveTo(s * 0.5, 0)
      ..lineTo(s, s * 0.2)
      ..lineTo(s, s * 0.55)
      ..quadraticBezierTo(s * 0.5, s, 0, s * 0.55)
      ..lineTo(0, s * 0.2)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}