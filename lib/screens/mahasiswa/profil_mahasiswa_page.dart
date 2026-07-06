import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/mahasiswa_layout.dart';
import '../../widgets/mahasiswa_navigation.dart';
import 'profile_screen.dart';


class ProfilMahasiswaPage extends StatefulWidget {
  final int userId;
  final void Function(MahasiswaRoute)? onNavigate;
  final VoidCallback? onLogout;

  const ProfilMahasiswaPage({
    super.key,
    required this.userId,
    this.onNavigate,
    this.onLogout,
  });

  @override
  State<ProfilMahasiswaPage> createState() => _ProfilMahasiswaPageState();
}

class _ProfilMahasiswaPageState extends State<ProfilMahasiswaPage> {
  bool _loading = true;
  String? _error;
  ProfilMahasiswaData? _data;

  @override
  void initState() {
    super.initState();
    _loadProfil();
  }

  Future<void> _loadProfil() async {
    setState(() { _loading = true; _error = null; });

    final res = await ApiService.getProfil(widget.userId);

    if (!mounted) return;

    if (res['success'] == true) {
      setState(() {
        _data = ProfilMahasiswaData(
          namaLengkap:   res['nama_lengkap'],
          nim:           res['nim'],
          programStudi:  res['program_studi'],
          angkatan:      res['angkatan']?.toString(),
          jenisKelamin:  res['jenis_kelamin'],
          umur:          res['umur'] != null
                            ? int.tryParse(res['umur'].toString())
                            : null,
          tempatLahir:   res['tempat_lahir'],
          tanggalLahir:  res['tanggal_lahir'],
          anakKe:        res['anak_ke'] != null
                            ? int.tryParse(res['anak_ke'].toString())
                            : null,
          jumlahSaudara: res['jumlah_saudara'] != null
                            ? int.tryParse(res['jumlah_saudara'].toString())
                            : null,
          email:         res['email'],
          noHp:          res['no_hp'],
          alamat:        res['alamat'],
        );
        _loading = false;
      });
    } else {
      setState(() {
        _error = res['message'] ?? 'Gagal memuat data.';
        _loading = false;
      });
    }
  }

  Future<void> _saveProfil(ProfilMahasiswaData d) async {
    final payload = {
      if (d.namaLengkap   != null) 'nama_lengkap':   d.namaLengkap,
      if (d.nim           != null) 'nim':             d.nim,
      if (d.programStudi  != null) 'program_studi':   d.programStudi,
      if (d.angkatan      != null) 'angkatan':        d.angkatan,
      if (d.jenisKelamin  != null) 'jenis_kelamin':   d.jenisKelamin,
      if (d.umur          != null) 'umur':            d.umur,
      if (d.tempatLahir   != null) 'tempat_lahir':    d.tempatLahir,
      if (d.tanggalLahir  != null) 'tanggal_lahir':   d.tanggalLahir,
      if (d.anakKe        != null) 'anak_ke':         d.anakKe,
      if (d.jumlahSaudara != null) 'jumlah_saudara':  d.jumlahSaudara,
      if (d.email         != null) 'email':           d.email,
      if (d.noHp          != null) 'no_hp':           d.noHp,
      if (d.alamat        != null) 'alamat':          d.alamat,
    };

    final res = await ApiService.updateProfil(widget.userId, payload);

    if (!mounted) return;

    if (res['success'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Gagal menyimpan data.'),
          backgroundColor: const Color(0xFFC0392B),
        ),
      );
      throw Exception(res['message']);
    } else {
      if (mounted) {
        setState(() {
          _data = d;
        });
      }
    }
  }

  /// Dipanggil dari form "Keamanan Akun" di ProfilMahasiswaScreen.
  /// Return null kalau sukses, atau pesan error (mis. "Password lama salah")
  /// kalau gagal.
  Future<String?> _changePassword(
    String passwordLama,
    String passwordBaru,
    String konfirmasiPassword,
  ) async {
    final res = await ApiService.updatePassword(
      widget.userId,
      passwordLama,
      passwordBaru,
      konfirmasiPassword,
    );

    if (res['success'] == true) {
      return null;
    }
    return res['message'] ?? 'Gagal memperbarui password.';
  }

  void _handleNavigate(MahasiswaRoute route) {
    if (widget.onNavigate != null) {
      widget.onNavigate!(route);
      return;
    }
    MahasiswaNav.go(
      context,
      route,
      namaUser       : _data?.namaLengkap ?? 'Mahasiswa',
      userId         : widget.userId,
      profileComplete: _data?.isComplete ?? true,
      onLogout       : widget.onLogout,
    );
  }

  @override
  Widget build(BuildContext context) {
    // ── LOADING ──
    if (_loading) {
      return MahasiswaLayout(
        title: 'Data Diri',
        namaUser: '-',
        activeRoute: MahasiswaRoute.profil,
        onNavigate: _handleNavigate,
        onLogout: widget.onLogout,
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(Color(0xFF6D5B8C)),
          ),
        ),
      );
    }

    // ── ERROR ──
    if (_error != null) {
      return MahasiswaLayout(
        title: 'Data Diri',
        namaUser: '-',
        activeRoute: MahasiswaRoute.profil,
        onNavigate: _handleNavigate,
        onLogout: widget.onLogout,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_outlined,
                    size: 40, color: Color(0xFF9098A9)),
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF6B7585)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: _loadProfil,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 9),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6D5B8C),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Text(
                      'Coba Lagi',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ── SCREEN ──
    return ProfilMahasiswaScreen(
      initialData: _data!,
      onNavigate: _handleNavigate,
      onLogout: widget.onLogout,
      onSave: _saveProfil,
      onChangePassword: _changePassword,
    );
  }
}