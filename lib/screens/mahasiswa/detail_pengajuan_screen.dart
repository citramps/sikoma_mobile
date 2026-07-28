import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';
import 'ajukan_konseling_screen.dart';

// ── WARNA ──
const kPurple      = Color(0xFF6D5B8C);
const kPurpleLight = Color(0xFFF0ECF8);
const kBorder      = Color(0xFFE4E7ED);
const kGrayText    = Color(0xFF6B7585);
const kDarkText    = Color(0xFF111827);
const kMuted       = Color(0xFF9098A8);
const kBg          = Color(0xFFF5F6F8);

// ════════════════════════════════════════
// MODEL DETAIL PENGAJUAN
// ════════════════════════════════════════
class DetailPengajuan {
  final int id;
  final String status;
  final DateTime waktuPengajuan;
  final String namaKonselor;
  final String jenisKonseling;
  final DateTime tanggalKonseling;
  final String jamMulai;
  final String jamSelesai;
  final String tujuanKonseling;
  final String pernahKonseling;
  final String deskripsiMasalah;
  final String? penangananAwal;

  // pelaksanaan (diisi konselor saat menerima)
  final String? metodeKonseling;       // 'Online' / 'Offline'
  final String? lokasiKonselingFinal;  // khusus Offline
  final String? linkKonseling;         // khusus Online

  // penolakan
  final String? alasanPenolakan;

  // kesimpulan analisis gejala (rule-based AI)
  final String? kesimpulanTingkat;         // Rendah / Sedang / Tinggi
  final String? kesimpulanRingkasan;
  final String? kesimpulanGejalaDominan;

  // emosi
  final dynamic takut;
  final dynamic khawatir;
  final dynamic panik;
  final dynamic bingung;
  final dynamic gelisah;
  final dynamic tertekan;
  final dynamic bahagia;
  final dynamic kecewa;
  final dynamic kuat;
  final dynamic merasaBersalah;
  final dynamic semangat;
  final dynamic bangga;

  DetailPengajuan({
    required this.id,
    required this.status,
    required this.waktuPengajuan,
    required this.namaKonselor,
    required this.jenisKonseling,
    required this.tanggalKonseling,
    required this.jamMulai,
    required this.jamSelesai,
    required this.tujuanKonseling,
    required this.pernahKonseling,
    required this.deskripsiMasalah,
    this.penangananAwal,
    this.metodeKonseling,
    this.lokasiKonselingFinal,
    this.linkKonseling,
    this.alasanPenolakan,
    this.kesimpulanTingkat,
    this.kesimpulanRingkasan,
    this.kesimpulanGejalaDominan,
    this.takut,
    this.khawatir,
    this.panik,
    this.bingung,
    this.gelisah,
    this.tertekan,
    this.bahagia,
    this.kecewa,
    this.kuat,
    this.merasaBersalah,
    this.semangat,
    this.bangga,
  });

  factory DetailPengajuan.fromJson(Map<String, dynamic> json) {
    return DetailPengajuan(
      id: json['id'],
      status: json['status'] ?? 'pending',
      waktuPengajuan: DateTime.parse(json['waktu_pengajuan']),
      namaKonselor: json['konselor']?['nama'] ?? '-',
      jenisKonseling: json['jenis_konseling'] ?? '-',
      tanggalKonseling: DateTime.parse(json['tanggal_konseling']),
      jamMulai: json['jam_mulai'] ?? '',
      jamSelesai: json['jam_selesai'] ?? '',
      tujuanKonseling: json['tujuan_konseling'] ?? '-',
      pernahKonseling: json['pernah_konseling'] ?? '-',
      deskripsiMasalah: json['deskripsi_masalah'] ?? '-',
      penangananAwal: json['penanganan_awal'],
      metodeKonseling: json['metode_konseling'],
      lokasiKonselingFinal: json['lokasi_konseling_final'],
      linkKonseling: json['link_konseling'],
      alasanPenolakan: json['alasan_penolakan'],
      kesimpulanTingkat: json['kesimpulan_tingkat'],
      kesimpulanRingkasan: json['kesimpulan_ringkasan'],
      kesimpulanGejalaDominan: json['kesimpulan_gejala_dominan'],
      takut: json['takut'],
      khawatir: json['khawatir'],
      panik: json['panik'],
      bingung: json['bingung'],
      gelisah: json['gelisah'],
      tertekan: json['tertekan'],
      bahagia: json['bahagia'],
      kecewa: json['kecewa'],
      kuat: json['kuat'],
      merasaBersalah: json['merasa_bersalah'],
      semangat: json['semangat'],
      bangga: json['bangga'],
    );
  }
}

