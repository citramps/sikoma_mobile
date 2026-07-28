import 'package:flutter/material.dart';
import '../../widgets/mahasiswa_layout.dart';
import '../../widgets/mahasiswa_navigation.dart';

// ── WARNA (sama dengan web) ──
const _purple      = Color(0xFF6D5B8C);
const _border      = Color(0xFFE4E7ED);
const _borderLight = Color(0xFFF0F2F5);
const _headerBg    = Color(0xFFFAFBFC);
const _textPrimary = Color(0xFF111827);
const _textSec     = Color(0xFF374151);
const _textMuted   = Color(0xFF9098A8);
const _emptyText   = Color(0xFFC2CEDF);
const _mutedText   = Color(0xFF6B7585);

// badge colors (sama dengan .badge-online / .badge-offline)
const _badgeOnlineBg   = Color(0xFFDBEAFE);
const _badgeOnlineFg   = Color(0xFF1E40AF);
const _badgeOfflineBg  = Color(0xFFD1FAE5);
const _badgeOfflineFg  = Color(0xFF065F46);

// badge kesimpulan tingkat (.badge-rendah / -sedang / -tinggi)
const _badgeRendahBg = Color(0xFFF0FAF4);
const _badgeRendahFg = Color(0xFF1A5C38);
const _badgeRendahDot = Color(0xFF2ECC71);
const _badgeSedangBg = Color(0xFFFFF8E6);
const _badgeSedangFg = Color(0xFF92650A);
const _badgeSedangDot = Color(0xFFF0A500);
const _badgeTinggiBg = Color(0xFFFFF0F0);
const _badgeTinggiFg = Color(0xFF7A1A1A);
const _badgeTinggiDot = Color(0xFFE74C3C);

const _kesimpulanBoxBg = Color(0xFFFAFBFC);

class DetailRiwayatScreen extends StatelessWidget {
  final dynamic item; // satu item riwayat dari API (CatatanKonseling + pengajuan)
  final String namaUser;
  final int mahasiswaId;
  final bool profileComplete;
  final VoidCallback? onLogout;
  final VoidCallback? onCetakPdf; // opsional: hubungkan ke fitur export/print PDF nanti

  const DetailRiwayatScreen({
    super.key,
    required this.item,
    required this.namaUser,
    required this.mahasiswaId,
    this.profileComplete = true,
    this.onLogout,
    this.onCetakPdf,
  });

