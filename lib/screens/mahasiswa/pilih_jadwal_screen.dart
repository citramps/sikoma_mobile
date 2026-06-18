import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'form_konseling_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Warna & konstanta desain
// ─────────────────────────────────────────────────────────────────────────────
const _purple       = Color(0xFF6D5B8C);
const _purpleLight  = Color(0xFFF0EDF6);
const _purpleBorder = Color(0xFFD4C9E8);
const _border       = Color(0xFFE4E7ED);
const _bg           = Color(0xFFF5F6F8);
const _textPrimary  = Color(0xFF111827);
const _textMuted    = Color(0xFF9098A8);
const _headerBg     = Color(0xFFFAFBFC);
const _gridLine     = Color(0xFFF0F2F5);

const _availableBg     = Color(0xFFF0FDF4);
const _availableText   = Color(0xFF166534);
const _availableBorder = Color(0xFFBBF7D0);

const _bookedBg     = Color(0xFFFFF0F0);
const _bookedText   = Color(0xFF991B1B);
const _bookedBorder = Color(0xFFFCA5A5);
const _bookedItemBg = Color(0xFFFFF8F8);
const _bookedTime   = Color(0xFFC0392B);

const _toocloseBg     = Color(0xFFFFFBF0);
const _tooclose       = Color(0xFF92650A);
const _toocloseBorder = Color(0xFFFDE68A);

const _infoBarBg     = Color(0xFFF2F6FF);
const _infoBarBorder = Color(0xFF3A6FCF);
const _infoBarText   = Color(0xFF1A3A70);

// ─────────────────────────────────────────────────────────────────────────────

class PilihJadwalScreen extends StatefulWidget {
  final String namaUser;
  final int    mahasiswaId;   // ← ID integer mahasiswa
  final int    konselorId;
  final String namaKonselor;
  final String? fotoKonselor;

  const PilihJadwalScreen({
    super.key,
    required this.namaUser,
    required this.mahasiswaId,
    required this.konselorId,
    required this.namaKonselor,
    this.fotoKonselor,
  });

  @override
  State<PilihJadwalScreen> createState() => _PilihJadwalScreenState();
}

