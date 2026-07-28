import 'package:flutter/material.dart';
import 'dart:convert';

import '../../widgets/mahasiswa_layout.dart';
import '../../widgets/mahasiswa_navigation.dart';
import '../../services/api_service.dart';
import 'pilih_jadwal_screen.dart';

// ─────────────────────────── colour tokens ─────────────────────────────────
const _purple        = Color(0xFF6D5B8C);
const _border        = Color(0xFFE4E7ED);
const _borderLight   = Color(0xFFF0F2F5);
const _bgCard        = Color(0xFFFFFFFF);
const _bgPage        = Color(0xFFF5F6F8);
const _bgAction      = Color(0xFFFAFBFC);
const _textPrimary   = Color(0xFF111827);
const _textSec       = Color(0xFF374151);
const _textMuted     = Color(0xFF9098A8);
const _textDisabled  = Color(0xFFC2CEDF);

const _availBg       = Color(0xFFF0FDF4);
const _availText     = Color(0xFF166534);
const _availBorder   = Color(0xFFBBF7D0);
const _unavailBg     = Color(0xFFFDF2F2);
const _unavailText   = Color(0xFF9B2C2C);
const _unavailBorder = Color(0xFFFCA5A5);

const _chipBg        = Color(0xFFF5F6F8);

// ⬅️ BARU — warna banner peringatan (samakan dengan .limit-notice di blade)
const _noticeBg     = Color(0xFFFFFBF0);
const _noticeText   = Color(0xFF6B4C00);
const _noticeBorder = Color(0xFFF0A500);

const String _storageBaseUrl = 'http://10.0.2.2:8000/storage';

// ⬅️ BARU — helper format tanggal panjang berbahasa Indonesia,
// dipakai untuk pesan "boleh ajukan lagi mulai ..."
String formatTanggalPanjangId(DateTime d) {
  const hari = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];
  const bulan = [
    '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];
  return '${hari[d.weekday - 1]}, ${d.day.toString().padLeft(2, '0')} '
      '${bulan[d.month]} ${d.year}';
}

// ─────────────────────────── screen ────────────────────────────────────────
class AjukanKonselingScreen extends StatefulWidget {
  final String namaUser;
  final int    mahasiswaId;       // ← ID integer mahasiswa
  final bool   profileComplete;
  final VoidCallback? onLogout;

  const AjukanKonselingScreen({
    super.key,
    required this.namaUser,
    required this.mahasiswaId,
    this.profileComplete = true,
    this.onLogout,
  });

  @override
  State<AjukanKonselingScreen> createState() =>
      _AjukanKonselingScreenState();
}

class _AjukanKonselingScreenState
    extends State<AjukanKonselingScreen> {
  bool _loading = true;
  List<dynamic> _konselors = [];
  List<dynamic> _filtered  = [];
  final _search = TextEditingController();

  // ⬅️ BARU — status batas 1 pengajuan / minggu
  bool _bolehAjukan = true;
  DateTime? _bolehAjukanLagi;

  @override
  void initState() {
    super.initState();
    _load();
    _search.addListener(_filter);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    // ⬅️ BARU — kirim mahasiswaId supaya backend bisa hitung batas 1 minggu
    final res = await ApiService.getKonselor(
      mahasiswaId: widget.mahasiswaId,
    );

    setState(() {
      if (res['success'] == true) {
        _konselors = res['data'] ?? [];
        _filtered  = _konselors;

        // ⬅️ BARU — parse info boleh_ajukan dari response
        _bolehAjukan = res['boleh_ajukan'] ?? true;
        final rawTgl = res['boleh_ajukan_lagi'];
        _bolehAjukanLagi =
            (rawTgl != null && rawTgl.toString().isNotEmpty)
                ? DateTime.tryParse(rawTgl.toString())
                : null;
      }
      _loading = false;
    });
  }

  void _filter() {
    final q = _search.text.toLowerCase();
    setState(() {
      _filtered = _konselors
          .where((k) =>
              k['nama'].toString().toLowerCase().contains(q))
          .toList();
    });
  }

  // ── Navigasi sidebar ──
  void _handleNavigate(MahasiswaRoute route) {
    MahasiswaNav.go(
      context,
      route,
      namaUser       : widget.namaUser,
      userId         : widget.mahasiswaId,
      profileComplete: widget.profileComplete,
      onLogout       : widget.onLogout,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MahasiswaLayout(
      title     : 'Ajukan Konseling',
      namaUser  : widget.namaUser,
      activeRoute: MahasiswaRoute.pilihJadwal,
      onLogout  : widget.onLogout,
      onNavigate: _handleNavigate,
      child     : _body(),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: _purple));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PageHeader(),
              const SizedBox(height: 20),

              // ⬅️ BARU — banner peringatan kalau belum boleh mengajukan
              if (!_bolehAjukan && _bolehAjukanLagi != null) ...[
                _LimitNotice(bolehAjukanLagi: _bolehAjukanLagi!),
                const SizedBox(height: 20),
              ],

              _SearchBar(controller: _search),
              const SizedBox(height: 20),
              if (_filtered.isEmpty)
                _EmptyState()
              else
                _Grid(
                  konselors      : _filtered,
                  namaUser       : widget.namaUser,
                  mahasiswaId    : widget.mahasiswaId,
                  profileComplete: widget.profileComplete,
                  bolehAjukan    : _bolehAjukan,       // ⬅️ BARU
                  bolehAjukanLagi: _bolehAjukanLagi,   // ⬅️ BARU
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────── page header ───────────────────────────────────
class _PageHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ajukan Konseling',
          style: TextStyle(
            fontSize     : 16,
            fontWeight   : FontWeight.w700,
            color        : _textPrimary,
            letterSpacing: -0.2,
          ),
        ),
        SizedBox(height: 3),
        Text(
          'Pilih konselor dan jadwal yang tersedia untuk memulai sesi konseling',
          style: TextStyle(fontSize: 12, color: _textMuted),
        ),
      ],
    );
  }
}

