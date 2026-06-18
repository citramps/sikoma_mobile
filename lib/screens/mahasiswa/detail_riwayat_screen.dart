import 'package:flutter/material.dart';
import '../../widgets/mahasiswa_layout.dart';
import '../../widgets/mahasiswa_navigation.dart';

// ── WARNA (sama dengan web) ──
const _purple      = Color(0xFF6D5B8C);
const _purpleLight = Color(0xFFF0EDF6);
const _border      = Color(0xFFE4E7ED);
const _borderLight = Color(0xFFF0F2F5);
const _headerBg    = Color(0xFFFAFBFC);
const _textPrimary = Color(0xFF111827);
const _textSec     = Color(0xFF374151);
const _textMuted   = Color(0xFF9098A8);
const _acaraBg     = Color(0xFFF8F5FF);
const _acaraBorder = Color(0xFFDDD5F3);
const _acaraLabel  = Color(0xFF8B7AAA);
const _acaraTitle  = Color(0xFF5A4A75);

class DetailRiwayatScreen extends StatelessWidget {
  final dynamic item; // satu item riwayat dari API (CatatanKonseling + pengajuan)
  final String namaUser;
  final int mahasiswaId;
  final bool profileComplete;
  final VoidCallback? onLogout;

  const DetailRiwayatScreen({
    super.key,
    required this.item,
    required this.namaUser,
    required this.mahasiswaId,
    this.profileComplete = true,
    this.onLogout,
  });

  // ── helpers ──
  String _formatTanggalPanjang(String raw) {
    try {
      final dt = DateTime.parse(raw);
      const bulan = ['','Januari','Februari','Maret','April','Mei','Juni',
                     'Juli','Agustus','September','Oktober','November','Desember'];
      return '${dt.day.toString().padLeft(2,'0')} ${bulan[dt.month]} ${dt.year}';
    } catch (_) { return raw; }
  }

  String _formatJam(String jam) =>
      jam.length >= 5 ? jam.substring(0, 5) : jam;

  // ── Navigasi sidebar terpusat ──
  void _handleNavigate(BuildContext context, MahasiswaRoute route) {
    MahasiswaNav.go(
      context,
      route,
      namaUser       : namaUser,
      userId         : mahasiswaId,
      profileComplete: profileComplete,
      onLogout       : onLogout,
    );
  }

  dynamic get pengajuan => item['pengajuan'] ?? {};
  dynamic get konselor  => pengajuan['konselor'] ?? {};

  @override
  Widget build(BuildContext context) {
    final namaKonselor   = konselor['nama']?.toString() ?? '-';

    // ── tanggal & waktu sesi (dari catatan konseling) ──
    final tanggalCatatan = _formatTanggalPanjang(item['tanggal']?.toString() ?? '');
    final jamMulaiCatatan   = _formatJam(item['jam_mulai']?.toString() ?? '');
    final jamSelesaiCatatan = _formatJam(item['jam_selesai']?.toString() ?? '');

    // ── data dari pengajuan ──
    final jenisKonseling   = pengajuan['jenis_konseling']?.toString() ?? '-';
    final tujuanKonseling  = pengajuan['tujuan_konseling']?.toString() ?? '-';
    final pernahKonseling  = pengajuan['pernah_konseling']?.toString() ?? '-';
    final tanggalKonseling = _formatTanggalPanjang(
        pengajuan['tanggal_konseling']?.toString() ?? '');
    final jamMulaiPengajuan   = _formatJam(pengajuan['jam_mulai']?.toString() ?? '');
    final jamSelesaiPengajuan = _formatJam(pengajuan['jam_selesai']?.toString() ?? '');
    final deskripsiMasalah = pengajuan['deskripsi_masalah']?.toString() ?? '-';
    final penangananAwal   = pengajuan['penanganan_awal']?.toString();

    // ── kondisi emosi ──
    final emosiMap = <String, dynamic>{
      'Takut'    : pengajuan['takut'],
      'Khawatir' : pengajuan['khawatir'],
      'Panik'    : pengajuan['panik'],
      'Bingung'  : pengajuan['bingung'],
      'Gelisah'  : pengajuan['gelisah'],
      'Tertekan' : pengajuan['tertekan'],
      'Bahagia'  : pengajuan['bahagia'],
      'Kecewa'   : pengajuan['kecewa'],
      'Kuat'     : pengajuan['kuat'],
      'Bersalah' : pengajuan['merasa_bersalah'],
      'Semangat' : pengajuan['semangat'],
      'Bangga'   : pengajuan['bangga'],
    };

    // ── berita acara ──
    final hasil   = item['hasil_konseling']?.toString();
    final tindak  = item['tindak_lanjut']?.toString();
    final catatan = item['catatan_tambahan']?.toString();

    return MahasiswaLayout(
      title      : 'Detail Riwayat',
      namaUser   : namaUser,
      activeRoute: MahasiswaRoute.riwayat,
      onLogout   : onLogout,
      onNavigate : (r) => _handleNavigate(context, r),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── PAGE HEADER ──
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Detail Riwayat Konseling',
                        style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700,
                          color: _textPrimary, letterSpacing: -0.1,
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
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: _border, width: 0.5),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Icon(Icons.close,
                        size: 14, color: _textSec),
                  ),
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

