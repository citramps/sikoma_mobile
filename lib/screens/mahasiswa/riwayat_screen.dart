import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/mahasiswa_layout.dart';
import '../../widgets/mahasiswa_navigation.dart';
import 'detail_riwayat_screen.dart';
import 'detail_pengajuan_screen.dart';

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
const _placeholder = Color(0xFFC2CEDF);

// ── warna badge status (sama dgn .badge-pending/-diterima/-ditolak/-selesai) ──
const _badgePendingBg  = Color(0xFFFEF9C3);
const _badgePendingFg  = Color(0xFF92600A);
const _badgeDiterimaBg = Color(0xFFD1FAE5);
const _badgeDiterimaFg = Color(0xFF065F46);
const _badgeDitolakBg  = Color(0xFFFEE2E2);
const _badgeDitolakFg  = Color(0xFF991B1B);
const _badgeSelesaiBg  = Color(0xFFEDE9F5);
const _badgeSelesaiFg  = Color(0xFF5A4A75);

const List<String> _jenisOptions = [
  'Konseling Individu',
  'Konseling Kelompok',
  'Atas Rujukan Dosen',
];

const List<Map<String, String>> _statusTabs = [
  {'value': '', 'label': 'Semua'},
  {'value': 'pending', 'label': 'Pending'},
  {'value': 'diterima', 'label': 'Diterima'},
  {'value': 'ditolak', 'label': 'Ditolak'},
  {'value': 'selesai', 'label': 'Selesai'},
];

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
  List<dynamic> _pengajuans = [];

  // ── filter state ──
  final _searchCtrl = TextEditingController();
  String _jenisFilter  = '';
  DateTime? _dateFilter;
  String _statusFilter = '';

  static const int _perPage = 10;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => setState(() => _currentPage = 1));
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final res = await ApiService.getPengajuanList(widget.userId);
    if (!mounted) return;
    setState(() {
      if (res['success'] == true) _pengajuans = res['pengajuans'] ?? [];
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

  // ── filtering (mirror dari applyFilter() di web) ──
  List<dynamic> get _filtered {
    final q = _searchCtrl.text.toLowerCase();
    return _pengajuans.where((p) {
      final nama = (p['konselor']?['nama'] ?? '').toString().toLowerCase();
      final status = (p['status'] ?? '').toString();
      final jenis  = (p['jenis_konseling'] ?? '').toString();
      final tglRaw = (p['tanggal_konseling'] ?? '').toString();

      final nameMatch   = nama.contains(q);
      final statusMatch = _statusFilter.isEmpty || status == _statusFilter;
      final jenisMatch  = _jenisFilter.isEmpty || jenis == _jenisFilter;

      bool dateMatch = true;
      if (_dateFilter != null) {
        try {
          final tgl = DateTime.parse(tglRaw);
          dateMatch = tgl.year == _dateFilter!.year &&
              tgl.month == _dateFilter!.month &&
              tgl.day == _dateFilter!.day;
        } catch (_) {
          dateMatch = false;
        }
      }
      return nameMatch && statusMatch && jenisMatch && dateMatch;
    }).toList();
  }

  List<dynamic> get _paged {
    final list = _filtered;
    final start = (_currentPage - 1) * _perPage;
    final end   = (start + _perPage).clamp(0, list.length);
    if (start >= list.length) return [];
    return list.sublist(start, end);
  }

  int get _totalPages {
    final total = _filtered.length;
    return (total / _perPage).ceil().clamp(1, 9999);
  }

  String _initials(String nama) {
    final p = nama.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (p.length >= 2) return '${p[0][0]}${p[1][0]}'.toUpperCase();
    return nama.isNotEmpty ? nama[0].toUpperCase() : '?';
  }

  String _formatTanggal(String raw) {
    try {
      final dt = DateTime.parse(raw);
      const b = ['','Jan','Feb','Mar','Apr','Mei','Jun',
                  'Jul','Agu','Sep','Okt','Nov','Des'];
      return '${dt.day.toString().padLeft(2,'0')} ${b[dt.month]} ${dt.year}';
    } catch (_) { return raw; }
  }

  String _formatJam(String jam) => jam.length >= 5 ? jam.substring(0, 5) : jam;

  Map<String, dynamic> _badgeStyle(String status) {
    switch (status) {
      case 'diterima':
        return {'bg': _badgeDiterimaBg, 'fg': _badgeDiterimaFg, 'label': 'Diterima'};
      case 'ditolak':
        return {'bg': _badgeDitolakBg, 'fg': _badgeDitolakFg, 'label': 'Ditolak'};
      case 'selesai':
        return {'bg': _badgeSelesaiBg, 'fg': _badgeSelesaiFg, 'label': 'Selesai'};
      default:
        return {'bg': _badgePendingBg, 'fg': _badgePendingFg, 'label': 'Pending'};
    }
  }

  void _resetFilter() {
    setState(() {
      _searchCtrl.clear();
      _jenisFilter  = '';
      _dateFilter   = null;
      _statusFilter = '';
      _currentPage  = 1;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateFilter ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: _purple),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _dateFilter  = picked;
        _currentPage = 1;
      });
    }
  }

  // ── routing detail sesuai status (mirror dari $detailUrl di web) ──
  void _goDetail(dynamic item) {
    final status = (item['status'] ?? 'pending').toString();

    if (status == 'selesai' && item['riwayat'] != null) {
      final riwayat = Map<String, dynamic>.from(item['riwayat']);
      riwayat['pengajuan'] = item; // supaya DetailRiwayatScreen bisa baca item['pengajuan'][...]
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailRiwayatScreen(
            item           : riwayat,
            namaUser       : widget.namaUser,
            mahasiswaId    : widget.userId,
            profileComplete: widget.profileComplete,
            onLogout       : widget.onLogout,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailPengajuanScreen(
            pengajuanId: item['id'],
            mahasiswaId: widget.userId,
            namaUser   : widget.namaUser,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: _bg,
        body: Center(child: CircularProgressIndicator(color: _purple)),
      );
    }

    final total   = _filtered.length;
    final paged   = _paged;
    final start   = total == 0 ? 0 : (_currentPage - 1) * _perPage + 1;
    final showing = paged.length;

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
              'Daftar seluruh pengajuan konseling Anda',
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
                  _buildFilterBar(),
                  _buildStatusTabs(),
                  _buildTableHeader(),

                  if (paged.isEmpty)
                    _buildEmptyRow()
                  else
                    ...paged.asMap().entries.map((e) {
                      final no   = start + e.key;
                      final item = e.value;
                      final isLast = e.key == paged.length - 1;
                      final konselor     = item['konselor'] ?? {};
                      final namaKonselor = konselor['nama']?.toString() ?? '-';
                      final tanggal      = _formatTanggal(
                          item['tanggal_konseling']?.toString() ?? '');
                      final waktu = '${_formatJam(item['jam_mulai']?.toString() ?? '')}'
                          ' – ${_formatJam(item['jam_selesai']?.toString() ?? '')}';
                      final jenis = item['jenis_konseling']?.toString() ?? '-';
                      final status = (item['status'] ?? 'pending').toString();

                      return _buildRow(
                        no          : no,
                        item        : item,
                        isLast      : isLast,
                        namaKonselor: namaKonselor,
                        initials    : _initials(namaKonselor),
                        tanggal     : tanggal,
                        waktu       : waktu,
                        jenis       : jenis,
                        status      : status,
                      );
                    }),

                  _buildFooter(showing, total),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ── FILTER BAR: search + jenis + tanggal + reset ──
  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _borderLight, width: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchCtrl,
            style: const TextStyle(fontSize: 12.5, color: _textPrimary),
            decoration: InputDecoration(
              hintText: 'Cari nama konselor...',
              hintStyle: const TextStyle(fontSize: 12.5, color: _placeholder),
              prefixIcon: const Icon(Icons.search, size: 16, color: _textMuted),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _border, width: 0.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _purple, width: 1),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _jenisFilter,
                  isExpanded: true,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: _border, width: 0.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: _purple, width: 1),
                    ),
                  ),
                  style: const TextStyle(fontSize: 11.5, color: _textSec),
                  icon: const Icon(Icons.keyboard_arrow_down, size: 16, color: _textMuted),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Semua Jenis')),
                    ..._jenisOptions.map(
                      (j) => DropdownMenuItem(value: j, child: Text(j, overflow: TextOverflow.ellipsis)),
                    ),
                  ],
                  onChanged: (v) => setState(() {
                    _jenisFilter = v ?? '';
                    _currentPage = 1;
                  }),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9.5),
                  decoration: BoxDecoration(
                    border: Border.all(color: _border, width: 0.5),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 13, color: _textMuted),
                      const SizedBox(width: 6),
                      Text(
                        _dateFilter == null
                            ? 'Tanggal'
                            : '${_dateFilter!.day.toString().padLeft(2,'0')}/'
                              '${_dateFilter!.month.toString().padLeft(2,'0')}/'
                              '${_dateFilter!.year}',
                        style: const TextStyle(fontSize: 11.5, color: _textSec),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: _resetFilter,
              child: const Text(
                'Reset Filter',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: _purple,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── STATUS TABS ──
  Widget _buildStatusTabs() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _borderLight, width: 0.5)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _statusTabs.map((tab) {
            final active = _statusFilter == tab['value'];
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () => setState(() {
                  _statusFilter = tab['value']!;
                  _currentPage  = 1;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: active ? _purple : Colors.white,
                    border: Border.all(color: active ? _purple : _border, width: 0.5),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tab['label']!,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : const Color(0xFF6B7585),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── TABLE HEADER ──
  // Kolom: No | Konselor (+ jenis & waktu di bawahnya) | Tanggal | Status | Aksi
  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: const BoxDecoration(
        color: _headerBg,
        border: Border(bottom: BorderSide(color: _border, width: 0.5)),
      ),
      child: Row(
        children: const [
          SizedBox(width: 22, child: _TH('NO', center: true)),
          SizedBox(width: 8),
          Expanded(child: _TH('KONSELOR')),
          SizedBox(width: 60, child: _TH('STATUS', center: true)),
          SizedBox(width: 8),
          SizedBox(width: 20),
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
    required String waktu,
    required String jenis,
    required String status,
  }) {
    final badge = _badgeStyle(status);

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // NO
            SizedBox(
              width: 22,
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('$no',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: _textSec)),
              ),
            ),
            const SizedBox(width: 8),

            // KONSELOR + JENIS + TANGGAL + WAKTU (digabung, biar nggak berebut lebar)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          namaKonselor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5, fontWeight: FontWeight.w600,
                            color: _textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          jenis,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10, color: _textMuted),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '$tanggal · $waktu WIB',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10, color: _textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 6),

            // STATUS
            SizedBox(
              width: 60,
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: badge['bg'],
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge['label'],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: badge['fg'], fontSize: 9,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 4),

            // AKSI — cukup ikon panah, karena seluruh baris sudah bisa di-tap
            SizedBox(
              width: 20,
              child: Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Icon(Icons.chevron_right_rounded,
                    size: 18, color: _textMuted),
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
          Text('Belum ada pengajuan konseling.',
              style: TextStyle(fontSize: 12.5, color: _textMuted)),
        ],
      ),
    );
  }

  // ── FOOTER ──
  Widget _buildFooter(int showing, int total) {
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
                  const TextSpan(text: ' pengajuan'),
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