// ⬅️ BARU — banner notice batas 1 minggu
class _LimitNotice extends StatelessWidget {
  final DateTime bolehAjukanLagi;
  const _LimitNotice({required this.bolehAjukanLagi});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _noticeBg,
        borderRadius: BorderRadius.circular(4),
        border: const Border(
          left: BorderSide(color: _noticeBorder, width: 3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.info_outline_rounded,
                size: 14, color: _noticeText),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                    fontSize: 12, color: _noticeText, height: 1.45),
                children: [
                  const TextSpan(
                      text: 'Anda hanya dapat mengajukan konseling '
                          'maksimal '),
                  const TextSpan(
                    text: '1 kali dalam 1 minggu',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(
                      text: '. Anda dapat mengajukan kembali mulai '),
                  TextSpan(
                    text: formatTanggalPanjangId(bolehAjukanLagi),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── search bar ────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: TextField(
        controller: controller,
        style: const TextStyle(
            fontSize: 12.5, color: _textPrimary),
        decoration: InputDecoration(
          hintText : 'Cari nama konselor...',
          hintStyle: const TextStyle(
              fontSize: 12.5, color: _textDisabled),
          prefixIcon: const Icon(Icons.search,
              size: 16, color: _textMuted),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 10),
          isDense  : true,
          filled   : true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: _border, width: 0.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: _purple, width: 1),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────── helpers ───────────────────────────────────────
List<dynamic> _aktifJadwals(dynamic konselor) {
  final raw = konselor['jadwals'];
  if (raw == null) return [];
  final now = DateTime.now();
  return (raw as List).where((j) {
    if (j['status'] != 'aktif') return false;
    final tgl = j['tanggal']?.toString();
    if (tgl == null || tgl.isEmpty) return false;
    try {
      final date   = DateTime.parse(tgl);
      final endOfDay =
          DateTime(date.year, date.month, date.day, 23, 59, 59);
      return endOfDay.isAfter(now);
    } catch (_) {
      return false;
    }
  }).toList();
}

bool _tersedia(dynamic konselor) {
  return konselor['status'] == 'aktif' &&
      _aktifJadwals(konselor).isNotEmpty;
}

// ─────────────────────────── responsive grid ───────────────────────────────
class _Grid extends StatelessWidget {
  final List<dynamic> konselors;
  final String namaUser;
  final int    mahasiswaId;
  final bool   profileComplete;
  final bool   bolehAjukan;              // ⬅️ BARU
  final DateTime? bolehAjukanLagi;       // ⬅️ BARU

  const _Grid({
    required this.konselors,
    required this.namaUser,
    required this.mahasiswaId,
    required this.profileComplete,
    required this.bolehAjukan,           // ⬅️ BARU
    required this.bolehAjukanLagi,       // ⬅️ BARU
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final cols  = width < 620 ? 1 : (width < 960 ? 2 : 3);

    final rows = <List<dynamic>>[];
    for (var i = 0; i < konselors.length; i += cols) {
      rows.add(konselors.sublist(
          i, (i + cols).clamp(0, konselors.length)));
    }

    return Column(
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(cols, (ci) {
              if (ci < row.length) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                        left: ci == 0 ? 0 : 13),
                    child: _KCard(
                      konselor       : row[ci],
                      namaUser       : namaUser,
                      mahasiswaId    : mahasiswaId,
                      profileComplete: profileComplete,
                      bolehAjukan    : bolehAjukan,        // ⬅️ BARU
                      bolehAjukanLagi: bolehAjukanLagi,    // ⬅️ BARU
                    ),
                  ),
                );
              }
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                      left: ci == 0 ? 0 : 13),
                  child: const SizedBox.shrink(),
                ),
              );
            }),
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────── konselor card ─────────────────────────────────
class _KCard extends StatelessWidget {
  final dynamic konselor;
  final String  namaUser;
  final int     mahasiswaId;
  final bool    profileComplete;
  final bool    bolehAjukan;             // ⬅️ BARU
  final DateTime? bolehAjukanLagi;       // ⬅️ BARU