                  // ── CARD HEADER ──
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: const BoxDecoration(
                      color: _headerBg,
                      border: Border(
                          bottom: BorderSide(color: _borderLight, width: 0.5)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: _purple,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.description_outlined,
                              size: 15, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Berita Acara Konseling',
                                style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700,
                                  color: _textPrimary,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                '$tanggalCatatan · $jamMulaiCatatan – $jamSelesaiCatatan WIB',
                                style: const TextStyle(
                                    fontSize: 10.5, color: _textMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _purpleLight,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              SizedBox(
                                width: 6, height: 6,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: _purple,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Selesai',
                                style: TextStyle(
                                  fontSize: 10.5, fontWeight: FontWeight.w700,
                                  color: _acaraTitle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── DETAIL KONSELING ──
                  const _SectionLabel(text: 'Detail Konseling'),
                  _InfoGrid(cells: [
                    _InfoCell(label: 'Konselor', value: namaKonselor),
                    _InfoCell(label: 'Jenis Konseling', value: jenisKonseling),
                    _InfoCell(label: 'Tanggal', value: tanggalKonseling),
                    _InfoCell(
                        label: 'Waktu',
                        value: '$jamMulaiPengajuan – $jamSelesaiPengajuan WIB'),
                    _InfoCell(label: 'Tujuan Konseling', value: tujuanKonseling),
                    _InfoCell(label: 'Pernah Konseling', value: pernahKonseling),
                  ]),

                  // ── KONDISI EMOSI ──
                  const _SectionLabel(text: 'Kondisi Emosi yang Dilaporkan'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    child: _EmosiGrid(emosi: emosiMap),
                  ),
                  Container(height: 0.5, color: _borderLight),

                  // ── DESKRIPSI & PENANGANAN AWAL ──
                  const _SectionLabel(text: 'Deskripsi & Penanganan Awal'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _MutedLabel(text: 'Deskripsi Masalah'),
                        const SizedBox(height: 4),
                        Text(
                          deskripsiMasalah,
                          style: const TextStyle(
                              fontSize: 12.5, color: _textSec, height: 1.6),
                        ),
                        const SizedBox(height: 14),
                        const _MutedLabel(text: 'Penanganan Awal'),
                        const SizedBox(height: 4),
                        Text(
                          (penangananAwal == null || penangananAwal.isEmpty)
                              ? '-'
                              : penangananAwal,
                          style: const TextStyle(
                              fontSize: 12.5, color: _textSec, height: 1.6),
                        ),
                      ],
                    ),
                  ),
                  Container(height: 0.5, color: _borderLight),

                  // ── BERITA ACARA (Hasil & Tindak Lanjut) ──
                  const _SectionLabel(text: 'Berita Acara Konseling'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    child: _AcaraBox(rows: [
                      _CatatanRow(label: 'Hasil Konseling', value: hasil),
                      _CatatanRow(label: 'Tindak Lanjut', value: tindak),
                      _CatatanRow(
                          label: 'Catatan Tambahan',
                          value: catatan,
                          isLast: true),
                    ]),
                  ),

                  // ── FOOTER ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: const BoxDecoration(
                      color: _headerBg,
                      border: Border(
                          top: BorderSide(color: _borderLight, width: 0.5)),
                    ),
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.chevron_left, size: 13, color: _textSec),
                          SizedBox(width: 4),
                          Text(
                            'Kembali ke Riwayat',
                            style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600,
                              color: _textSec,
                            ),
                          ),
                        ],
                      ),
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
        style: const TextStyle(
          fontSize: 9.5, fontWeight: FontWeight.w700,
          letterSpacing: 1.0, color: _textSec,
        ),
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
      style: const TextStyle(
        fontSize: 9.5, fontWeight: FontWeight.w700,
        letterSpacing: 0.7, color: _textMuted,
      ),
    );
  }
}

