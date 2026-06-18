import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/mahasiswa_layout.dart';
import '../../widgets/mahasiswa_navigation.dart';
import 'detail_riwayat_screen.dart';

// ── WARNA ──
const _purple      = Color(0xFF6D5B8C);
const _purpleLight = Color(0xFFF0EDF6);
const _border      = Color(0xFFE4E7ED);
const _borderLight = Color(0xFFF0F2F5);
const _headerBg    = Color(0xFFFAFBFC);
const _textPrimary = Color(0xFF111827);
const _textSec     = Color(0xFF374151);
const _textMuted   = Color(0xFF9098A8);
const _bg          = Color(0xFFF5F6F8);

class RiwayatScreen extends StatefulWidget {
  final int userId;
  final String namaUser;
  final bool profileComplete;
  final VoidCallback? onLogout;

  const RiwayatScreen({
    super.key,
    required this.userId,
    required this.namaUser,
    this.profileComplete = true,
    this.onLogout,
  });

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  bool _loading = true;
  List<dynamic> _riwayats = [];

  static const int _perPage = 10;
  int _currentPage = 1;

  List<dynamic> get _paged {
    final start = (_currentPage - 1) * _perPage;
    final end   = (start + _perPage).clamp(0, _riwayats.length);
    return _riwayats.sublist(start, end);
  }

  int get _totalPages =>
      (_riwayats.length / _perPage).ceil().clamp(1, 9999);

  @override
  void initState() {
    super.initState();
    _loadRiwayat();
  }

  Future<void> _loadRiwayat() async {
    final res = await ApiService.getRiwayat(widget.userId);
    if (!mounted) return;
    setState(() {
      if (res['success'] == true) _riwayats = res['riwayats'] ?? [];
      _loading = false;
    });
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

  String _formatTanggal(String raw) {
    try {
      final dt = DateTime.parse(raw);
      const b = ['','Jan','Feb','Mar','Apr','Mei','Jun',
                  'Jul','Agu','Sep','Okt','Nov','Des'];
      return '${dt.day.toString().padLeft(2,'0')} ${b[dt.month]} ${dt.year}';
    } catch (_) { return raw; }
  }

  String _initials(String nama) {
    final p = nama.trim().split(' ').where((e) => e.isNotEmpty).toList();
    if (p.length >= 2) return '${p[0][0]}${p[1][0]}'.toUpperCase();
    return nama.isNotEmpty ? nama[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: _bg,
        body: Center(child: CircularProgressIndicator(color: _purple)),
      );
    }

    return MahasiswaLayout(
      title      : 'Riwayat Konseling',
      namaUser   : widget.namaUser,
      activeRoute: MahasiswaRoute.riwayat,
      onLogout   : widget.onLogout,
      onNavigate : _handleNavigate,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PAGE HEADER
            const Text(
              'Riwayat Konseling',
              style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w700,
                color: _textPrimary, letterSpacing: -0.1,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Daftar sesi konseling yang telah selesai',
              style: TextStyle(fontSize: 12, color: _textMuted),
            ),
            const SizedBox(height: 16),

            // MAIN CARD
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: _border, width: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  // TABLE HEADER
                  _buildTableHeader(),

                  // ROWS
                  if (_riwayats.isEmpty)
                    _buildEmptyRow()
                  else
                    ..._paged.asMap().entries.map((e) {
                      final no   = (_currentPage - 1) * _perPage + e.key + 1;
                      final item = e.value;
                      final isLast = e.key == _paged.length - 1;
                      final pengajuan    = item['pengajuan'] ?? {};
                      final konselor     = pengajuan['konselor'] ?? {};
                      final namaKonselor = konselor['nama']?.toString() ?? '-';
                      final tanggal      = _formatTanggal(
                          item['tanggal']?.toString() ?? '');

                      return _buildRow(
                        no           : no,
                        item         : item,
                        isLast       : isLast,
                        namaKonselor : namaKonselor,
                        initials     : _initials(namaKonselor),
                        tanggal      : tanggal,
                      );
                    }),

                  // FOOTER
                  _buildFooter(),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ── TABLE HEADER ──
  // Kolom: No | Konselor | Tanggal | Status | Aksi
  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: const BoxDecoration(
        color: _headerBg,
        border: Border(bottom: BorderSide(color: _border, width: 0.5)),
      ),
      child: Row(
        children: const [
          SizedBox(width: 28, child: _TH('NO', center: true)),
          SizedBox(width: 10),
          Expanded(flex: 4, child: _TH('KONSELOR')),
          Expanded(flex: 3, child: _TH('TANGGAL')),
          SizedBox(width: 64, child: _TH('STATUS', center: true)),
          SizedBox(width: 58, child: _TH('AKSI', center: true)),
        ],
      ),
    );
  }

