import 'package:flutter/material.dart';
import '../../widgets/mahasiswa_layout.dart';
import '../../widgets/mahasiswa_navigation.dart';
import 'detail_pengajuan_screen.dart';

// ── MODEL ──
class PengajuanKonseling {
  final int id;
  final String status;
  final String jenisKonseling;
  final String namaKonselor;
  final DateTime tanggalKonseling;
  final String jamMulai;
  final String jamSelesai;
  final String? lokasiKonseling;
  final String? linkKonseling;

  PengajuanKonseling({
    required this.id,
    required this.status,
    required this.jenisKonseling,
    required this.namaKonselor,
    required this.tanggalKonseling,
    required this.jamMulai,
    required this.jamSelesai,
    this.lokasiKonseling,
    this.linkKonseling,
  });

  factory PengajuanKonseling.fromJson(Map<String, dynamic> json) {
    return PengajuanKonseling(
      id: json['id'],
      status: json['status'],
      jenisKonseling: json['jenis_konseling'] ?? '',
      namaKonselor: json['konselor']?['nama'] ?? '-',
      tanggalKonseling: DateTime.parse(json['tanggal_konseling']),
      jamMulai: json['jam_mulai'] ?? '',
      jamSelesai: json['jam_selesai'] ?? '',
      lokasiKonseling:
          json['lokasi_konseling_final'] ?? json['lokasi_konseling'],
      linkKonseling: json['link_konseling'],
    );
  }
}

// ── WARNA ──
const kPurple      = Color(0xFF6D5B8C);
const kPurpleLight = Color(0xFFF0ECF8);
const kBorder      = Color(0xFFE4E7ED);
const kGrayText    = Color(0xFF6B7585);
const kDarkText    = Color(0xFF111827);
const kBg          = Color(0xFFF5F6F8);

class DashboardScreen extends StatefulWidget {
  final int userId;

  final String namaUser;
  final bool profileComplete;
  final int totalKonseling;
  final int sesiMendatang;
  final PengajuanKonseling? pengajuanTerakhir;
  final List<PengajuanKonseling> jadwalAktif;

  final void Function(MahasiswaRoute)? onNavigate;
  final VoidCallback? onLogout;

