import 'package:flutter/material.dart';
import '../../services/api_service.dart';

// ─────────────────────────────────────────────
// Warna & konstanta desain (sesuai web)
// ─────────────────────────────────────────────
const kPrimary     = Color(0xFF6D5B8C);
const kPrimaryDark = Color(0xFF5A4A75);
const kSuccess     = Color(0xFF166534);
const kSuccessDark = Color(0xFF0F4A26);
const kBorder      = Color(0xFFE4E7ED);
const kBorderLight = Color(0xFFF0F2F5);
const kBg          = Color(0xFFFAFBFC);
const kLabel       = Color(0xFF374151);
const kMuted       = Color(0xFF9098A8);
const kTitle       = Color(0xFF111827);
const kPlaceholder = Color(0xFFC2CEDF);

// ─────────────────────────────────────────────
// Data model gejala
// ─────────────────────────────────────────────
const List<String> kGejalas = [
  'takut', 'khawatir', 'panik', 'bingung',
  'gelisah', 'tertekan', 'bahagia', 'kecewa',
  'kuat', 'merasa_bersalah', 'semangat', 'bangga',
];

// ─────────────────────────────────────────────
// Screen utama
// ─────────────────────────────────────────────
class FormKonselingScreen extends StatefulWidget {
  final String namaUser;
  final int    mahasiswaId;   // ← ID integer mahasiswa (dari session/login)
  final int    konselorId;
  final int    jadwalId;
  final String tanggal;
  final String jamMulai;
  final String jamSelesai;
  final String namaKonselor;

  const FormKonselingScreen({
    super.key,
    required this.namaUser,
    required this.mahasiswaId,
    required this.konselorId,
    required this.jadwalId,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    required this.namaKonselor,
  });

  @override
  State<FormKonselingScreen> createState() => _FormKonselingScreenState();
}

class _FormKonselingScreenState extends State<FormKonselingScreen> {
  // ── State navigasi ──
  int _step = 1;

  // ── Loading state submit ──
  bool _isSubmitting = false;

  // ── Step 1 ──
  String _jenisKonseling  = 'Konseling Individu';
  final  _tujuanCtrl      = TextEditingController();
  final  _deskripsiCtrl   = TextEditingController();
  final  _penangananCtrl  = TextEditingController();
  String _pernahKonseling = 'Tidak';
  final  _lokasiCtrl      = TextEditingController();

  // ── Step 2 ──
  final Map<String, int?> _gejalaValues = {
    for (final g in kGejalas) g: null,
  };

  // ── Step 3 ──
  bool _komitmen = false;

  // ─────────────────────────────────────────
  // Validasi & navigasi step
  // ─────────────────────────────────────────
  void _validateStep1() {
    if (_tujuanCtrl.text.trim().isEmpty ||
        _deskripsiCtrl.text.trim().isEmpty ||
        _penangananCtrl.text.trim().isEmpty) {
      _showAlert('Semua data pada Tahap 1 wajib diisi');
      return;
    }
    if (_pernahKonseling == 'Ya' && _lokasiCtrl.text.trim().isEmpty) {
      _showAlert('Lokasi konseling wajib diisi');
      return;
    }
    setState(() => _step = 2);
    _scrollTop();
  }

  void _validateStep2() {
    final allFilled = kGejalas.every((g) => _gejalaValues[g] != null);
    if (!allFilled) {
      _showAlert('Semua penilaian gejala wajib diisi');
      return;
    }
    setState(() => _step = 3);
    _scrollTop();
  }