  // ── TABLE ROW ──
  Widget _buildRow({
    required int no,
    required dynamic item,
    required bool isLast,
    required String namaKonselor,
    required String initials,
    required String tanggal,
  }) {
    return InkWell(
      onTap: () => _goDetail(item),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: _borderLight, width: 0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // NO
            SizedBox(
              width: 28,
              child: Text('$no',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: _textSec)),
            ),
            const SizedBox(width: 10),

            // KONSELOR
            Expanded(
              flex: 4,
              child: Row(
                children: [
                  Container(
                    width: 26, height: 26,
                    decoration: const BoxDecoration(
                        color: _purple, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontSize: 9, fontWeight: FontWeight.w700,
                        color: Colors.white, letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      namaKonselor,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5, fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // TANGGAL
            Expanded(
              flex: 3,
              child: Text(
                tanggal,
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w500,
                    color: _textSec),
              ),
            ),

            // STATUS
            SizedBox(
              width: 64,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: _purpleLight,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Selesai',
                    style: TextStyle(
                      color: Color(0xFF5a4a75), fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),

            // AKSI
            SizedBox(
              width: 58,
              child: Center(
                child: GestureDetector(
                  onTap: () => _goDetail(item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: _border, width: 0.5),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.remove_red_eye_outlined,
                            size: 10, color: _textSec),
                        SizedBox(width: 3),
                        Text('Detail',
                            style: TextStyle(
                              fontSize: 10, fontWeight: FontWeight.w600,
                              color: _textSec,
                            )),
                      ],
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

  // ── EMPTY ──
  Widget _buildEmptyRow() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: const Column(
        children: [
          Icon(Icons.description_outlined,
              size: 32, color: Color(0xFFC2CEDF)),
          SizedBox(height: 10),
          Text('Belum ada riwayat konseling.',
              style: TextStyle(fontSize: 12.5, color: _textMuted)),
        ],
      ),
    );
  }

  // ── FOOTER ──
  Widget _buildFooter() {
    final total   = _riwayats.length;
    final start   = (_currentPage - 1) * _perPage + 1;
    final end     = (_currentPage * _perPage).clamp(0, total);
    final showing = total == 0 ? 0 : end - start + 1;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _borderLight, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 11, color: _textMuted),
                children: [
                  const TextSpan(text: 'Menampilkan '),
                  TextSpan(
                    text: '$showing',
                    style: const TextStyle(
                        color: _textSec, fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: ' dari '),
                  TextSpan(
                    text: '$total',
                    style: const TextStyle(
                        color: _textSec, fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: ' riwayat'),
                ],
              ),
            ),
          ),
          if (_totalPages > 1)
            _PaginationBar(
              current: _currentPage,
              total  : _totalPages,
              onPage : (p) => setState(() => _currentPage = p),
            ),
        ],
      ),
    );
  }

  void _goDetail(dynamic item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailRiwayatScreen(
          item           : item,
          onLogout       : widget.onLogout,
          namaUser       : widget.namaUser,
          mahasiswaId    : widget.userId,
          profileComplete: widget.profileComplete,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════
// TH helper
// ══════════════════════════════════════════════
class _TH extends StatelessWidget {
  final String text;
  final bool center;
  const _TH(this.text, {this.center = false});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: center ? TextAlign.center : TextAlign.left,
      style: const TextStyle(
        fontSize: 9.5, fontWeight: FontWeight.w700,
        letterSpacing: 0.8, color: _textMuted,
      ),
    );
  }
}

// ══════════════════════════════════════════════
// PAGINATION
// ══════════════════════════════════════════════
class _PaginationBar extends StatelessWidget {
  final int current, total;
  final void Function(int) onPage;
  const _PaginationBar({
    required this.current,
    required this.total,
    required this.onPage,
  });

  List<dynamic> _pageRange() {
    if (total <= 7) return List.generate(total, (i) => i + 1);
    final pages = <dynamic>[];
    if (current <= 4) {
      for (var i = 1; i <= 5; i++) pages.add(i);
      pages.addAll(['...', total]);
    } else if (current >= total - 3) {
      pages.add(1); pages.add('...');
      for (var i = total - 4; i <= total; i++) pages.add(i);
    } else {
      pages.add(1); pages.add('...');
      for (var i = current - 1; i <= current + 1; i++) pages.add(i);
      pages.add('...'); pages.add(total);
    }
    return pages;
  }

  Widget _btn({required Widget child, VoidCallback? onTap, bool active = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 26),
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        margin: const EdgeInsets.only(left: 3),
        decoration: BoxDecoration(
          color: active ? _purple : Colors.white,
          border: Border.all(
              color: active ? _purple : _border, width: 0.5),
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.center,
        child: DefaultTextStyle(
          style: TextStyle(
            fontSize: 10.5, fontWeight: FontWeight.w600,
            color: active ? Colors.white
                : (onTap == null ? _textMuted : _textSec),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _btn(
          child: const Icon(Icons.keyboard_double_arrow_left,
              size: 10, color: _textSec),
          onTap: current == 1 ? null : () => onPage(1),
        ),
        _btn(
          child: const Icon(Icons.chevron_left, size: 12, color: _textSec),
          onTap: current == 1 ? null : () => onPage(current - 1),
        ),
        ..._pageRange().map((p) {
          if (p == '...') return _btn(child: const Text('…'), onTap: null);
          final pg = p as int;
          return _btn(
            child: Text('$pg'),
            onTap: pg == current ? null : () => onPage(pg),
            active: pg == current,
          );
        }),
        _btn(
          child: const Icon(Icons.chevron_right, size: 12, color: _textSec),
          onTap: current == total ? null : () => onPage(current + 1),
        ),
        _btn(
          child: const Icon(Icons.keyboard_double_arrow_right,
              size: 10, color: _textSec),
          onTap: current == total ? null : () => onPage(total),
        ),
      ],
    );
  }
}