  const DashboardScreen({
    super.key,

    required this.userId,

    required this.namaUser,
    required this.profileComplete,
    required this.totalKonseling,
    required this.sesiMendatang,
    this.pengajuanTerakhir,
    required this.jadwalAktif,
    this.onNavigate,
    this.onLogout,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // ── HELPERS ──
  String _reminderLabel(DateTime tgl) {
  final now = DateTime.now();
  final todayDate  = DateTime(now.year, now.month, now.day);
  final targetDate = DateTime(tgl.year, tgl.month, tgl.day);
  final diff = targetDate.difference(todayDate).inDays;

  if (diff < 0) return 'Sudah Lewat';
  if (diff == 0) return 'Hari Ini';
  if (diff == 1) return 'Besok';
  return '$diff Hari Lagi';
}

  String _formatTanggal(DateTime d) {
    const hari = [
      'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
    ];
    const bulan = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${hari[d.weekday - 1]}, ${d.day} ${bulan[d.month]} ${d.year}';
  }

  String _formatJam(String jam) =>
      jam.length > 5 ? jam.substring(0, 5) : jam;

  // ── STATUS COLORS ──
  Color _statusBg(String s) {
    switch (s) {
      case 'diterima': return const Color(0xFFF0FAF4);
      case 'ditolak':  return const Color(0xFFFFF0F0);
      case 'selesai':  return const Color(0xFFF2F6FF);
      default:         return const Color(0xFFFFF8E6);
    }
  }

  Color _statusFg(String s) {
    switch (s) {
      case 'diterima': return const Color(0xFF1A5C38);
      case 'ditolak':  return const Color(0xFF7A1A1A);
      case 'selesai':  return const Color(0xFF1A3A70);
      default:         return const Color(0xFF92650A);
    }
  }

  Color _statusDot(String s) {
    switch (s) {
      case 'diterima': return const Color(0xFF2ECC71);
      case 'ditolak':  return const Color(0xFFE74C3C);
      case 'selesai':  return const Color(0xFF3A6FCF);
      default:         return const Color(0xFFF0A500);
    }
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'pending':  return 'Menunggu';
      case 'diterima': return 'Disetujui';
      case 'ditolak':  return 'Ditolak';
      case 'selesai':  return 'Selesai';
      default:         return s;
    }
  }

  void _goToDetailPengajuan(int pengajuanId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPengajuanScreen(
          pengajuanId: pengajuanId,
          mahasiswaId : widget.userId,
          namaUser    : widget.namaUser,
        ),
      ),
    );
  }

  void _handleNavigate(MahasiswaRoute route) {
    MahasiswaNav.go(
      context,
      route,
      namaUser       : widget.namaUser,
      userId         : widget.userId,
      profileComplete: widget.profileComplete,
      onLogout       : widget.onLogout,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reminders =
        widget.jadwalAktif.where((j) => j.status == 'diterima').toList();

    return MahasiswaLayout(
      title: 'Dashboard',
      namaUser: widget.namaUser,
      activeRoute: MahasiswaRoute.dashboard,
      onNavigate: _handleNavigate,
      onLogout: widget.onLogout,
      child: FadeTransition(
        opacity: _fade,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WelcomeBanner(namaUser: widget.namaUser),
              const SizedBox(height: 12),

              // ── NOTICES ──
              if (widget.profileComplete)
                _Notice(
                  type: 'success',
                  text: 'Data diri sudah lengkap.',
                  linkText: 'Edit Data',
                  onLinkTap: () => _handleNavigate(MahasiswaRoute.profil),
                )
              else
                _Notice(
                  type: 'warning',
                  text: 'Perbarui data diri Anda sebelum mengajukan konseling.',
                  linkText: 'Klik di sini',
                  onLinkTap: () => _handleNavigate(MahasiswaRoute.profil),
                ),

              if (widget.jadwalAktif.isEmpty) ...[
                const SizedBox(height: 4),
                const _Notice(
                  type: 'info',
                  text: 'Anda belum memiliki sesi konseling aktif.',
                ),
              ],

              const SizedBox(height: 12),

              // ── STAT CARDS ──
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Total Konseling',
                      value: '${widget.totalKonseling}',
                      sub: 'Sesi selesai',
                      icon: Icons.chat_bubble_outline,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: 'Sesi Mendatang',
                      value: '${widget.sesiMendatang}',
                      sub: 'Terkonfirmasi',
                      icon: Icons.calendar_today_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _StatusCard(
                pengajuan: widget.pengajuanTerakhir,
                statusBg: _statusBg,
                statusFg: _statusFg,
                statusDot: _statusDot,
                statusLabel: _statusLabel,
                onDetail: () {
                  if (widget.pengajuanTerakhir != null) {
                    _goToDetailPengajuan(widget.pengajuanTerakhir!.id);
                  }
                },
              ),

              // ── JADWAL AKTIF ──
              if (widget.jadwalAktif.isNotEmpty) ...[
                const SizedBox(height: 16),
                const _SectionHeader(title: 'Jadwal Konseling'),
                const SizedBox(height: 8),
                ...widget.jadwalAktif.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _JadwalItem(
                        item: item,
                        formatTanggal: _formatTanggal,
                        formatJam: _formatJam,
                        statusBg: _statusBg,
                        statusFg: _statusFg,
                        statusDot: _statusDot,
                        onDetail: () => _goToDetailPengajuan(item.id),
                      ),
                    )),

                // ── REMINDER ──
                const SizedBox(height: 16),
                const _SectionHeader(title: 'Reminder Konseling'),
                const SizedBox(height: 8),
                if (reminders.isNotEmpty)
                  ...reminders.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _ReminderItem(
                          item: item,
                          label: _reminderLabel(item.tanggalKonseling),
                          formatTanggal: _formatTanggal,
                          formatJam: _formatJam,
                        ),
                      ))
                else
                  const _ReminderEmpty(),
              ],

              // ── STEPS ──
              const SizedBox(height: 16),
              const _SectionHeader(title: 'Cara Menggunakan'),
              const SizedBox(height: 8),
              _StepsRow(
                profileComplete: widget.profileComplete,
                onStep1: () => _handleNavigate(MahasiswaRoute.pilihJadwal),
              ),

              // ── INFO FOOTER ──
              const SizedBox(height: 16),
              const _InfoFooter(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════
// SUB-WIDGETS
// ════════════════════════════════════════

class _WelcomeBanner extends StatelessWidget {
  final String namaUser;
  const _WelcomeBanner({required this.namaUser});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        color: kPurple,
        padding: const EdgeInsets.all(20),
        child: Stack(
          children: [
            Positioned(
              right: -30, top: -30,
              child: Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SISTEM LAYANAN KONSELING',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.6),
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Selamat Datang,\n$namaUser',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ruang aman untuk mendengar, berbagi, dan bertumbuh.',
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.24)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Konseling Mahasiswa',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final String type;
  final String text;
  final String? linkText;
  final VoidCallback? onLinkTap;

  const _Notice({
    required this.type,
    required this.text,
    this.linkText,
    this.onLinkTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bg, border, fg;
    IconData icon;
    switch (type) {
      case 'success':
        bg = const Color(0xFFF0FAF4);
        border = const Color(0xFF2ECC71);
        fg = const Color(0xFF1A5C38);
        icon = Icons.check;
        break;
      case 'warning':
        bg = const Color(0xFFFFFBF0);
        border = const Color(0xFFF0A500);
        fg = const Color(0xFF6B4C00);
        icon = Icons.info_outline;
        break;
      default:
        bg = const Color(0xFFF2F6FF);
        border = const Color(0xFF3A6FCF);
        fg = const Color(0xFF1A3A70);
        icon = Icons.info_outline;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 0),
      decoration: BoxDecoration(
        color: bg,
        border: Border(left: BorderSide(color: border, width: 3)),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Row(
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(fontSize: 12.5, color: fg),
                children: [
                  TextSpan(text: text),
                  if (linkText != null) ...[
                    const TextSpan(text: ' '),
                    WidgetSpan(
                      child: GestureDetector(
                        onTap: onLinkTap,
                        child: Text(
                          linkText!,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: fg,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value, sub;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontSize: 11.5, color: kGrayText)),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: kDarkText,
                        height: 1)),
                const SizedBox(height: 2),
                Text(sub,
                    style: const TextStyle(
                        fontSize: 10.5, color: Color(0xFF9098A9))),
              ],
            ),
          ),
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: kPurpleLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: kPurple),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final PengajuanKonseling? pengajuan;
  final Color Function(String) statusBg, statusFg, statusDot;
  final String Function(String) statusLabel;
  final VoidCallback onDetail;

  const _StatusCard({
    required this.pengajuan,
    required this.statusBg,
    required this.statusFg,
    required this.statusDot,
    required this.statusLabel,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Status Pengajuan',
                    style: TextStyle(fontSize: 11.5, color: kGrayText)),
                const SizedBox(height: 8),
                if (pengajuan != null) ...[
                  _StatusBadge(
                    label: statusLabel(pengajuan!.status),
                    bg: statusBg(pengajuan!.status),
                    fg: statusFg(pengajuan!.status),
                    dot: statusDot(pengajuan!.status),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onDetail,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: kBorder),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('Lihat Detail',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: kPurple)),
                    ),
                  ),
                ] else ...[
                  const _StatusBadge(
                    label: 'Belum ada',
                    bg: Color(0xFFF5F6F8),
                    fg: kGrayText,
                    dot: Color(0xFF9098A9),
                  ),
                  const SizedBox(height: 4),
                  const Text('Belum ada pengajuan',
                      style:
                          TextStyle(fontSize: 11, color: Color(0xFF9098A9))),
                ],
              ],
            ),
          ),
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: kPurpleLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.description_outlined,
                size: 17, color: kPurple),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color bg, fg, dot;

  const _StatusBadge({
    required this.label,
    required this.bg,
    required this.fg,
    required this.dot,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 6, height: 6,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  fontSize: 11.5, fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title,
        style: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w700, color: kDarkText));
  }
}

