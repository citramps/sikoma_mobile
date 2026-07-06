import 'package:flutter/material.dart';
import '../../widgets/mahasiswa_layout.dart';

// ── CONSTANTS ──
const _kPurple      = Color(0xFF6D5B8C);
const _kPurpleLight = Color(0xFFF0ECF8);
const _kBorder      = Color(0xFFE4E7ED);
const _kBg          = Color(0xFFF5F6F8);
const _kGrayText    = Color(0xFF9098A8);
const _kDarkText    = Color(0xFF111827);
const _kBodyText    = Color(0xFF374151);
const _kCardBg      = Color(0xFFFAFBFC);
const _kDivider     = Color(0xFFF0F2F5);
const _kRed         = Color(0xFFE53E3E);

// ── MODEL ──
class ProfilMahasiswaData {
  final String? namaLengkap;
  final String? nim;
  final String? programStudi;
  final String? angkatan;
  final String? jenisKelamin;
  final int?    umur;
  final String? tempatLahir;
  final String? tanggalLahir; // format: yyyy-MM-dd
  final int?    anakKe;
  final int?    jumlahSaudara;
  final String? email;
  final String? noHp;
  final String? alamat;

  const ProfilMahasiswaData({
    this.namaLengkap,
    this.nim,
    this.programStudi,
    this.angkatan,
    this.jenisKelamin,
    this.umur,
    this.tempatLahir,
    this.tanggalLahir,
    this.anakKe,
    this.jumlahSaudara,
    this.email,
    this.noHp,
    this.alamat,
  });

  bool get isComplete =>
      namaLengkap != null && namaLengkap!.isNotEmpty &&
      nim         != null && nim!.isNotEmpty &&
      programStudi!= null && programStudi!.isNotEmpty &&
      angkatan    != null && angkatan!.isNotEmpty &&
      jenisKelamin!= null && jenisKelamin!.isNotEmpty &&
      umur        != null &&
      tempatLahir != null && tempatLahir!.isNotEmpty &&
      tanggalLahir!= null && tanggalLahir!.isNotEmpty &&
      anakKe      != null &&
      jumlahSaudara != null &&
      email       != null && email!.isNotEmpty &&
      noHp        != null && noHp!.isNotEmpty &&
      alamat      != null && alamat!.isNotEmpty;

  ProfilMahasiswaData copyWith({
    String? namaLengkap, String? nim, String? programStudi, String? angkatan,
    String? jenisKelamin, int? umur, String? tempatLahir, String? tanggalLahir,
    int? anakKe, int? jumlahSaudara, String? email, String? noHp, String? alamat,
  }) => ProfilMahasiswaData(
    namaLengkap:   namaLengkap   ?? this.namaLengkap,
    nim:           nim           ?? this.nim,
    programStudi:  programStudi  ?? this.programStudi,
    angkatan:      angkatan      ?? this.angkatan,
    jenisKelamin:  jenisKelamin  ?? this.jenisKelamin,
    umur:          umur          ?? this.umur,
    tempatLahir:   tempatLahir   ?? this.tempatLahir,
    tanggalLahir:  tanggalLahir  ?? this.tanggalLahir,
    anakKe:        anakKe        ?? this.anakKe,
    jumlahSaudara: jumlahSaudara ?? this.jumlahSaudara,
    email:         email         ?? this.email,
    noHp:          noHp          ?? this.noHp,
    alamat:        alamat        ?? this.alamat,
  );
}

const _prodiList = [
  'Akuntansi', 'Administrasi Bisnis Terapan', 'Akuntansi Manajerial',
  'Teknik Geomatika', 'TRK Perkapalan', 'Teknik Elektronika Manufaktur',
  'Teknik Instrumentasi', 'TPPU', 'Teknik Informatika', 'Teknik Mesin',
  'Teknologi Rekayasa Elektronika', 'TMJ', 'Animasi', 'TRPE',
  'Teknik Mekatronika', 'Teknik Robotika', 'LPI',
  'Rekayasa Keamanan Siber', 'TRPF', 'TRPL',
];