  // ── Submit ke API ────────────────────────────────────────────────────────
  Future<void> _submitForm() async {
    if (!_komitmen) {
      _showAlert('Anda harus menyetujui ketentuan komitmen terlebih dahulu');
      return;
    }

    setState(() => _isSubmitting = true);

    final payload = <String, dynamic>{
      // Relasi – gunakan ID integer, bukan nama
      'mahasiswa_id'      : widget.mahasiswaId,
      'konselor_id'       : widget.konselorId,
      'jadwal_id'         : widget.jadwalId,

      // Detail booking
      'tanggal_konseling' : widget.tanggal,
      'jam_mulai'         : widget.jamMulai,
      'jam_selesai'       : widget.jamSelesai,

      // Form step 1
      'jenis_konseling'   : _jenisKonseling,
      'tujuan_konseling'  : _tujuanCtrl.text.trim(),
      'deskripsi_masalah' : _deskripsiCtrl.text.trim(),
      'penanganan_awal'   : _penangananCtrl.text.trim(),
      'pernah_konseling'  : _pernahKonseling,
      'lokasi_konseling'  : _pernahKonseling == 'Ya'
                                ? _lokasiCtrl.text.trim()
                                : '',

      // Form step 2 – gejala
      for (final g in kGejalas) g: _gejalaValues[g],

      // Form step 3
      'komitmen'          : true,
    };

    final result = await ApiService.submitKonseling(payload);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result['success'] == true) {
      // Kembali ke halaman pertama (dashboard), sama seperti
      // web redirect('/mahasiswa/dashboard')
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengajuan konseling berhasil dikirim'),
          backgroundColor: kSuccess,
          duration: Duration(seconds: 3),
        ),
      );
    } else {
      _showAlert(
        result['message'] ?? 'Gagal mengirim pengajuan. Coba lagi.',
      );
    }
  }

  void _showAlert(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red.shade700,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  final _scrollCtrl = ScrollController();
  void _scrollTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    _tujuanCtrl.dispose();
    _deskripsiCtrl.dispose();
    _penangananCtrl.dispose();
    _lokasiCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: kTitle),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Pengajuan Konseling',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: kTitle,
            letterSpacing: -0.2,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: kBorder),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollCtrl,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pengajuan Konseling',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: kTitle,
                letterSpacing: -0.15,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Lengkapi form berikut untuk mengajukan sesi konseling',
              style: TextStyle(fontSize: 12, color: kMuted),
            ),
            const SizedBox(height: 18),
            _buildStepper(),
            const SizedBox(height: 16),
            if (_step == 1) _buildStep1(),
            if (_step == 2) _buildStep2(),
            if (_step == 3) _buildStep3(),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // STEPPER
  // ─────────────────────────────────────────
  Widget _buildStepper() {
    return Row(
      children: [
        _stepCircle(1, 'Detail Konseling'),
        _stepLine(1),
        _stepCircle(2, 'Penilaian Gejala'),
        _stepLine(2),
        _stepCircle(3, 'Komitmen'),
      ],
    );
  }

  Widget _stepCircle(int n, String label) {
    final isDone   = _step > n;
    final isActive = _step == n;
    Color bgColor     = Colors.white;
    Color borderColor = kBorder;
    Color labelColor  = kMuted;

    if (isDone) {
      bgColor = borderColor = kSuccess;
      labelColor = kSuccess;
    } else if (isActive) {
      bgColor = borderColor = kPrimary;
      labelColor = kPrimary;
    }

    return Column(
      children: [
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bgColor,
            border: Border.all(color: borderColor, width: 1.5),
          ),
          alignment: Alignment.center,
          child: isDone
              ? const Icon(Icons.check, color: Colors.white, size: 14)
              : Text(
                  '$n',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isActive ? Colors.white : kMuted,
                  ),
                ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: labelColor,
          ),
        ),
      ],
    );
  }

  Widget _stepLine(int afterStep) {
    final isDone = _step > afterStep;
    return Expanded(
      child: Container(
        height: 0.5,
        margin: const EdgeInsets.only(bottom: 14),
        color: isDone ? kSuccess : kBorder,
      ),
    );
  }

  // ─────────────────────────────────────────
  // KARTU pembungkus
  // ─────────────────────────────────────────
  Widget _card({
    required String title,
    required String subtitle,
    required Widget body,
    required Widget footer,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kBorder, width: 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: kBg,
              border: Border(
                  bottom: BorderSide(color: kBorderLight, width: 0.5)),
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(4)),
            ),
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: kTitle)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style:
                        const TextStyle(fontSize: 11, color: kMuted)),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(16), child: body),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: kBg,
              border: Border(
                  top: BorderSide(color: kBorderLight, width: 0.5)),
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(4)),
            ),
            child: footer,
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // STEP 1 — Detail Konseling
  // ─────────────────────────────────────────
  Widget _buildStep1() {
    return _card(
      title: 'Detail Konseling',
      subtitle:
          'Isi informasi dasar mengenai sesi konseling yang diajukan',
      body: Column(
        children: [
          _fieldDropdown<String>(
            label: 'JENIS KONSELING',
            value: _jenisKonseling,
            items: const [
              'Konseling Individu',
              'Konseling Kelompok',
              'Atas Rujukan Dosen',
            ],
            onChanged: (v) => setState(() => _jenisKonseling = v!),
          ),
          const SizedBox(height: 14),
          _fieldTextArea(
            label: 'TUJUAN KONSELING',
            controller: _tujuanCtrl,
            placeholder:
                'Tuliskan tujuan Anda mengikuti konseling...',
            minLines: 3,
          ),
          const SizedBox(height: 14),
          _fieldTextArea(
            label: 'DESKRIPSI PERMASALAHAN',
            controller: _deskripsiCtrl,
            placeholder:
                'Jelaskan permasalahan yang ingin dibahas...',
            minLines: 4,
          ),
          const SizedBox(height: 14),
          _fieldTextArea(
            label: 'PENANGANAN AWAL',
            controller: _penangananCtrl,
            placeholder: 'Apa yang sudah Anda lakukan sejauh ini?',
            minLines: 3,
          ),
          const SizedBox(height: 14),
          _fieldDropdown<String>(
            label: 'PERNAH MENGIKUTI KONSELING SEBELUMNYA?',
            value: _pernahKonseling,
            items: const ['Tidak', 'Ya'],
            onChanged: (v) => setState(() {
              _pernahKonseling = v!;
              if (v == 'Tidak') _lokasiCtrl.clear();
            }),
          ),
          const SizedBox(height: 14),
          _fieldText(
            label: 'JIKA PERNAH, DI MANA?',
            controller: _lokasiCtrl,
            placeholder: 'Contoh: Puskesmas, Klinik Psikologi...',
            enabled: _pernahKonseling == 'Ya',
          ),
        ],
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _btnPrimary(
            label: 'Berikutnya',
            icon: Icons.chevron_right,
            onTap: _validateStep1,
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // STEP 2 — Penilaian Gejala
  // ─────────────────────────────────────────
  Widget _buildStep2() {
    return _card(
      title: 'Penilaian Gejala',
      subtitle:
          'Berikan penilaian 1 (tidak pernah) hingga 5 (selalu) sesuai kondisi yang dirasakan',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                const Expanded(
                  flex: 5,
                  child: Text('GEJALA',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: kMuted,
                          letterSpacing: 0.8)),
                ),
                for (int i = 1; i <= 5; i++)
                  Expanded(
                    child: Center(
                      child: Text('$i',
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: kMuted,
                              letterSpacing: 0.8)),
                    ),
                  ),
              ],
            ),
          ),
          Container(height: 0.5, color: kBorder),
          ...kGejalas.asMap().entries.map((e) {
            final idx    = e.key;
            final key    = e.value;
            final name   = key.replaceAll('_', ' ');
            final cap    = name[0].toUpperCase() + name.substring(1);
            final isLast = idx == kGejalas.length - 1;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Text(cap,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: kLabel,
                              fontWeight: FontWeight.w500,
                            )),
                      ),
                      for (int i = 1; i <= 5; i++)
                        Expanded(
                          child: Center(
                            child: GestureDetector(
                              onTap: () => setState(
                                  () => _gejalaValues[key] = i),
                              child: Container(
                                width: 17,
                                height: 17,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _gejalaValues[key] == i
                                      ? kPrimary
                                      : Colors.white,
                                  border: Border.all(
                                    color: _gejalaValues[key] == i
                                        ? kPrimary
                                        : const Color(0xFFD1D5DB),
                                    width: 1.5,
                                  ),
                                ),
                                child: _gejalaValues[key] == i
                                    ? const Center(
                                        child: CircleAvatar(
                                          radius: 3,
                                          backgroundColor: Colors.white,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (!isLast)
                  Container(height: 0.5, color: kBorderLight),
              ],
            );
          }),
        ],
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _btnGhost(
            label: 'Kembali',
            icon: Icons.chevron_left,
            iconLeft: true,
            onTap: () {
              setState(() => _step = 1);
              _scrollTop();
            },
          ),
          _btnPrimary(
            label: 'Berikutnya',
            icon: Icons.chevron_right,
            onTap: _validateStep2,
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // STEP 3 — Komitmen
  // ─────────────────────────────────────────
  Widget _buildStep3() {
    const komitmens = [
      'Mahasiswa wajib hadir sesuai jadwal yang telah ditentukan.',
      'Mahasiswa wajib hadir 20 menit sebelum sesi konseling dimulai.',
      'Jika berhalangan hadir, mahasiswa wajib melakukan konfirmasi terlebih dahulu.',
      'Mahasiswa wajib mengikuti seluruh proses konseling dengan sungguh-sungguh.',
    ];

    return _card(
      title: 'Komitmen Konseling',
      subtitle:
          'Baca dan setujui ketentuan berikut sebelum mengirim pengajuan',
      body: Column(
        children: [
          ...komitmens.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: kBg,
                    border:
                        Border.all(color: kBorderLight, width: 0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: kPrimary,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${e.key + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          e.value,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: kLabel,
                            height: 1.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () =>
                setState(() => _komitmen = !_komitmen),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _komitmen ? kPrimary : kBorder,
                  width: 0.5,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 17,
                    height: 17,
                    decoration: BoxDecoration(
                      color: _komitmen ? kPrimary : Colors.white,
                      border: Border.all(
                        color: _komitmen
                            ? kPrimary
                            : const Color(0xFFD1D5DB),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: _komitmen
                        ? const Icon(Icons.check,
                            color: Colors.white, size: 12)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Saya telah membaca dan menyetujui seluruh ketentuan di atas',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: kLabel,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _btnGhost(
            label: 'Kembali',
            icon: Icons.chevron_left,
            iconLeft: true,
            onTap: () {
              setState(() => _step = 2);
              _scrollTop();
            },
          ),
          _isSubmitting
              ? const SizedBox(
                  width: 100,
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: kSuccess,
                      ),
                    ),
                  ),
                )
              : _btnSuccess(
                  label: 'Kirim Pengajuan',
                  onTap: _submitForm,
                ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // Widget komponen kecil
  // ─────────────────────────────────────────

  Widget _fieldLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: kLabel,
            letterSpacing: 0.55,
          ),
        ),
      );

  Widget _fieldDropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        DropdownButtonFormField<T>(
          value: value,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide:
                  const BorderSide(color: kBorder, width: 0.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide:
                  const BorderSide(color: kBorder, width: 0.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide:
                  const BorderSide(color: kPrimary, width: 1),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          style: const TextStyle(
              fontSize: 12.5,
              color: kTitle,
              fontWeight: FontWeight.w400),
          icon: const Icon(Icons.keyboard_arrow_down,
              color: kMuted, size: 18),
          items: items
              .map((item) => DropdownMenuItem<T>(
                    value: item,
                    child: Text(item.toString()),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _fieldText({
    required String label,
    required TextEditingController controller,
    String placeholder = '',
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        TextFormField(
          controller: controller,
          enabled: enabled,
          style: const TextStyle(fontSize: 12.5, color: kTitle),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: const TextStyle(
                color: kPlaceholder, fontSize: 12.5),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 10),
            filled: true,
            fillColor: enabled ? Colors.white : kBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide:
                  const BorderSide(color: kBorder, width: 0.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide:
                  const BorderSide(color: kBorder, width: 0.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide:
                  const BorderSide(color: kPrimary, width: 1),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide:
                  const BorderSide(color: kBorder, width: 0.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _fieldTextArea({
    required String label,
    required TextEditingController controller,
    String placeholder = '',
    int minLines = 3,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        TextFormField(
          controller: controller,
          minLines: minLines,
          maxLines: null,
          style: const TextStyle(fontSize: 12.5, color: kTitle),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: const TextStyle(
                color: kPlaceholder, fontSize: 12.5),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 10),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide:
                  const BorderSide(color: kBorder, width: 0.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide:
                  const BorderSide(color: kBorder, width: 0.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide:
                  const BorderSide(color: kPrimary, width: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _btnPrimary({
    required String label,
    required VoidCallback onTap,
    IconData icon = Icons.chevron_right,
  }) {
    return _buildBtn(
      label: label,
      onTap: onTap,
      bgColor: kPrimary,
      textColor: Colors.white,
      icon: icon,
      iconLeft: false,
    );
  }

  Widget _btnGhost({
    required String label,
    required VoidCallback onTap,
    IconData icon = Icons.chevron_left,
    bool iconLeft = false,
  }) {
    return _buildBtn(
      label: label,
      onTap: onTap,
      bgColor: Colors.transparent,
      textColor: const Color(0xFF6B7585),
      icon: icon,
      iconLeft: iconLeft,
      hasBorder: true,
    );
  }

  Widget _btnSuccess({
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: kSuccess,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBtn({
    required String label,
    required VoidCallback onTap,
    required Color bgColor,
    required Color textColor,
    required IconData icon,
    bool iconLeft = false,
    bool hasBorder = false,
  }) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 8),
          decoration: hasBorder
              ? BoxDecoration(
                  border:
                      Border.all(color: kBorder, width: 0.5),
                  borderRadius: BorderRadius.circular(6),
                )
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (iconLeft) ...[
                Icon(icon, color: textColor, size: 14),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  letterSpacing: 0.2,
                ),
              ),
              if (!iconLeft) ...[
                const SizedBox(width: 4),
                Icon(icon, color: textColor, size: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }
}