class _JadwalItem extends StatelessWidget {
  final PengajuanKonseling item;
  final String Function(DateTime) formatTanggal;
  final String Function(String) formatJam;
  final Color Function(String) statusBg, statusFg, statusDot;
  final VoidCallback onDetail;

  const _JadwalItem({
    required this.item,
    required this.formatTanggal,
    required this.formatJam,
    required this.statusBg,
    required this.statusFg,
    required this.statusDot,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Konselor: ${item.namaKonselor}',
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF9098A9))),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: kPurpleLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(item.jenisKonseling,
                      style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: kPurple)),
                ),
                const SizedBox(height: 6),
                _IconRow(
                  icon: Icons.calendar_today_outlined,
                  text: formatTanggal(item.tanggalKonseling),
                ),
                const SizedBox(height: 3),
                _IconRow(
                  icon: Icons.access_time_outlined,
                  text:
                      '${formatJam(item.jamMulai)} – ${formatJam(item.jamSelesai)} WIB',
                ),
                if (item.status == 'diterima' &&
                    (item.lokasiKonseling?.isNotEmpty ?? false)) ...[
                  const SizedBox(height: 3),
                  _IconRow(
                    icon: Icons.location_on_outlined,
                    text: item.lokasiKonseling!,
                  ),
                ],
                const SizedBox(height: 6),
                _StatusBadge(
                  label: item.status == 'pending'
                      ? 'Menunggu konfirmasi'
                      : 'Dikonfirmasi',
                  bg: statusBg(item.status),
                  fg: statusFg(item.status),
                  dot: statusDot(item.status),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDetail,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: kBorder),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('Detail',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: kPurple)),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _IconRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 12, color: const Color(0xFF9098A9)),
        const SizedBox(width: 5),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF3A3D45))),
        ),
      ],
    );
  }
}