// ════════════════════════════════════════
// SCREEN
// ════════════════════════════════════════
class ProfilMahasiswaScreen extends StatefulWidget {
  final ProfilMahasiswaData initialData;
  final void Function(MahasiswaRoute)? onNavigate;
  final VoidCallback? onLogout;
  final Future<void> Function(ProfilMahasiswaData)? onSave;

  /// Dipanggil saat user submit form ubah password.
  /// Kembalikan `null` jika sukses, atau pesan error (mis. "Password lama salah")
  /// jika gagal — persis seperti behaviour `back()->with('error', ...)` di web.
  final Future<String?> Function(
    String passwordLama,
    String passwordBaru,
    String konfirmasiPassword,
  )? onChangePassword;

  const ProfilMahasiswaScreen({
    super.key,
    required this.initialData,
    this.onNavigate,
    this.onLogout,
    this.onSave,
    this.onChangePassword,
  });

  @override
  State<ProfilMahasiswaScreen> createState() => _ProfilMahasiswaScreenState();
}

class _ProfilMahasiswaScreenState extends State<ProfilMahasiswaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  // Controllers - data diri
  late final TextEditingController _namaCtrl;
  late final TextEditingController _nimCtrl;
  late final TextEditingController _angkatanCtrl;
  late final TextEditingController _umurCtrl;
  late final TextEditingController _tempatLahirCtrl;
  late final TextEditingController _anakKeCtrl;
  late final TextEditingController _jumlahSaudaraCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _noHpCtrl;
  late final TextEditingController _alamatCtrl;

  // Controllers - password
  final _passwordLamaCtrl = TextEditingController();
  final _passwordBaruCtrl = TextEditingController();
  final _konfirmasiPasswordCtrl = TextEditingController();

  String? _programStudi;
  String? _jenisKelamin;
  DateTime? _tanggalLahir;

  bool _saving = false;
  bool _saveSuccess = false;

  bool _passwordSaving = false;
  bool _passwordSuccess = false;
  String? _passwordError;

  ProfilMahasiswaData get _d => widget.initialData;

  bool _isFilled(String? val) => val != null && val.isNotEmpty;

  @override
  void initState() {
    super.initState();
    final d = widget.initialData;
    _namaCtrl         = TextEditingController(text: d.namaLengkap ?? '');
    _nimCtrl          = TextEditingController(text: d.nim ?? '');
    _angkatanCtrl     = TextEditingController(text: d.angkatan ?? '');
    _umurCtrl         = TextEditingController(text: d.umur?.toString() ?? '');
    _tempatLahirCtrl  = TextEditingController(text: d.tempatLahir ?? '');
    _anakKeCtrl       = TextEditingController(text: d.anakKe?.toString() ?? '');
    _jumlahSaudaraCtrl= TextEditingController(text: d.jumlahSaudara?.toString() ?? '');
    _emailCtrl        = TextEditingController(text: d.email ?? '');
    _noHpCtrl         = TextEditingController(text: d.noHp ?? '');
    _alamatCtrl       = TextEditingController(text: d.alamat ?? '');
    _programStudi     = d.programStudi;
    _jenisKelamin     = d.jenisKelamin;
    if (d.tanggalLahir != null && d.tanggalLahir!.isNotEmpty) {
      try { _tanggalLahir = DateTime.parse(d.tanggalLahir!); } catch (_) {}
    }
  }

  @override
  void dispose() {
    for (final c in [
      _namaCtrl, _nimCtrl, _angkatanCtrl, _umurCtrl, _tempatLahirCtrl,
      _anakKeCtrl, _jumlahSaudaraCtrl, _emailCtrl, _noHpCtrl, _alamatCtrl,
    ]) { c.dispose(); }
    _passwordLamaCtrl.dispose();
    _passwordBaruCtrl.dispose();
    _konfirmasiPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _saving = true; _saveSuccess = false; });
    final updated = ProfilMahasiswaData(
      namaLengkap:   _namaCtrl.text.trim(),
      nim:           _nimCtrl.text.trim(),
      programStudi:  _programStudi,
      angkatan:      _angkatanCtrl.text.trim(),
      jenisKelamin:  _jenisKelamin,
      umur:          int.tryParse(_umurCtrl.text.trim()),
      tempatLahir:   _tempatLahirCtrl.text.trim(),
      tanggalLahir:  _tanggalLahir != null
          ? '${_tanggalLahir!.year.toString().padLeft(4, '0')}-'
            '${_tanggalLahir!.month.toString().padLeft(2, '0')}-'
            '${_tanggalLahir!.day.toString().padLeft(2, '0')}'
          : null,
      anakKe:        int.tryParse(_anakKeCtrl.text.trim()),
      jumlahSaudara: int.tryParse(_jumlahSaudaraCtrl.text.trim()),
      email:         _emailCtrl.text.trim(),
      noHp:          _noHpCtrl.text.trim(),
      alamat:        _alamatCtrl.text.trim(),
    );
    try {
      await widget.onSave?.call(updated);
      if (mounted) setState(() { _saveSuccess = true; });
    } finally {
      if (mounted) setState(() { _saving = false; });
    }
  }

  Future<void> _submitPassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;
    setState(() {
      _passwordSaving = true;
      _passwordSuccess = false;
      _passwordError = null;
    });
    try {
      final error = await widget.onChangePassword?.call(
        _passwordLamaCtrl.text,
        _passwordBaruCtrl.text,
        _konfirmasiPasswordCtrl.text,
      );
      if (!mounted) return;
      if (error != null && error.isNotEmpty) {
        setState(() => _passwordError = error);
      } else {
        setState(() => _passwordSuccess = true);
        _passwordLamaCtrl.clear();
        _passwordBaruCtrl.clear();
        _konfirmasiPasswordCtrl.clear();
      }
    } finally {
      if (mounted) setState(() { _passwordSaving = false; });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggalLahir ?? DateTime(2000),
      firstDate: DateTime(1970),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(
            primary: _kPurple,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _tanggalLahir = picked);
  }

  String _formatTanggal(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/'
      '${d.year}';

  @override
  Widget build(BuildContext context) {
    return MahasiswaLayout(
      title: 'Data Diri',
      namaUser: _d.namaLengkap ?? 'Mahasiswa',
      activeRoute: MahasiswaRoute.profil,
      onNavigate: widget.onNavigate,
      onLogout: widget.onLogout,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── PAGE HEADER ──
            const Text(
              'Data Diri',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _kDarkText,
                letterSpacing: -0.1,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Lengkapi data diri kamu agar bisa mengajukan konseling',
              style: TextStyle(fontSize: 12, color: _kGrayText),
            ),
            const SizedBox(height: 16),

            // ── CARD DATA DIRI ──
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: _kBorder, width: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                children: [
                  _CardHeader(
                    namaUser: _d.namaLengkap ?? 'Mahasiswa',
                    nim: _d.nim,
                    programStudi: _d.programStudi,
                  ),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ── SUCCESS STRIP ──
                              if (_saveSuccess) ...[
                                _SuccessStrip(
                                    text: 'Data diri berhasil disimpan.'),
                                const SizedBox(height: 16),
                              ],

                              // ── NOTICE ──
                              const _NoticeBanner(
                                text:
                                    'Beberapa field sudah diisi oleh admin dan tidak dapat diubah. '
                                    'Hubungi admin jika ada kesalahan data.',
                              ),
                              const SizedBox(height: 20),

                              // ══ SECTION: INFORMASI AKADEMIK ══
                              const _SectionLabel(label: 'Informasi Akademik'),
                              const SizedBox(height: 12),
                              _FieldRow(children: [
                                _TextField(
                                  label: 'Nama Lengkap',
                                  required: true,
                                  controller: _namaCtrl,
                                  placeholder: 'Nama lengkap',
                                  readonly: _isFilled(_d.namaLengkap),
                                  validator: (v) => (v == null || v.isEmpty)
                                      ? 'Wajib diisi' : null,
                                ),
                                _TextField(
                                  label: 'NIM',
                                  required: true,
                                  controller: _nimCtrl,
                                  placeholder: 'Nomor Induk Mahasiswa',
                                  readonly: _isFilled(_d.nim),
                                  keyboardType: TextInputType.number,
                                  validator: (v) => (v == null || v.isEmpty)
                                      ? 'Wajib diisi' : null,
                                ),
                              ]),
                              const SizedBox(height: 12),
                              _FieldRow(children: [
                                if (_isFilled(_d.programStudi))
                                  _TextField(
                                    label: 'Program Studi',
                                    required: true,
                                    controller: TextEditingController(
                                        text: _d.programStudi),
                                    readonly: true,
                                  )
                                else
                                  _DropdownField<String>(
                                    label: 'Program Studi',
                                    required: true,
                                    value: _programStudi,
                                    placeholder: 'Pilih Program Studi',
                                    items: _prodiList,
                                    onChanged: (v) =>
                                        setState(() => _programStudi = v),
                                    validator: (v) =>
                                        v == null ? 'Wajib dipilih' : null,
                                  ),
                                _TextField(
                                  label: 'Angkatan',
                                  required: true,
                                  controller: _angkatanCtrl,
                                  placeholder: 'Contoh: 2022',
                                  readonly: _isFilled(_d.angkatan),
                                  keyboardType: TextInputType.number,
                                  validator: (v) => (v == null || v.isEmpty)
                                      ? 'Wajib diisi' : null,
                                ),
                              ]),

                              // ══ SECTION: DATA PRIBADI ══
                              const _SectionDivider(),
                              const _SectionLabel(label: 'Data Pribadi'),
                              const SizedBox(height: 12),
                              _FieldRow(children: [
                                if (_isFilled(_d.jenisKelamin))
                                  _TextField(
                                    label: 'Jenis Kelamin',
                                    required: true,
                                    controller: TextEditingController(
                                        text: _d.jenisKelamin),
                                    readonly: true,
                                  )
                                else
                                  _DropdownField<String>(
                                    label: 'Jenis Kelamin',
                                    required: true,
                                    value: _jenisKelamin,
                                    placeholder: 'Pilih',
                                    items: const ['Laki-laki', 'Perempuan'],
                                    onChanged: (v) =>
                                        setState(() => _jenisKelamin = v),
                                    validator: (v) =>
                                        v == null ? 'Wajib dipilih' : null,
                                  ),
                                _TextField(
                                  label: 'Umur',
                                  required: true,
                                  controller: _umurCtrl,
                                  placeholder: 'Umur',
                                  keyboardType: TextInputType.number,
                                  validator: (v) => (v == null || v.isEmpty)
                                      ? 'Wajib diisi' : null,
                                ),
                              ]),
                              const SizedBox(height: 12),
                              _FieldRow(children: [
                                _TextField(
                                  label: 'Tempat Lahir',
                                  required: true,
                                  controller: _tempatLahirCtrl,
                                  placeholder: 'Kota/kabupaten',
                                  readonly: _isFilled(_d.tempatLahir),
                                  validator: (v) => (v == null || v.isEmpty)
                                      ? 'Wajib diisi' : null,
                                ),
                                _DateField(
                                  label: 'Tanggal Lahir',
                                  required: true,
                                  value: _tanggalLahir,
                                  readonly: _isFilled(_d.tanggalLahir),
                                  formatDate: _formatTanggal,
                                  onTap: _isFilled(_d.tanggalLahir)
                                      ? null : _pickDate,
                                  validator: (_) => _tanggalLahir == null
                                      ? 'Wajib diisi' : null,
                                ),
                              ]),
                              const SizedBox(height: 12),
                              _FieldRow(children: [
                                _TextField(
                                  label: 'Anak Ke',
                                  required: true,
                                  controller: _anakKeCtrl,
                                  placeholder: 'Urutan anak',
                                  keyboardType: TextInputType.number,
                                  validator: (v) => (v == null || v.isEmpty)
                                      ? 'Wajib diisi' : null,
                                ),
                                _TextField(
                                  label: 'Jumlah Saudara',
                                  required: true,
                                  controller: _jumlahSaudaraCtrl,
                                  placeholder: 'Jumlah saudara kandung',
                                  keyboardType: TextInputType.number,
                                  validator: (v) => (v == null || v.isEmpty)
                                      ? 'Wajib diisi' : null,
                                ),
                              ]),

                              // ══ SECTION: KONTAK & ALAMAT ══
                              const _SectionDivider(),
                              const _SectionLabel(label: 'Kontak & Alamat'),
                              const SizedBox(height: 12),
                              _FieldRow(children: [
                                _TextField(
                                  label: 'Email',
                                  required: true,
                                  controller: _emailCtrl,
                                  placeholder: 'email@example.com',
                                  readonly: _isFilled(_d.email),
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (v) => (v == null || v.isEmpty)
                                      ? 'Wajib diisi' : null,
                                ),
                                _TextField(
                                  label: 'Nomor HP',
                                  required: true,
                                  controller: _noHpCtrl,
                                  placeholder: '08xxxxxxxxxx',
                                  readonly: _isFilled(_d.noHp),
                                  keyboardType: TextInputType.phone,
                                  validator: (v) => (v == null || v.isEmpty)
                                      ? 'Wajib diisi' : null,
                                ),
                              ]),
                              const SizedBox(height: 12),
                              _TextAreaField(
                                label: 'Alamat',
                                required: true,
                                controller: _alamatCtrl,
                                placeholder: 'Alamat lengkap',
                                readonly: _isFilled(_d.alamat),
                                validator: (v) => (v == null || v.isEmpty)
                                    ? 'Wajib diisi' : null,
                              ),
                              const SizedBox(height: 4),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── CARD FOOTER ──
                  _CardFooter(
                    saving: _saving,
                    label: 'Simpan Data Diri',
                    onSave: _submit,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── CARD KEAMANAN AKUN ──
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: _kBorder, width: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Form(
                key: _passwordFormKey,
                child: Column(
                  children: [
                    // panel title
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(
                                color: _kDivider, width: 0.5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lock_outline,
                              size: 15, color: _kPurple),
                          const SizedBox(width: 8),
                          const Text(
                            'Keamanan Akun',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _kDarkText,
                            ),
                          ),
                          const Spacer(),
                          const Flexible(
                            child: Text(
                              'Ubah password secara berkala untuk keamanan',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 10.5,
                                color: _kGrayText,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── SUCCESS ──
                          if (_passwordSuccess) ...[
                            const _SuccessStrip(
                                text: 'Password berhasil diperbarui.'),
                            const SizedBox(height: 16),
                          ],

                          // ── ERROR ──
                          if (_passwordError != null) ...[
                            _ErrorStrip(text: _passwordError!),
                            const SizedBox(height: 16),
                          ],

                          _FieldRow(children: [
                            _PasswordField(
                              label: 'Password Lama',
                              controller: _passwordLamaCtrl,
                              placeholder: 'Masukkan password lama',
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Wajib diisi' : null,
                            ),
                            _PasswordField(
                              label: 'Password Baru',
                              controller: _passwordBaruCtrl,
                              placeholder: 'Masukkan password baru',
                              hint: 'Minimal 8 karakter',
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Wajib diisi';
                                if (v.length < 8) return 'Minimal 8 karakter';
                                return null;
                              },
                            ),
                          ]),
                          const SizedBox(height: 12),
                          _PasswordField(
                            label: 'Konfirmasi Password Baru',
                            controller: _konfirmasiPasswordCtrl,
                            placeholder: 'Ulangi password baru',
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Wajib diisi';
                              if (v != _passwordBaruCtrl.text) {
                                return 'Konfirmasi password tidak sama';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _CardFooter(
              saving: _passwordSaving,
              label: 'Simpan Password',
              onSave: _submitPassword,
              standalone: true,
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════
// CARD HEADER
// ════════════════════════════════════════
class _CardHeader extends StatelessWidget {
  final String namaUser;
  final String? nim, programStudi;
  const _CardHeader({
    required this.namaUser,
    this.nim,
    this.programStudi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: _kCardBg,
        border: Border(bottom: BorderSide(color: _kDivider, width: 0.5)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
      ),
      child: Row(
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: _kPurple,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Icon(Icons.person_outline,
                  size: 15, color: Colors.white),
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
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _kDarkText,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'NIM ${nim ?? '-'} · ${programStudi ?? '-'}',
                  style: const TextStyle(
                      fontSize: 11, color: _kGrayText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════
// NOTICE BANNER
// ════════════════════════════════════════
class _NoticeBanner extends StatelessWidget {
  final String text;
  const _NoticeBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF5F3FF),
        border: Border(
          left: BorderSide(color: Color(0xFF401B7B), width: 3),
          right: BorderSide(color: Color(0xFFDDD6FE), width: 0.5),
          top:   BorderSide(color: Color(0xFFDDD6FE), width: 0.5),
          bottom:BorderSide(color: Color(0xFFDDD6FE), width: 0.5),
        ),
        borderRadius: BorderRadius.only(
          topRight:    Radius.circular(4),
          bottomRight: Radius.circular(4),
          bottomLeft:  Radius.circular(4),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.info_outline,
                size: 14, color: Color(0xFF401B7B)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF401B7B),
                    fontWeight: FontWeight.w500, height: 1.5),
                children: [
                  const TextSpan(
                      text: 'Beberapa field sudah diisi oleh admin dan '),
                  const TextSpan(
                    text: 'tidak dapat diubah',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(
                      text: '. Hubungi admin jika ada kesalahan data.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════
// SUCCESS STRIP
// ════════════════════════════════════════
class _SuccessStrip extends StatelessWidget {
  final String text;
  const _SuccessStrip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFF0FDF4),
        border: Border(
          left: BorderSide(color: Color(0xFF16A34A), width: 3),
          right: BorderSide(color: Color(0xFFBBF7D0), width: 0.5),
          top:   BorderSide(color: Color(0xFFBBF7D0), width: 0.5),
          bottom:BorderSide(color: Color(0xFFBBF7D0), width: 0.5),
        ),
        borderRadius: BorderRadius.only(
          topRight:    Radius.circular(8),
          bottomRight: Radius.circular(8),
          bottomLeft:  Radius.circular(8),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.check, size: 14, color: Color(0xFF16A34A)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF15803D),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════
// ERROR STRIP  (mis. "Password lama salah")
// ════════════════════════════════════════
class _ErrorStrip extends StatelessWidget {
  final String text;
  const _ErrorStrip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFFEF2F2),
        border: Border(
          left: BorderSide(color: Color(0xFFDC2626), width: 3),
          right: BorderSide(color: Color(0xFFFECACA), width: 0.5),
          top:   BorderSide(color: Color(0xFFFECACA), width: 0.5),
          bottom:BorderSide(color: Color(0xFFFECACA), width: 0.5),
        ),
        borderRadius: BorderRadius.only(
          topRight:    Radius.circular(4),
          bottomRight: Radius.circular(4),
          bottomLeft:  Radius.circular(4),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.close, size: 14, color: Color(0xFFDC2626)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF991B1B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════
// SECTION HELPERS
// ════════════════════════════════════════
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: _kGrayText,
        letterSpacing: 1.0,
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Divider(color: _kDivider, thickness: 0.5, height: 1),
    );
  }
}

// ════════════════════════════════════════
// FIELD ROW (2-column on wide, 1 on narrow)
// ════════════════════════════════════════
class _FieldRow extends StatelessWidget {
  final List<Widget> children;
  const _FieldRow({required this.children});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    // below 560 logical px → single column
    if (w < 560 || children.length == 1) {
      return Column(
        children: children
            .expand((c) => [c, if (c != children.last) const SizedBox(height: 12)])
            .toList(),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children
          .expand((c) => [
                Expanded(child: c),
                if (c != children.last) const SizedBox(width: 12),
              ])
          .toList(),
    );
  }
}

// ════════════════════════════════════════
// TEXT FIELD
// ════════════════════════════════════════
class _TextField extends StatelessWidget {
  final String label;
  final bool required;
  final TextEditingController controller;
  final String placeholder;
  final bool readonly;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _TextField({
    required this.label,
    required this.required,
    required this.controller,
    this.placeholder = '',
    this.readonly = false,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: label, required: required),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          readOnly: readonly,
          keyboardType: keyboardType,
          validator: readonly ? null : validator,
          style: TextStyle(
            fontSize: 12.5,
            color: readonly ? _kGrayText : _kDarkText,
          ),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: const TextStyle(
                fontSize: 12.5, color: Color(0xFFC2CEDF)),
            filled: true,
            fillColor: readonly
                ? const Color(0xFFF4F5F7)
                : Colors.white,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 13, vertical: 11),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: readonly
                    ? const Color(0xFFEAECF0)
                    : _kBorder,
                width: 0.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                  color: _kPurple, width: 1),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                  color: _kRed, width: 0.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                  color: _kRed, width: 1),
            ),
            errorStyle: const TextStyle(
                fontSize: 11, color: Color(0xFF991B1B),
                fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════
// PASSWORD FIELD (dengan tombol show/hide, seperti di web)
// ════════════════════════════════════════
class _PasswordField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String placeholder;
  final String? hint;
  final String? Function(String?)? validator;

  const _PasswordField({
    required this.label,
    required this.controller,
    this.placeholder = '',
    this.hint,
    this.validator,
  });

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _kBodyText,
          ),
        ),
        const SizedBox(height: 5),
        TextFormField(
          controller: widget.controller,
          obscureText: _obscure,
          validator: widget.validator,
          style: const TextStyle(fontSize: 13, color: _kDarkText),
          decoration: InputDecoration(
            hintText: widget.placeholder,
            hintStyle: const TextStyle(
                fontSize: 12.5, color: Color(0xFFC2CEDF)),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 13, vertical: 11),
            suffixIcon: IconButton(
              icon: Icon(
                _obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 17,
                color: _kGrayText,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: _kBorder, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: _kPurple, width: 1),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: _kRed, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: _kRed, width: 1),
            ),
            errorStyle: const TextStyle(
                fontSize: 11, color: Color(0xFF991B1B),
                fontWeight: FontWeight.w500),
          ),
        ),
        if (widget.hint != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.hint!,
            style: const TextStyle(fontSize: 10.5, color: _kGrayText),
          ),
        ],
      ],
    );
  }
}

// ════════════════════════════════════════
// DROPDOWN FIELD
// ════════════════════════════════════════
class _DropdownField<T> extends StatelessWidget {
  final String label;
  final bool required;
  final T? value;
  final String placeholder;
  final List<T> items;
  final void Function(T?) onChanged;
  final String? Function(T?)? validator;

  const _DropdownField({
    required this.label,
    required this.required,
    required this.value,
    required this.placeholder,
    required this.items,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: label, required: required),
        const SizedBox(height: 5),
        DropdownButtonFormField<T>(
          value: value,
          onChanged: onChanged,
          validator: validator,
          hint: Text(
            placeholder,
            style: const TextStyle(
                fontSize: 12.5, color: Color(0xFFC2CEDF)),
          ),
          icon: const Icon(Icons.keyboard_arrow_down,
              size: 16, color: _kGrayText),
          style: const TextStyle(
              fontSize: 12.5, color: _kDarkText),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 13, vertical: 11),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                  color: _kBorder, width: 0.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                  color: _kPurple, width: 1),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                  color: _kRed, width: 0.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                  color: _kRed, width: 1),
            ),
            errorStyle: const TextStyle(
                fontSize: 11, color: Color(0xFF991B1B),
                fontWeight: FontWeight.w500),
          ),
          items: items
              .map((e) => DropdownMenuItem<T>(
                    value: e,
                    child: Text(
                      e.toString(),
                      style: const TextStyle(
                          fontSize: 12.5, color: _kDarkText),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════
// DATE FIELD
// ════════════════════════════════════════
class _DateField extends StatelessWidget {
  final String label;
  final bool required;
  final DateTime? value;
  final bool readonly;
  final String Function(DateTime) formatDate;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;

  const _DateField({
    required this.label,
    required this.required,
    required this.value,
    required this.readonly,
    required this.formatDate,
    this.onTap,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: label, required: required),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: readonly ? null : onTap,
          child: FormField<String>(
            validator: validator,
            builder: (state) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 13, vertical: 11),
                  decoration: BoxDecoration(
                    color: readonly
                        ? const Color(0xFFF4F5F7)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: state.hasError
                          ? _kRed
                          : readonly
                              ? const Color(0xFFEAECF0)
                              : _kBorder,
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          value != null
                              ? formatDate(value!)
                              : 'Pilih tanggal',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: value != null
                                ? (readonly ? _kGrayText : _kDarkText)
                                : const Color(0xFFC2CEDF),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: readonly ? _kGrayText : _kGrayText,
                      ),
                    ],
                  ),
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      state.errorText!,
                      style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF991B1B),
                          fontWeight: FontWeight.w500),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════
// TEXTAREA FIELD
// ════════════════════════════════════════
class _TextAreaField extends StatelessWidget {
  final String label;
  final bool required;
  final TextEditingController controller;
  final String placeholder;
  final bool readonly;
  final String? Function(String?)? validator;

  const _TextAreaField({
    required this.label,
    required this.required,
    required this.controller,
    this.placeholder = '',
    this.readonly = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: label, required: required),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          readOnly: readonly,
          maxLines: 4,
          validator: readonly ? null : validator,
          style: TextStyle(
            fontSize: 12.5,
            color: readonly ? _kGrayText : _kDarkText,
          ),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: const TextStyle(
                fontSize: 12.5, color: Color(0xFFC2CEDF)),
            filled: true,
            fillColor: readonly
                ? const Color(0xFFF4F5F7)
                : Colors.white,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 13, vertical: 11),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: readonly
                    ? const Color(0xFFEAECF0)
                    : _kBorder,
                width: 0.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                  color: _kPurple, width: 1),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                  color: _kRed, width: 0.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                  color: _kRed, width: 1),
            ),
            errorStyle: const TextStyle(
                fontSize: 11, color: Color(0xFF991B1B),
                fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════
// FIELD LABEL
// ════════════════════════════════════════
class _FieldLabel extends StatelessWidget {
  final String label;
  final bool required;
  const _FieldLabel({required this.label, required this.required});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: _kBodyText,
          letterSpacing: 0.5,
        ),
        children: [
          TextSpan(text: label.toUpperCase()),
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: _kRed),
            ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════
// CARD FOOTER (dipakai untuk data diri & password)
// ════════════════════════════════════════
class _CardFooter extends StatelessWidget {
  final bool saving;
  final String label;
  final VoidCallback onSave;
  /// true jika footer ini berdiri sendiri (bukan bagian bawah card lain)
  /// -> perlu border+radius sendiri sebagai "card" mini.
  final bool standalone;

  const _CardFooter({
    required this.saving,
    required this.onSave,
    this.label = 'Simpan',
    this.standalone = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _kCardBg,
        border: standalone
            ? const Border(
                left: BorderSide(color: _kBorder, width: 0.5),
                right: BorderSide(color: _kBorder, width: 0.5),
                bottom: BorderSide(color: _kBorder, width: 0.5),
              )
            : const Border(top: BorderSide(color: _kDivider, width: 0.5)),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: GestureDetector(
          onTap: saving ? null : onSave,
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 18, vertical: 9),
            decoration: BoxDecoration(
              color: saving ? const Color(0xFF9A8AB0) : _kPurple,
              border: Border.all(
                color: saving ? const Color(0xFF9A8AB0) : _kPurple,
                width: 0.5,
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (saving) ...[
                  const SizedBox(
                    width: 11, height: 11,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 7),
                ] else ...[
                  const Icon(Icons.save_outlined,
                      size: 12, color: Colors.white),
                  const SizedBox(width: 6),
                ],
                Text(
                  saving ? 'Menyimpan...' : label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}