  // ── helpers ──
  static const _bulanPanjang = ['', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
  static const _bulanPendek = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

  String _formatTanggalPanjang(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return '${dt.day.toString().padLeft(2, '0')} ${_bulanPanjang[dt.month]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  String _formatTanggalPendek(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return '${dt.day.toString().padLeft(2, '0')} ${_bulanPendek[dt.month]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  String _formatJam(String jam) => jam.length >= 5 ? jam.substring(0, 5) : jam;

  String _initials(String nama) {
    final parts = nama.trim().split(RegExp(r'\s+'));
    final letters = parts.take(2).map((w) => w.isNotEmpty ? w[0].toUpperCase() : '');
    return letters.join();
  }

  // ── Navigasi sidebar terpusat ──
  void _handleNavigate(BuildContext context, MahasiswaRoute route) {
    MahasiswaNav.go(
      context,
      route,
      namaUser: namaUser,
      userId: mahasiswaId,
      profileComplete: profileComplete,
      onLogout: onLogout,
    );
  }

  dynamic get pengajuan => item['pengajuan'] ?? {};
  dynamic get konselor => pengajuan['konselor'] ?? {};

  @override
  Widget build(BuildContext context) {
    final namaKonselor = konselor['nama']?.toString() ?? '-';
    final initials = _initials(namaKonselor);

    // ── tanggal & waktu sesi (dari catatan konseling, r->tanggal / jam_mulai / jam_selesai) ──
    final tanggalRaw = item['tanggal']?.toString() ?? '';
    final tanggalCatatan = _formatTanggalPanjang(tanggalRaw);
    final jamMulaiCatatan = _formatJam(item['jam_mulai']?.toString() ?? '');
    final jamSelesaiCatatan = _formatJam(item['jam_selesai']?.toString() ?? '');

    // ── data dari pengajuan ──
    final jenisKonseling = pengajuan['jenis_konseling']?.toString() ?? '-';
    final metode = pengajuan['metode_konseling']?.toString();
    final deskripsiMasalah = pengajuan['deskripsi_masalah']?.toString() ?? '-';
    final penangananAwalRaw = pengajuan['penanganan_awal']?.toString();
    final penangananAwal = (penangananAwalRaw == null || penangananAwalRaw.isEmpty)
        ? '-'
        : penangananAwalRaw;

    // ── kesimpulan analisis gejala ──
    final kesimpulanTingkat = pengajuan['kesimpulan_tingkat']?.toString();
    final kesimpulanRingkasan = pengajuan['kesimpulan_ringkasan']?.toString();
    final kesimpulanGejalaDominan = pengajuan['kesimpulan_gejala_dominan']?.toString();

    // ── kondisi emosi ──
    final emosiMap = <String, dynamic>{
      'Takut': pengajuan['takut'],
      'Khawatir': pengajuan['khawatir'],
      'Panik': pengajuan['panik'],
      'Bingung': pengajuan['bingung'],
      'Gelisah': pengajuan['gelisah'],
      'Tertekan': pengajuan['tertekan'],
      'Bahagia': pengajuan['bahagia'],
      'Kecewa': pengajuan['kecewa'],
      'Kuat': pengajuan['kuat'],
      'Bersalah': pengajuan['merasa_bersalah'],
      'Semangat': pengajuan['semangat'],
      'Bangga': pengajuan['bangga'],
    };

    // ── catatan konseling (berita acara) ──
    final hasil = item['hasil_konseling']?.toString();
    final tindak = item['tindak_lanjut']?.toString();
    final catatanTambahan = item['catatan_tambahan']?.toString();

    // ── footer ──
    final riwayatId = item['id']?.toString() ?? '-';
    final dicatatRaw = (item['created_at'] ?? tanggalRaw)?.toString() ?? '';
    final dicatat = _formatTanggalPendek(dicatatRaw);

    return MahasiswaLayout(
      title: 'Detail Riwayat',
      namaUser: namaUser,
      activeRoute: MahasiswaRoute.riwayat,
      onLogout: onLogout,
      onNavigate: (r) => _handleNavigate(context, r),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── PAGE HEADER ──
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Detail Riwayat Konseling',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                          letterSpacing: -0.1,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Berita acara dan hasil sesi konseling yang telah selesai',
                        style: TextStyle(fontSize: 12, color: _textMuted),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 8),
                _HeaderButton(
                  icon: Icons.picture_as_pdf_outlined,
                  label: 'Cetak PDF',
                  dark: true,
                  onTap: onCetakPdf ??
                      () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Fitur cetak/unduh PDF belum tersedia di mobile.'),
                          ),
                        );
                      },
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ── MAIN CARD ──
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: _border, width: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── CARD TOPBAR ──
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: const BoxDecoration(
                      color: _headerBg,
                      border: Border(bottom: BorderSide(color: _borderLight, width: 0.5)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _purple,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.description_outlined, size: 15, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Catatan Sesi Konseling',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _textPrimary),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                '$tanggalCatatan · $jamMulaiCatatan – $jamSelesaiCatatan',
                                style: const TextStyle(fontSize: 10.5, color: _textMuted),
                              ),
                            ],
                          ),
                        ),
                        if (metode != null) ...[
                          const SizedBox(width: 8),
                          _MetodeBadge(metode: metode),
                        ],
                      ],
                    ),
                  ),

                  // ── KONSELOR ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(color: _purple, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                namaKonselor,
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: _textPrimary),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Konselor · $jenisKonseling',
                                style: const TextStyle(fontSize: 10.5, color: _textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(height: 0.5, color: _borderLight),

                  // ── DETAIL SESI ──
                  const _SectionLabel(text: 'Detail Sesi'),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: _InfoGrid(cells: [
                      _InfoCell(label: 'Tanggal Konseling', value: tanggalCatatan),
                      _InfoCell(label: 'Waktu', value: '$jamMulaiCatatan – $jamSelesaiCatatan'),
                      _InfoCell(label: 'Jenis Konseling', value: jenisKonseling),
                      _InfoCell(label: 'Metode', value: metode ?? '—'),
                    ]),
                  ),

                  // ── KONDISI EMOSI ──
                  const _SectionLabel(text: 'Kondisi Emosi yang Dilaporkan'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    child: _EmosiGrid(emosi: emosiMap),
                  ),
                  Container(height: 0.5, color: _borderLight),

                  // ── KESIMPULAN ANALISIS GEJALA (kondisional) ──
                  if (kesimpulanTingkat != null && kesimpulanTingkat.isNotEmpty) ...[
                    const _SectionLabel(text: 'Kesimpulan Analisis Gejala'),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _TingkatBadge(tingkat: kesimpulanTingkat),
                          if (kesimpulanRingkasan != null && kesimpulanRingkasan.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              kesimpulanRingkasan,
                              style: const TextStyle(fontSize: 12.5, color: _textSec, height: 1.6),
                            ),
                          ],
                          if (kesimpulanGejalaDominan != null && kesimpulanGejalaDominan.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: _kesimpulanBoxBg,
                                border: Border.all(color: _borderLight),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const _MutedLabel(text: 'Gejala Paling Menonjol'),
                                  const SizedBox(height: 4),
                                  Text(
                                    kesimpulanGejalaDominan,
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _textPrimary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Container(height: 0.5, color: _borderLight),
                  ],

                  // ── DESKRIPSI & PENANGANAN AWAL ──
                  const _SectionLabel(text: 'Deskripsi & Penanganan Awal'),
                  Column(
                    children: [
                      _CatatanRowPlain(label: 'Deskripsi Masalah', value: deskripsiMasalah),
                      _CatatanRowPlain(label: 'Penanganan Awal', value: penangananAwal, isLast: true),
                    ],
                  ),

                  // ── CATATAN KONSELING (BERITA ACARA) ──
                  const _SectionLabel(text: 'Catatan Konseling'),
                  Column(
                    children: [
                      _CatatanRowPlain(label: 'Hasil Konseling', value: hasil),
                      _CatatanRowPlain(label: 'Tindak Lanjut', value: tindak),
                      _CatatanRowPlain(label: 'Catatan Tambahan', value: catatanTambahan, isLast: true),
                    ],
                  ),

                  // ── CARD FOOTER ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: const BoxDecoration(
                      color: _headerBg,
                      border: Border(top: BorderSide(color: _borderLight, width: 0.5)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 11, color: _textMuted),
                            children: [
                              const TextSpan(text: 'ID Riwayat: '),
                              TextSpan(
                                text: '#$riwayatId',
                                style: const TextStyle(color: _textSec, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 11, color: _textMuted),
                            children: [
                              const TextSpan(text: 'Dicatat: '),
                              TextSpan(
                                text: dicatat,
                                style: const TextStyle(color: _textSec, fontWeight: FontWeight.w600),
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

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════
// HEADER BUTTON (.btn / .btn-ghost / .btn-dark)
// ══════════════════════════════════════════════
class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool dark;
  final VoidCallback onTap;
  const _HeaderButton({required this.icon, required this.label, required this.dark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: dark ? _purple : Colors.white,
          border: Border.all(color: dark ? _purple : _border, width: 0.5),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: dark ? Colors.white : _textSec),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: dark ? Colors.white : _textSec,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════
// METODE BADGE (.badge-online / .badge-offline)
// ══════════════════════════════════════════════
class _MetodeBadge extends StatelessWidget {
  final String metode;
  const _MetodeBadge({required this.metode});

  @override
  Widget build(BuildContext context) {
    final isOnline = metode == 'Online';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: isOnline ? _badgeOnlineBg : _badgeOfflineBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        metode,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          color: isOnline ? _badgeOnlineFg : _badgeOfflineFg,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════
// TINGKAT BADGE (.badge-rendah / -sedang / -tinggi)
// ══════════════════════════════════════════════
class _TingkatBadge extends StatelessWidget {
  final String tingkat;
  const _TingkatBadge({required this.tingkat});

  @override
  Widget build(BuildContext context) {
    Color bg, fg, dot;
    switch (tingkat.toLowerCase()) {
      case 'sedang':
        bg = _badgeSedangBg;
        fg = _badgeSedangFg;
        dot = _badgeSedangDot;
        break;
      case 'tinggi':
        bg = _badgeTinggiBg;
        fg = _badgeTinggiFg;
        dot = _badgeTinggiDot;
        break;
      default:
        bg = _badgeRendahBg;
        fg = _badgeRendahFg;
        dot = _badgeRendahDot;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(
            'Tingkat Kecenderungan: $tingkat',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: fg),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════
// SECTION LABEL
// ══════════════════════════════════════════════
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: _textMuted),
      ),
    );
  }
}

class _MutedLabel extends StatelessWidget {
  final String text;
  const _MutedLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: 0.7, color: _textMuted),
    );
  }
}

// ══════════════════════════════════════════════
// INFO GRID (2 kolom, label + value) — .info-grid / .info-cell
// ══════════════════════════════════════════════
class _InfoGrid extends StatelessWidget {
  final List<_InfoCell> cells;
  const _InfoGrid({required this.cells});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 2) {
      final left = cells[i];
      final right = i + 1 < cells.length ? cells[i + 1] : null;
      final isLastRow = i + 2 >= cells.length;

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _InfoCellWidget(cell: left)),
              Container(width: 0.5, color: _borderLight),
              Expanded(child: right != null ? _InfoCellWidget(cell: right) : Container()),
            ],
          ),
        ),
      );
      if (!isLastRow) rows.add(Container(height: 0.5, color: _borderLight));
    }
    return Column(
      children: [
        Container(height: 0.5, color: _borderLight),
        ...rows,
        Container(height: 0.5, color: _borderLight),
      ],
    );
  }
}

