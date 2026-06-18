import 'package:flutter/material.dart';
import 'login_screen.dart';

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen>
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
    _fadeIn =
        CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToLogin(String role) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => LoginScreen(role: role),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 250),
      ),
    );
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
                          borderRadius: BorderRadius.vertical(
                              top: Radius.circular(6)),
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
                                Text('S I K O M A',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        letterSpacing: 0.5)),
                                SizedBox(height: 2),
                                Text('Sistem Informasi Konseling Mahasiswa',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.white70)),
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
                          border: Border.all(
                              color: const Color(0xFFE4E7ED)),
                          borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(6)),
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Image.asset(
                                'assets/images/SIKOMA-Logo2.png',
                                height: 72,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Center(
                              child: Text('Masuk sebagai',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF111827),
                                      letterSpacing: -0.3)),
                            ),
                            const SizedBox(height: 4),
                            const Center(
                              child: Text(
                                  'Pilih peran Anda untuk melanjutkan',
                                  style: TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFF9098A8))),
                            ),
                            const SizedBox(height: 28),
                            _RoleButton(
                              label: 'Mahasiswa',
                              description: 'Akses layanan konseling',
                              icon: Icons.school_outlined,
                              onTap: () => _goToLogin('mahasiswa'),
                            ),
                            const SizedBox(height: 10),
                            _RoleButton(
                              label: 'Konselor',
                              description: 'Kelola sesi konseling',
                              icon: Icons.people_outline,
                              onTap: () => _goToLogin('konselor'),
                            ),
                            const SizedBox(height: 10),
                            _RoleButton(
                              label: 'Administrator',
                              description: 'Manajemen sistem',
                              icon: Icons.shield_outlined,
                              onTap: () => _goToLogin('admin'),
                            ),
                          ],
                        ),
                      ),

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

class _RoleButton extends StatefulWidget {
  final String label, description;
  final IconData icon;
  final VoidCallback onTap;

  const _RoleButton({
    required this.label,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_RoleButton> createState() => _RoleButtonState();
}

class _RoleButtonState extends State<_RoleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: _pressed ? const Color(0xFF6D5B8C) : Colors.white,
          border: Border.all(
            color: _pressed
                ? const Color(0xFF6D5B8C)
                : const Color(0xFFE4E7ED),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: _pressed
                    ? Colors.white.withOpacity(0.15)
                    : const Color(0xFFF0ECF8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(widget.icon,
                  size: 18,
                  color: _pressed
                      ? Colors.white
                      : const Color(0xFF6D5B8C)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 120),
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: _pressed
                            ? Colors.white
                            : const Color(0xFF111827)),
                    child: Text(widget.label),
                  ),
                  const SizedBox(height: 2),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 120),
                    style: TextStyle(
                        fontSize: 11.5,
                        color: _pressed
                            ? Colors.white70
                            : const Color(0xFF9098A8)),
                    child: Text(widget.description),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                size: 18,
                color: _pressed
                    ? Colors.white70
                    : const Color(0xFFC2CEDF)),
          ],
        ),
      ),
    );
  }
}