  const _KCard({
    required this.konselor,
    required this.namaUser,
    required this.mahasiswaId,
    required this.profileComplete,
    required this.bolehAjukan,           // ⬅️ BARU
    required this.bolehAjukanLagi,       // ⬅️ BARU
  });

  @override
  Widget build(BuildContext context) {
    final aktifJadwals = _aktifJadwals(konselor);
    final tersedia     = _tersedia(konselor);

    return Container(
      decoration: BoxDecoration(
        color       : _bgCard,
        border      : Border.all(color: _border, width: 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _topSection(tersedia),
          _scheduleSection(aktifJadwals),
          _actionSection(context, aktifJadwals, tersedia),
        ],
      ),
    );
  }

  Widget _topSection(bool tersedia) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        border: Border(
            bottom: BorderSide(color: _borderLight, width: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _avatar(),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  konselor['nama'] ?? '',
                  maxLines : 1,
                  overflow : TextOverflow.ellipsis,
                  style    : const TextStyle(
                    fontSize  : 14,
                    fontWeight: FontWeight.w700,
                    color     : _textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                const Text('Konselor Mahasiswa',
                    style: TextStyle(
                        fontSize: 11, color: _textMuted)),
                const SizedBox(height: 8),
                _statusBadge(tersedia),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar() {
    final foto = konselor['foto_profil'];
    return Container(
      width: 44, height: 44,
      decoration: BoxDecoration(
        color       : _chipBg,
        border      : Border.all(color: _border, width: 0.5),
        borderRadius: BorderRadius.circular(9),
      ),
      clipBehavior: Clip.antiAlias,
      child: foto != null && foto.toString().isNotEmpty
          ? Image.network(
              '$_storageBaseUrl/$foto',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _avatarIcon(),
            )
          : _avatarIcon(),
    );
  }

  Widget _avatarIcon() =>
      const Icon(Icons.person_outline, size: 20, color: _textMuted);

  Widget _statusBadge(bool tersedia) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color : tersedia ? _availBg    : _unavailBg,
        border: Border.all(
          color: tersedia ? _availBorder : _unavailBorder,
          width: 0.5,
        ),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5, height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tersedia ? _availText : _unavailText,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            tersedia ? 'Tersedia' : 'Tidak Tersedia',
            style: TextStyle(
              fontSize    : 10,
              fontWeight  : FontWeight.w700,
              letterSpacing: 0.8,
              color       : tersedia ? _availText : _unavailText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _scheduleSection(List<dynamic> aktifJadwals) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: 20, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'JADWAL TERSEDIA',
            style: TextStyle(
              fontSize    : 10,
              fontWeight  : FontWeight.w700,
              letterSpacing: 1.2,
              color       : _textMuted,
            ),
          ),
          const SizedBox(height: 10),
          if (aktifJadwals.isEmpty)
            const Text(
              'Belum ada jadwal tersedia',
              style: TextStyle(
                fontSize : 11.5,
                fontStyle: FontStyle.italic,
                color    : _textDisabled,
              ),
            )
          else
            ...aktifJadwals.map((j) => _jadwalRow(j)),
        ],
      ),
    );
  }