// ════════════════════════════════════════
// SCREEN
// ════════════════════════════════════════
class DetailPengajuanScreen extends StatefulWidget {
  final int pengajuanId;
  final int mahasiswaId;
  final String namaUser;

  const DetailPengajuanScreen({
    super.key,
    required this.pengajuanId,
    required this.mahasiswaId,
    required this.namaUser,
  });

  @override
  State<DetailPengajuanScreen> createState() =>
      _DetailPengajuanScreenState();
}

class _DetailPengajuanScreenState extends State<DetailPengajuanScreen> {
  bool _loading = true;
  bool _batalLoading = false;
  String? _error;
  DetailPengajuan? _data;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final res = await ApiService.getDetailPengajuan(widget.pengajuanId);

    if (res['success'] == true) {
      setState(() {
        _data = DetailPengajuan.fromJson(res['pengajuan']);
        _loading = false;
      });
    } else {
      setState(() {
        _error = res['message'] ?? 'Gagal memuat data';
        _loading = false;
      });
    }
  }

  // ── HELPERS ──
  String _formatJam(String jam) =>
      jam.length >= 5 ? jam.substring(0, 5) : jam;

  String _formatTanggalPanjang(DateTime d) {
    const hari = [
      'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
    ];
    const bulan = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${hari[d.weekday - 1]}, ${d.day} ${bulan[d.month]} ${d.year}';
  }

  String _formatTanggalPendek(DateTime d) {
    const bulan = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${d.day} ${bulan[d.month]} ${d.year}';
  }

  String _formatWaktuPengajuan(DateTime d) {
    final tgl = _formatTanggalPendek(d);
    final jam = '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
    return '$tgl, $jam';
  }

  // ── STATUS COLORS (badge status pengajuan) ──
  Color _badgeBg(String s) {
    switch (s) {
      case 'diterima': return const Color(0xFFF0FAF4);
      case 'ditolak':  return const Color(0xFFFFF0F0);
      case 'selesai':  return const Color(0xFFF2F6FF);
      default:         return const Color(0xFFFFF8E6);
    }
  }

  Color _badgeFg(String s) {
    switch (s) {
      case 'diterima': return const Color(0xFF1A5C38);
      case 'ditolak':  return const Color(0xFF7A1A1A);
      case 'selesai':  return const Color(0xFF1A3A70);
      default:         return const Color(0xFF92650A);
    }
  }

  Color _badgeDot(String s) {
    switch (s) {
      case 'diterima': return const Color(0xFF2ECC71);
      case 'ditolak':  return const Color(0xFFE74C3C);
      case 'selesai':  return const Color(0xFF3A6FCF);
      default:         return const Color(0xFFF0A500);
    }
  }

  String _badgeLabel(String s) {
    switch (s) {
      case 'pending':  return 'Menunggu Konfirmasi';
      case 'diterima': return 'Disetujui';
      case 'ditolak':  return 'Ditolak';
      case 'selesai':  return 'Selesai';
      default:         return s;
    }
  }

  // ── WARNA BADGE KESIMPULAN ANALISIS GEJALA (rendah/sedang/tinggi) ──
  Color _kesimpulanBg(String t) {
    switch (t.toLowerCase()) {
      case 'rendah': return const Color(0xFFF0FAF4);
      case 'sedang': return const Color(0xFFFFF8E6);
      case 'tinggi': return const Color(0xFFFFF0F0);
      default:       return const Color(0xFFF5F6F8);
    }
  }

  Color _kesimpulanFg(String t) {
    switch (t.toLowerCase()) {
      case 'rendah': return const Color(0xFF1A5C38);
      case 'sedang': return const Color(0xFF92650A);
      case 'tinggi': return const Color(0xFF7A1A1A);
      default:       return kGrayText;
    }
  }

  Color _kesimpulanDot(String t) {
    switch (t.toLowerCase()) {
      case 'rendah': return const Color(0xFF2ECC71);
      case 'sedang': return const Color(0xFFF0A500);
      case 'tinggi': return const Color(0xFFE74C3C);
      default:       return kMuted;
    }
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka link')),
        );
      }
    }
  }

  Future<void> _batalkanPengajuan() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Pengajuan'),
        content: const Text('Yakin ingin membatalkan pengajuan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFF7A1A1A)),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _batalLoading = true);

    final res = await ApiService.batalkanPengajuan(widget.pengajuanId);

    if (!mounted) return;
    setState(() => _batalLoading = false);

    if (res['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengajuan berhasil dibatalkan')),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? 'Gagal membatalkan pengajuan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: kDarkText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Pengajuan',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: kDarkText,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: kBorder),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kPurple))
          : _error != null
              ? _buildError()
              : _buildContent(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40, color: kMuted),
            const SizedBox(height: 12),
            Text(
              _error ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: kGrayText),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchData,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPurple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final d = _data!;
    final st = d.status;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detail Pengajuan Konseling',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: kDarkText,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Informasi lengkap pengajuan yang telah Anda kirimkan',
            style: TextStyle(fontSize: 11.5, color: kMuted),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: kBorder),
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _buildCardHeader(d, st),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatusNotice(d, st),
                      const SizedBox(height: 4),
                      _buildDetailKonseling(d),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFFF0F2F5)),
                      const SizedBox(height: 16),
                      _buildEmosi(d),
                      if (d.kesimpulanTingkat != null &&
                          d.kesimpulanTingkat!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        const Divider(height: 1, color: Color(0xFFF0F2F5)),
                        const SizedBox(height: 16),
                        _buildKesimpulan(d),
                      ],
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFFF0F2F5)),
                      const SizedBox(height: 16),
                      _buildDeskripsi(d),
                    ],
                  ),
                ),
                _buildCardFooter(d, st),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── CARD HEADER ──
  Widget _buildCardHeader(DetailPengajuan d, String st) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        color: Color(0xFFFAFBFC),
        border: Border(bottom: BorderSide(color: Color(0xFFF0F2F5))),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: kPurple,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.description_outlined,
                size: 16, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pengajuan Konseling',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kDarkText,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'Diajukan ${_formatWaktuPengajuan(d.waktuPengajuan)} WIB',
                  style: const TextStyle(fontSize: 10.5, color: kMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _badgeBg(st),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6, height: 6,
                  decoration: BoxDecoration(
                    color: _badgeDot(st),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  _badgeLabel(st),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: _badgeFg(st),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── STATUS NOTICE ──
  Widget _buildStatusNotice(DetailPengajuan d, String st) {
    if (st == 'diterima' || st == 'selesai') {
      final title = st == 'selesai'
          ? 'KONSELING SELESAI — DETAIL PELAKSANAAN'
          : 'PENGAJUAN DISETUJUI — DETAIL PELAKSANAAN';

      final rows = <Widget>[];

      if (d.metodeKonseling != null && d.metodeKonseling!.isNotEmpty) {
        rows.add(_infoBoxRow(
          Icons.check_circle_outline,
          'Metode: ${d.metodeKonseling}',
        ));
      }
      if (d.metodeKonseling == 'Offline' &&
          d.lokasiKonselingFinal != null &&
          d.lokasiKonselingFinal!.isNotEmpty) {
        rows.add(_infoBoxRow(
          Icons.location_on_outlined,
          d.lokasiKonselingFinal!,
        ));
      }
      if (d.metodeKonseling == 'Online' &&
          d.linkKonseling != null &&
          d.linkKonseling!.isNotEmpty) {
        rows.add(_infoBoxRow(
          Icons.link,
          d.linkKonseling!,
          isLink: true,
        ));
      }
      rows.add(_infoBoxRow(
        Icons.access_time_outlined,
        '${_formatJam(d.jamMulai)} – ${_formatJam(d.jamSelesai)} WIB, '
        '${_formatTanggalPanjang(d.tanggalKonseling)}',
      ));

      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FAF4),
          border: Border.all(color: const Color(0xFFBBF7D0)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A5C38),
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 8),
            ...rows,
          ],
        ),
      );
    } else if (st == 'ditolak') {
      final hasAlasan = d.alasanPenolakan != null && d.alasanPenolakan!.isNotEmpty;
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F0),
          border: Border.all(color: const Color(0xFFFECACA)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.cancel_outlined,
                size: 18, color: Color(0xFF991B1B)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pengajuan Ditolak',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7A1A1A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasAlasan
                        ? d.alasanPenolakan!
                        : 'Pengajuan konseling Anda tidak dapat dikonfirmasi. '
                          'Silakan ajukan kembali dengan jadwal yang berbeda atau '
                          'hubungi konselor secara langsung.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF7A1A1A),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (st == 'pending') {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF0),
          border: Border.all(color: const Color(0xFFFDE68A)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time_outlined,
                size: 16, color: Color(0xFF92650A)),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Pengajuan Anda sedang menunggu konfirmasi dari konselor. '
                'Anda akan mendapat notifikasi setelah ditinjau.',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF92650A),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _infoBoxRow(IconData icon, String text, {bool isLink = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF1A5C38)),
          const SizedBox(width: 8),
          Expanded(
            child: isLink
                ? GestureDetector(
                    onTap: () => _openLink(text),
                    child: Text(
                      text,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A5C38),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  )
                : Text(
                    text,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1A5C38),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ── DETAIL KONSELING ──
  Widget _buildDetailKonseling(DetailPengajuan d) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Detail Konseling'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _detailItem('Konselor', d.namaKonselor)),
            const SizedBox(width: 16),
            Expanded(child: _detailItem('Jenis Konseling', d.jenisKonseling)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _detailItem(
                'Tanggal',
                _formatTanggalPendek(d.tanggalKonseling),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _detailItem(
                'Waktu',
                '${_formatJam(d.jamMulai)} – ${_formatJam(d.jamSelesai)} WIB',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _detailItem('Tujuan Konseling', d.tujuanKonseling),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _detailItem('Pernah Konseling', d.pernahKonseling),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF374151),
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _detailItem(String label, String value, {bool muted = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: kMuted,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: muted ? FontWeight.w400 : FontWeight.w500,
            color: muted ? kGrayText : kDarkText,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ── EMOSI ──
  Widget _buildEmosi(DetailPengajuan d) {
    final emosiList = {
      'Takut': d.takut,
      'Khawatir': d.khawatir,
      'Panik': d.panik,
      'Bingung': d.bingung,
      'Gelisah': d.gelisah,
      'Tertekan': d.tertekan,
      'Bahagia': d.bahagia,
      'Kecewa': d.kecewa,
      'Kuat': d.kuat,
      'Bersalah': d.merasaBersalah,
      'Semangat': d.semangat,
      'Bangga': d.bangga,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Kondisi Emosi yang Dilaporkan'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: emosiList.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.1,
          ),
          itemBuilder: (context, index) {
            final label = emosiList.keys.elementAt(index);
            final value = emosiList.values.elementAt(index);
            return Container(
              decoration: BoxDecoration(
                color: kBg,
                border: Border.all(color: kBorder),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w600,
                      color: kMuted,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${value ?? '-'}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: kDarkText,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // ── KESIMPULAN ANALISIS GEJALA ──
  Widget _buildKesimpulan(DetailPengajuan d) {
    final tingkat = d.kesimpulanTingkat!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Kesimpulan Analisis Gejala'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: _kesimpulanBg(tingkat),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6, height: 6,
                decoration: BoxDecoration(
                  color: _kesimpulanDot(tingkat),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                'Tingkat Kecenderungan: $tingkat',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: _kesimpulanFg(tingkat),
                ),
              ),
            ],
          ),
        ),
        if (d.kesimpulanRingkasan != null && d.kesimpulanRingkasan!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            d.kesimpulanRingkasan!,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF374151),
              height: 1.6,
            ),
          ),
        ],
        if (d.kesimpulanGejalaDominan != null &&
            d.kesimpulanGejalaDominan!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFBFC),
              border: Border.all(color: const Color(0xFFF0F2F5)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _detailItem('Gejala Paling Menonjol', d.kesimpulanGejalaDominan!),
          ),
        ],
      ],
    );
  }

  // ── DESKRIPSI ──
  Widget _buildDeskripsi(DetailPengajuan d) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Deskripsi & Penanganan Awal'),
        _detailItem('Deskripsi Masalah', d.deskripsiMasalah, muted: true),
        const SizedBox(height: 12),
        _detailItem(
          'Penanganan Awal',
          (d.penangananAwal == null || d.penangananAwal!.isEmpty)
              ? '-'
              : d.penangananAwal!,
          muted: true,
        ),
      ],
    );
  }

  // ── FOOTER ──
  Widget _buildCardFooter(DetailPengajuan d, String st) {
    // Tombol kanan (kondisional sesuai status)
    Widget? rightButton;
    String? caption;
    Color captionColor = kMuted;

    if (st == 'pending') {
      rightButton = ElevatedButton.icon(
        onPressed: _batalLoading ? null : _batalkanPengajuan,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF7A1A1A),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: _batalLoading
            ? const SizedBox(
                width: 12, height: 12,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.cancel_outlined, size: 14),
        label: const Text(
          'Batalkan Pengajuan',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis,
        ),
      );
      caption = 'Bisa dibatalkan karena pengajuan masih menunggu konfirmasi konselor.';
      captionColor = const Color(0xFF92650A);
    } else if (st == 'diterima') {
      rightButton = ElevatedButton.icon(
        onPressed: null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE4E7ED),
          foregroundColor: const Color(0xFF9098A8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: const Icon(Icons.cancel_outlined, size: 14),
        label: const Text(
          'Batalkan Pengajuan',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis,
        ),
      );
      caption = 'Tidak bisa dibatalkan karena pengajuan sudah disetujui konselor.';
      captionColor = kMuted;
    } else if (st == 'ditolak') {
      rightButton = ElevatedButton.icon(
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AjukanKonselingScreen(
                namaUser: widget.namaUser,
                mahasiswaId: widget.mahasiswaId,
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: kPurple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: const Icon(Icons.add, size: 14),
        label: const Text(
          'Ajukan Ulang',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis,
        ),
      );
      caption = null;
    }

    final kembaliButton = OutlinedButton.icon(
      onPressed: () => Navigator.pop(context),
      style: OutlinedButton.styleFrom(
        foregroundColor: kGrayText,
        side: const BorderSide(color: kBorder),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      icon: const Icon(Icons.arrow_back, size: 14),
      label: const Text(
        'Kembali ke Dashboard',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        overflow: TextOverflow.ellipsis,
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFFAFBFC),
        border: Border(top: BorderSide(color: Color(0xFFF0F2F5))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Baris tombol: selalu sejajar berdampingan, otomatis menyesuaikan lebar
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: kembaliButton,
              ),
              if (rightButton != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: rightButton,
                ),
              ],
            ],
          ),
          // Caption (kalau ada) rata kanan, di bawah baris tombol
          if (caption != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                caption,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 10.5,
                  color: captionColor,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}