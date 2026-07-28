import 'package:flutter/material.dart';
import 'mahasiswa_layout.dart';

import '../screens/mahasiswa/ajukan_konseling_screen.dart';
import '../screens/mahasiswa/riwayat_screen.dart';
import '../screens/mahasiswa/profil_mahasiswa_page.dart';

/// Helper navigasi terpusat untuk sidebar Mahasiswa.
///
/// PRINSIP:
/// - Dashboard selalu menjadi ROOT (route pertama) di stack.
/// - Klik menu sidebar lain (Pilih Jadwal / Riwayat / Profil) akan
///   mengganti seluruh stack di atas Dashboard dengan halaman baru,
///   jadi tidak ada penumpukan halaman dan navigasi selalu konsisten.
/// - Klik "Dashboard" akan pop semua halaman sampai ke Dashboard (root).
///
/// PENTING: setiap halaman tujuan TIDAK menerima parameter `onNavigate`
/// yang berupa closure hasil panggilan `go()` sebelumnya. Sebagai gantinya,
/// setiap halaman memanggil `MahasiswaNav.go(context, ...)` menggunakan
/// BuildContext miliknya sendiri saat sidebar diklik. Ini menghindari bug
/// di mana closure lama membawa referensi `context` basi (dari halaman
/// sebelumnya) yang seharusnya sudah tidak dipakai lagi.
class MahasiswaNav {
  static void go(
    BuildContext context,
    MahasiswaRoute route, {
    required String namaUser,
    required int userId,
    required bool profileComplete,
    VoidCallback? onLogout,
  }) {
    switch (route) {
      case MahasiswaRoute.dashboard:
        Navigator.popUntil(context, (r) => r.isFirst);
        break;

      case MahasiswaRoute.pilihJadwal:
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => AjukanKonselingScreen(
              namaUser       : namaUser,
              mahasiswaId    : userId,
              profileComplete: profileComplete,
              onLogout       : onLogout,
            ),
          ),
          (r) => r.isFirst,
        );
        break;

      case MahasiswaRoute.riwayat:
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => RiwayatScreen(
              userId         : userId,
              namaUser       : namaUser,
              profileComplete: profileComplete,
              onLogout       : onLogout,
            ),
          ),
          (r) => r.isFirst,
        );
        break;

      case MahasiswaRoute.profil:
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => ProfilMahasiswaPage(
              userId  : userId,
              onLogout: onLogout,
            ),
          ),
          (r) => r.isFirst,
        );
        break;
    }
  }
}