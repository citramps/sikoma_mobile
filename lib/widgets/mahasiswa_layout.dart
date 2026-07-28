import 'package:flutter/material.dart';

enum MahasiswaRoute {
  dashboard,
  pilihJadwal,
  riwayat,
  profil
}

const _kNavy   = Color(0xFF6D5B8C);
const _kBorder = Color(0xFFE4E7ED);
const _kBg     = Color(0xFFF5F6F8);
const _kSidebarW = 240.0;

class MahasiswaLayout extends StatefulWidget {
  final String title;
  final String namaUser;
  final MahasiswaRoute activeRoute;
  final Widget child;
  final VoidCallback? onLogout;
  final void Function(MahasiswaRoute)? onNavigate;

  const MahasiswaLayout({
    super.key,
    required this.title,
    required this.namaUser,
    required this.activeRoute,
    required this.child,
    this.onLogout,
    this.onNavigate,
  });

  @override
  State<MahasiswaLayout> createState() => _MahasiswaLayoutState();
}

class _MahasiswaLayoutState extends State<MahasiswaLayout> {
  bool _sidebarOpen = false;

  String get _initials {
    final parts = widget.namaUser.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return widget.namaUser.isNotEmpty
        ? widget.namaUser[0].toUpperCase()
        : 'M';
  }

  void _toggle() => setState(() => _sidebarOpen = !_sidebarOpen);
  void _close()  => setState(() => _sidebarOpen = false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Stack(
          children: [
            // ── SHELL: topbar + content ──
            Column(
              children: [
                _Topbar(
                  title: widget.title,
                  namaUser: widget.namaUser,
                  initials: _initials,
                  onMenuTap: _toggle,
                  onProfile: () {
                    _close();
                    widget.onNavigate?.call(MahasiswaRoute.profil);
                  },
                  onLogout: widget.onLogout,
                ),
                Expanded(child: widget.child),
              ],
            ),

            // ── BACKDROP ──
            if (_sidebarOpen)
              GestureDetector(
                onTap: _close,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.45),
                ),
              ),

            // ── SIDEBAR ──
            AnimatedPositioned(
              duration: const Duration(milliseconds: 230),
              curve: Curves.easeInOut,
              left: _sidebarOpen ? 0 : -_kSidebarW,
              top: 0, bottom: 0,
              width: _kSidebarW,
              child: _Sidebar(
                namaUser: widget.namaUser,
                initials: _initials,
                activeRoute: widget.activeRoute,
                onNavigate: (r) {
                  _close();
                  widget.onNavigate?.call(r);
                },
                onLogout: widget.onLogout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════
// SIDEBAR
// ════════════════════════════════════════
class _Sidebar extends StatelessWidget {
  final String namaUser, initials;
  final MahasiswaRoute activeRoute;
  final void Function(MahasiswaRoute) onNavigate;
  final VoidCallback? onLogout;

  const _Sidebar({
    required this.namaUser,
    required this.initials,
    required this.activeRoute,
    required this.onNavigate,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _kNavy,
      elevation: 16,
      shadowColor: Colors.black.withValues(alpha: 0.38),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── BRAND ──
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 34, height: 34,
                  child: Image.asset(
                    'assets/images/SIKOMA-Logo1.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(Icons.psychology_outlined,
                          size: 18,
                          color: Colors.white.withValues(alpha: 0.7)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'S I K O M A',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Sistem Informasi Konseling Mahasiswa',
                        style: TextStyle(
                          fontSize: 9.5,
                          color: Colors.white.withValues(alpha: 0.54),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── NAV ──
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _NavLabel(label: 'Menu Utama'),
                  _NavLink(
                    icon: Icons.grid_view_rounded,
                    label: 'Dashboard',
                    active: activeRoute == MahasiswaRoute.dashboard,
                    onTap: () => onNavigate(MahasiswaRoute.dashboard),
                  ),
                  _NavLink(
                    icon: Icons.calendar_today_outlined,
                    label: 'Pilih Jadwal',
                    active: activeRoute == MahasiswaRoute.pilihJadwal,
                    onTap: () => onNavigate(MahasiswaRoute.pilihJadwal),
                  ),
                  _NavLink(
                    icon: Icons.description_outlined,
                    label: 'Riwayat Konseling',
                    active: activeRoute == MahasiswaRoute.riwayat,
                    onTap: () => onNavigate(MahasiswaRoute.riwayat),
                  ),

                ],
              ),
            ),
          ),

          // ── USER FOOTER ──
          Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        namaUser,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Mahasiswa',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withValues(alpha: 0.45),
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
    );
  }
}

class _NavLabel extends StatelessWidget {
  final String label;
  const _NavLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: Colors.white.withValues(alpha: 0.38),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavLink({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          color: active
              ? Colors.white.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Stack(
          children: [
            if (active)
              Positioned(
                left: 0, top: 10, bottom: 10,
                child: Container(
                  width: 3,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(3),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 9),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 17,
                    color: active
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: active
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.6),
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
}

// ════════════════════════════════════════
// TOPBAR
// ════════════════════════════════════════
class _Topbar extends StatelessWidget {
  final String title, namaUser, initials;
  final VoidCallback onMenuTap;
  final VoidCallback? onProfile;
  final VoidCallback? onLogout;

  const _Topbar({
    required this.title,
    required this.namaUser,
    required this.initials,
    required this.onMenuTap,
    this.onProfile,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _kBorder)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: onMenuTap,
            child: const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.menu_rounded, size: 20, color: _kNavy),
            ),
          ),

          // Judul halaman — dibatasi lebarnya & dipotong "..." kalau kepanjangan,
          // supaya tidak berebut tempat dengan nama user di kanan.
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _kNavy,
                letterSpacing: -0.2,
              ),
            ),
          ),

          const SizedBox(width: 8),

          PopupMenuButton<String>(
            offset: const Offset(0, 36),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
              side: const BorderSide(color: _kBorder),
            ),
            elevation: 8,
            color: Colors.white,
            onSelected: (val) {
              if (val == 'profile') onProfile?.call();
              if (val == 'logout')  onLogout?.call();
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'profile',
                height: 38,
                child: Text(
                  'Profil Saya',
                  style: TextStyle(fontSize: 12.5, color: Colors.grey[800]),
                ),
              ),
              const PopupMenuDivider(height: 1),
              const PopupMenuItem(
                value: 'logout',
                height: 38,
                child: Text(
                  'Keluar',
                  style: TextStyle(
                      fontSize: 12.5, color: Color(0xFFC0392B)),
                ),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              // Batasi lebar maksimum area avatar+nama+chevron.
              // Ini yang paling sering meluber di layar sempit karena
              // sebelumnya Text(namaUser) tidak dibatasi sama sekali.
              constraints: const BoxConstraints(maxWidth: 140),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28, height: 28,
                    decoration: const BoxDecoration(
                      color: _kNavy,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      namaUser,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _kNavy,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(Icons.keyboard_arrow_down,
                      size: 15, color: _kNavy),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}