  Widget _jadwalRow(dynamic j) {
    final tanggal = _formatTanggal(j['tanggal']?.toString() ?? '');
    List<dynamic> sesiList = [];
    try {
      final raw = j['sesi'];
      sesiList =
          raw is String ? jsonDecode(raw) : (raw ?? []);
    } catch (_) {}

    return Container(
      margin : const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.only(bottom: 8),
      decoration: const BoxDecoration(
        border: Border(
            bottom: BorderSide(color: _borderLight, width: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 11, color: _textMuted),
              const SizedBox(width: 5),
              Text(
                tanggal,
                style: const TextStyle(
                  fontSize  : 11.5,
                  fontWeight: FontWeight.w600,
                  color     : _textSec,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing   : 4,
            runSpacing: 4,
            children  : sesiList.map<Widget>((s) {
              final start = s['start'] ?? '';
              final end   = s['end']   ?? '';
              return _SesiChip(label: '$start–$end');
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _formatTanggal(String raw) {
    if (raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw);
      const bulan = [
        '', 'Januari', 'Februari', 'Maret', 'April', 'Mei',
        'Juni', 'Juli', 'Agustus', 'September', 'Oktober',
        'November', 'Desember',
      ];
      return '${dt.day.toString().padLeft(2, '0')} '
          '${bulan[dt.month]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  Widget _actionSection(
    BuildContext context,
    List<dynamic> aktifJadwals,
    bool tersedia,
  ) {
    Widget child;

    if (!profileComplete) {
      child = SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                content: const Text(
                    'Lengkapi profil terlebih dahulu'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: _chipBg,
            foregroundColor: _textDisabled,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: _border, width: 0.5),
            ),
          ),
          child: const Text(
            'Lengkapi Profil Dulu',
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      );
    } else if (!bolehAjukan) {
      // ⬅️ BARU — belum boleh mengajukan (masih dalam masa tunggu 1 minggu)
      child = SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            final pesan = bolehAjukanLagi != null
                ? 'Anda hanya dapat mengajukan konseling maksimal 1 kali '
                    'dalam 1 minggu. Anda dapat mengajukan kembali mulai '
                    '${formatTanggalPanjangId(bolehAjukanLagi!)}.'
                : 'Anda hanya dapat mengajukan konseling maksimal 1 kali '
                    'dalam 1 minggu.';

            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                content: Text(pesan),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: _chipBg,
            foregroundColor: _textDisabled,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: _border, width: 0.5),
            ),
          ),
          child: const Text(
            'Sudah Mengajukan Minggu Ini',
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      );
    } else if (aktifJadwals.isNotEmpty) {
      child = SizedBox(
        width: double.infinity,
        child: TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PilihJadwalScreen(
                  namaUser    : namaUser,
                  mahasiswaId : mahasiswaId, // ← diteruskan
                  konselorId  : konselor['id'],
                  namaKonselor: konselor['nama'],
                ),
              ),
            );
          },
          style: TextButton.styleFrom(
            backgroundColor: _purple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text(
            'Ajukan Konseling',
            style: TextStyle(
              fontSize    : 12,
              fontWeight  : FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
      );
    } else {
      child = SizedBox(
        width: double.infinity,
        child: Container(
          alignment: Alignment.center,
          padding:
              const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color : _chipBg,
            border: Border.all(color: _border, width: 0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'Tidak Ada Jadwal Tersedia',
            style: TextStyle(
              fontSize  : 12,
              fontWeight: FontWeight.w600,
              color     : _textDisabled,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color : _bgAction,
        border: Border(
            top: BorderSide(color: _borderLight, width: 0.5)),
      ),
      child: child,
    );
  }
}

// ─────────────────────────── sesi chip ─────────────────────────────────────
class _SesiChip extends StatelessWidget {
  final String label;
  const _SesiChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color       : _chipBg,
        border      : Border.all(color: _border, width: 0.5),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.access_time_outlined,
              size: 9, color: _textMuted),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize  : 10.5,
              fontWeight: FontWeight.w600,
              color     : _textSec,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── empty state ───────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width  : double.infinity,
      padding: const EdgeInsets.symmetric(
          vertical: 64, horizontal: 32),
      decoration: BoxDecoration(
        color       : Colors.white,
        border      : Border.all(color: _border, width: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        children: [
          Icon(Icons.people_outline, size: 44, color: _textDisabled),
          SizedBox(height: 16),
          Text(
            'Belum Ada Konselor',
            style: TextStyle(
              fontSize  : 14,
              fontWeight: FontWeight.w700,
              color     : _textSec,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Saat ini belum ada konselor yang tersedia',
            style: TextStyle(fontSize: 12, color: _textMuted),
          ),
        ],
      ),
    );
  }
}