class _InfoCell {
  final String label;
  final String value;
  const _InfoCell({required this.label, required this.value});
}

class _InfoCellWidget extends StatelessWidget {
  final _InfoCell cell;
  const _InfoCellWidget({required this.cell});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cell.label.toUpperCase(),
            style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: 0.7, color: _textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            cell.value,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _textPrimary),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════
// EMOSI GRID (4 kolom chip) — .emosi-grid / .emosi-chip
// ══════════════════════════════════════════════
class _EmosiGrid extends StatelessWidget {
  final Map<String, dynamic> emosi;
  const _EmosiGrid({required this.emosi});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 6,
      mainAxisSpacing: 6,
      childAspectRatio: 1.05,
      children: emosi.entries.map((e) {
        final value = e.value?.toString() ?? '-';
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F6F8),
            border: Border.all(color: _border, width: 0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                e.key.toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: _textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                value.isEmpty ? '-' : value,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _textPrimary),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ══════════════════════════════════════════════
// CATATAN ROW PLAIN — mirip .catatan-row / .catatan-text di web
// (dipakai untuk Deskripsi/Penanganan Awal dan Hasil/Tindak Lanjut/Catatan Tambahan)
// ══════════════════════════════════════════════
class _CatatanRowPlain extends StatelessWidget {
  final String label;
  final String? value;
  final bool isLast;
  const _CatatanRowPlain({required this.label, this.value, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    final isEmpty = value == null || value!.isEmpty;
    final displayValue = isEmpty ? 'Belum diisi.' : value!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: isLast ? BorderSide.none : const BorderSide(color: _borderLight, width: 0.5)),
      ),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MutedLabel(text: label),
          const SizedBox(height: 5),
          Text(
            displayValue,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.6,
              fontStyle: isEmpty ? FontStyle.italic : FontStyle.normal,
              color: isEmpty ? _emptyText : _mutedText,
            ),
          ),
        ],
      ),
    );
  }
}