class _ReminderItem extends StatelessWidget {
  final PengajuanKonseling item;
  final String label;
  final String Function(DateTime) formatTanggal;
  final String Function(String) formatJam;

  const _ReminderItem({
    required this.item,
    required this.label,
    required this.formatTanggal,
    required this.formatJam,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30, height: 30,
            decoration: BoxDecoration(
              color: kPurpleLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.notifications_outlined,
                size: 14, color: kPurple),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: kPurple,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 3),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF3A3D45)),
                    children: [
                      const TextSpan(text: 'Sesi konseling dengan '),
                      TextSpan(
                        text: item.namaKonselor,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                          text: ' pukul ${formatJam(item.jamMulai)} WIB'),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatTanggal(item.tanggalKonseling)}'
                  '${(item.lokasiKonseling?.isNotEmpty ?? false) ? ' · ${item.lokasiKonseling}' : ''}',
                  style: const TextStyle(
                      fontSize: 10.5, color: Color(0xFF9098A9)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderEmpty extends StatelessWidget {
  const _ReminderEmpty();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Container(
            width: 30, height: 30,
            decoration: BoxDecoration(
              color: kPurpleLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.notifications_outlined,
                size: 14, color: kPurple),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MENUNGGU',
                  style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF9098A9),
                      letterSpacing: 0.8)),
              SizedBox(height: 2),
              Text('Reminder aktif setelah pengajuan\ndikonfirmasi konselor.',
                  style:
                      TextStyle(fontSize: 12, color: Color(0xFF9098A9))),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepsRow extends StatelessWidget {
  final bool profileComplete;
  final VoidCallback onStep1;

  const _StepsRow({
    required this.profileComplete,
    required this.onStep1,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: profileComplete ? onStep1 : null,
            child: _StepCard(
              num: '01',
              title: 'Pilih Jadwal',
              desc: 'Tentukan waktu yang sesuai.',
              enabled: profileComplete,
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: _StepCard(
            num: '02',
            title: 'Isi Formulir',
            desc: 'Lengkapi formulir pengajuan.',
            enabled: true,
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: _StepCard(
            num: '03',
            title: 'Konseling',
            desc: 'Bertemu dengan konselor.',
            enabled: true,
          ),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  final String num, title, desc;
  final bool enabled;

  const _StepCard({
    required this.num,
    required this.title,
    required this.desc,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: kBorder),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30, height: 30,
              decoration: BoxDecoration(
                color: kPurple,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Center(
                child: Text(num,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(height: 8),
            Text(title,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kDarkText)),
            const SizedBox(height: 2),
            Text(desc,
                style: const TextStyle(
                    fontSize: 10.5, color: kGrayText, height: 1.4)),
          ],
        ),
      ),
    );
  }
}

class _InfoFooter extends StatelessWidget {
  const _InfoFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30, height: 30,
            decoration: BoxDecoration(
              color: kPurpleLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.lightbulb_outline,
                size: 14, color: kPurple),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mengapa Konseling Penting?',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: kDarkText)),
                SizedBox(height: 4),
                Text(
                  'Layanan konseling membantu mahasiswa mengatasi berbagai tantangan akademik, personal, dan karir. Konselor profesional siap memberikan dukungan dan bimbingan.',
                  style: TextStyle(
                      fontSize: 12, color: kGrayText, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}