// ══════════════════════════════════════════════
// INFO GRID (2 kolom, label + value)
// ══════════════════════════════════════════════
class _InfoGrid extends StatelessWidget {
  final List<_InfoCell> cells;
  const _InfoGrid({required this.cells});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 2) {
      final left  = cells[i];
      final right = i + 1 < cells.length ? cells[i + 1] : null;
      final isLastRow = i + 2 >= cells.length;

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _InfoCellWidget(cell: left)),
              Container(width: 0.5, color: _borderLight),
              Expanded(
                child: right != null
                    ? _InfoCellWidget(cell: right)
                    : Container(),
              ),
            ],
          ),
        ),
      );
      if (!isLastRow) {
        rows.add(Container(height: 0.5, color: _borderLight));
      }
    }

    return Column(children: rows);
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
            style: const TextStyle(
              fontSize: 9.5, fontWeight: FontWeight.w700,
              letterSpacing: 0.7, color: _textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            cell.value,
            style: const TextStyle(
              fontSize: 12.5, fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════
// EMOSI GRID (4 kolom chip, sama seperti web)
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
                style: const TextStyle(
                  fontSize: 8, fontWeight: FontWeight.w700,
                  letterSpacing: 0.4, color: _textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value.isEmpty ? '-' : value,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700,
                  color: _textPrimary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ══════════════════════════════════════════════
// ACARA BOX (.acara-box di web — Hasil/Tindak/Catatan)
// ══════════════════════════════════════════════
class _AcaraBox extends StatelessWidget {
  final List<_CatatanRow> rows;
  const _AcaraBox({required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _acaraBg,
        border: Border.all(color: _acaraBorder, width: 1),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.fact_check_outlined, size: 14, color: _purple),
              SizedBox(width: 6),
              Text(
                'HASIL & TINDAK LANJUT',
                style: TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w700,
                  letterSpacing: 1.0, color: _acaraTitle,
                ),
              ),
            ],
          ),
          for (final r in rows) _AcaraRowWidget(row: r),
        ],
      ),
    );
  }
}

class _CatatanRow {
  final String label;
  final String? value;
  final bool isLast;
  const _CatatanRow({
    required this.label,
    this.value,
    this.isLast = false,
  });
}

class _AcaraRowWidget extends StatelessWidget {
  final _CatatanRow row;
  const _AcaraRowWidget({required this.row});

  @override
  Widget build(BuildContext context) {
    final isEmpty = row.value == null || row.value!.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Container(height: 1, color: _acaraBorder),
        const SizedBox(height: 12),
        Text(
          row.label.toUpperCase(),
          style: const TextStyle(
            fontSize: 9.5, fontWeight: FontWeight.w700,
            letterSpacing: 0.6, color: _acaraLabel,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          isEmpty ? '-' : row.value!,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: isEmpty ? const Color(0xFF6B7585) : _textSec,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}