class _PilihJadwalScreenState extends State<PilihJadwalScreen> {
  bool isLoading = true;
  List<dynamic> jadwals = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final response =
        await ApiService.getJadwalKonselor(widget.konselorId);
    if (response['success'] == true) {
      setState(() {
        jadwals   = response['jadwals'] ?? [];
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  String _formatTanggal(String tanggalStr) {
    try {
      final dt = DateTime.parse(tanggalStr);
      const hariList  = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
      const bulanList = ['', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
          'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
      final hari  = hariList[dt.weekday - 1];
      final bulan = bulanList[dt.month];
      return '$hari, ${dt.day.toString().padLeft(2, '0')} $bulan ${dt.year}';
    } catch (_) {
      return tanggalStr;
    }
  }

  // ── Notice bar ─────────────────────────────────────────────────────────────
  Widget _buildNoticeBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _infoBarBg,
        borderRadius: BorderRadius.circular(4),
        border: const Border(
          left: BorderSide(color: _infoBarBorder, width: 3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.info_outline_rounded,
                size: 14, color: _infoBarText),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: const TextSpan(
                style: TextStyle(
                    fontSize: 12, color: _infoBarText, height: 1.45),
                children: [
                  TextSpan(text: 'Pengajuan konseling harus dilakukan '),
                  TextSpan(
                    text: 'minimal 2 hari sebelum',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text:
                        ' jadwal yang dipilih. Sesi yang terlalu dekat atau sudah dipesan tidak dapat dipilih.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Konselor card ───────────────────────────────────────────────────────────
  Widget _buildKonselorCard() {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border, width: 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: _bg,
              border: Border.all(color: _border, width: 0.5),
              borderRadius: BorderRadius.circular(9),
            ),
            clipBehavior: Clip.antiAlias,
            child: widget.fotoKonselor != null &&
                    widget.fotoKonselor!.isNotEmpty
                ? Image.network(
                    widget.fotoKonselor!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const _DefaultAvatar(),
                  )
                : const _DefaultAvatar(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.namaKonselor,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 2),
                const Text('Konselor Mahasiswa',
                    style:
                        TextStyle(fontSize: 11, color: _textMuted)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 4.5),
            decoration: BoxDecoration(
              color: _purpleLight,
              border:
                  Border.all(color: _purpleBorder, width: 0.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'KONSELOR',
              style: TextStyle(
                color: _purple,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Sesi item ───────────────────────────────────────────────────────────────
  Widget _buildSesiItem(dynamic sesi, dynamic jadwal) {
    final String status   = sesi['status'] ?? 'tersedia';
    final bool isBooked   = status == 'penuh';
    final bool isTooClose = status == 'terlalu_dekat';
    final bool isAvailable = !isBooked && !isTooClose;

    Color itemBg = Colors.white;
    if (isBooked)   itemBg = _bookedItemBg;
    if (isTooClose) itemBg = _toocloseBg;

    Color chipBg, chipText, chipBorder;
    String chipLabel;
    if (isBooked) {
      chipBg = _bookedBg; chipText = _bookedText;
      chipBorder = _bookedBorder; chipLabel = 'PENUH';
    } else if (isTooClose) {
      chipBg = _toocloseBg; chipText = _tooclose;
      chipBorder = _toocloseBorder; chipLabel = 'TERLALU DEKAT';
    } else {
      chipBg = _availableBg; chipText = _availableText;
      chipBorder = _availableBorder; chipLabel = 'TERSEDIA';
    }

    Color timeColor = _textPrimary;
    if (isBooked)   timeColor = _bookedTime;
    if (isTooClose) timeColor = _tooclose;

    return Container(
      color: itemBg,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'SESI KONSELING',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: _textMuted,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: chipBg,
                    border:
                        Border.all(color: chipBorder, width: 0.5),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    chipLabel,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: chipText,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.schedule_rounded,
                  size: 13, color: _textMuted),
              const SizedBox(width: 4),
              Text(
                '${sesi['jam_mulai']} – ${sesi['jam_selesai']}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: timeColor,
                ),
              ),
            ],
          ),
          if (isTooClose) ...[
            const SizedBox(height: 4),
            Text(
              'Pengajuan harus dilakukan minimal 2 hari sebelumnya',
              style: TextStyle(
                fontSize: 10,
                color: _tooclose.withValues(alpha: 0.85),
                height: 1.4,
              ),
            ),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: isAvailable
                ? _SesiButton(
                    label: 'Pilih Sesi Ini',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FormKonselingScreen(
                          namaUser    : widget.namaUser,
                          mahasiswaId : widget.mahasiswaId, // ← diteruskan
                          konselorId  : widget.konselorId,
                          jadwalId    : jadwal['id'],
                          tanggal     : jadwal['tanggal'],
                          jamMulai    : sesi['jam_mulai'],
                          jamSelesai  : sesi['jam_selesai'],
                          namaKonselor: widget.namaKonselor,
                        ),
                      ),
                    ),
                  )
                : _SesiButtonDisabled(
                    label: isBooked
                        ? 'Tidak Tersedia'
                        : 'Tidak Dapat Dipilih',
                    bg    : isBooked ? _bookedBg     : _toocloseBg,
                    text  : isBooked ? _bookedText   : _tooclose,
                    border: isBooked ? _bookedBorder : _toocloseBorder,
                  ),
          ),
        ],
      ),
    );
  }

  // ── Jadwal group ────────────────────────────────────────────────────────────
  Widget _buildJadwalGroup(dynamic jadwal) {
    final List<dynamic> sesiList =
        (jadwal['sesi'] as List<dynamic>?) ?? [];
    final bool anyTooClose = sesiList
        .any((s) => (s['status'] ?? '') == 'terlalu_dekat');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border, width: 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 13),
            color: _headerBg,
            child: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: _purple,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Icon(Icons.calendar_today_rounded,
                      color: Colors.white, size: 14),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatTanggal(jadwal['tanggal'] ?? ''),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 1),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                              fontSize: 10.5, color: _textMuted),
                          children: [
                            TextSpan(
                                text: '${sesiList.length} sesi'),
                            if (anyTooClose) ...[
                              const TextSpan(text: ' · '),
                              const TextSpan(
                                text:
                                    'Sudah melewati batas pengajuan',
                                style: TextStyle(
                                  color: _bookedTime,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(height: 0.5, color: _gridLine),
          _SesiGrid(
            sesiList : sesiList,
            jadwal   : jadwal,
            buildItem: _buildSesiItem,
          ),
        ],
      ),
    );
  }

  // ── Main build ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
            child: CircularProgressIndicator(color: _purple)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: _textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Pilih Jadwal',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: _border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Jadwal Konseling',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
                letterSpacing: -0.1,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Pilih sesi yang tersedia sesuai dengan waktu Anda',
              style: TextStyle(fontSize: 11.5, color: _textMuted),
            ),
            const SizedBox(height: 16),
            _buildNoticeBar(),
            const SizedBox(height: 16),
            _buildKonselorCard(),
            const SizedBox(height: 16),
            if (jadwals.isEmpty)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 48),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border:
                      Border.all(color: _border, width: 0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.calendar_month_outlined,
                        size: 32, color: _textMuted),
                    SizedBox(height: 8),
                    Text(
                      'Tidak ada jadwal tersedia saat ini.',
                      style: TextStyle(
                          fontSize: 12, color: _textMuted),
                    ),
                  ],
                ),
              )
            else
              ...jadwals.map((j) => _buildJadwalGroup(j)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers kecil
// ─────────────────────────────────────────────────────────────────────────────

class _DefaultAvatar extends StatelessWidget {
  const _DefaultAvatar();
  @override
  Widget build(BuildContext context) => const Center(
        child: Icon(Icons.person_outline_rounded,
            size: 20, color: _textMuted),
      );
}

class _SesiButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _SesiButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: _purple,
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

class _SesiButtonDisabled extends StatelessWidget {
  final String label;
  final Color bg, text, border;
  const _SesiButtonDisabled({
    required this.label,
    required this.bg,
    required this.text,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: text,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _SesiGrid extends StatelessWidget {
  final List<dynamic> sesiList;
  final dynamic jadwal;
  final Widget Function(dynamic sesi, dynamic jadwal) buildItem;

  const _SesiGrid({
    required this.sesiList,
    required this.jadwal,
    required this.buildItem,
  });

  @override
  Widget build(BuildContext context) {
    if (sesiList.isEmpty) return const SizedBox.shrink();

    final rows = <Widget>[];
    for (int i = 0; i < sesiList.length; i += 2) {
      final left  = sesiList[i];
      final right = i + 1 < sesiList.length ? sesiList[i + 1] : null;

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: buildItem(left, jadwal)),
              Container(width: 0.5, color: _gridLine),
              Expanded(
                child: right != null
                    ? buildItem(right, jadwal)
                    : Container(color: Colors.white),
              ),
            ],
          ),
        ),
      );

      if (i + 2 < sesiList.length) {
        rows.add(Container(height: 0.5, color: _gridLine));
      }
    }

    return Column(children: rows);
  }
}