import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // ── LOGIN ──
  static Future<Map<String, dynamic>> login(
    String username,
    String password,
    String role,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'role': role,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    }
  }

  // ── DASHBOARD ──
  static Future<Map<String, dynamic>> getDashboard(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/mahasiswa/dashboard/$userId'),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    }
  }

  // ── PROFIL: GET ──
  static Future<Map<String, dynamic>> getProfil(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/mahasiswa/profil/$userId'),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    }
  }

  // ── PROFIL: UPDATE ──
  static Future<Map<String, dynamic>> updateProfil(
    int userId,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/mahasiswa/profil/$userId/update'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    }
  }

  // ── PROFIL: UPDATE PASSWORD ──
  static Future<Map<String, dynamic>> updatePassword(
    int userId,
    String passwordLama,
    String passwordBaru,
    String konfirmasiPassword,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/mahasiswa/profil/$userId/update-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'password_lama': passwordLama,
          'password_baru': passwordBaru,
          'konfirmasi_password': konfirmasiPassword,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    }
  }

  // ── KONSELOR ──
static Future<Map<String, dynamic>> getKonselor({int? mahasiswaId}) async {
  try {
    final uri = Uri.parse('$baseUrl/mahasiswa/konselor').replace(
      queryParameters: mahasiswaId != null
          ? {'mahasiswa_id': mahasiswaId.toString()}
          : null,
    );

    final response = await http.get(uri);
    return jsonDecode(response.body);
  } catch (e) {
    return {
      'success': false,
      'message': 'Tidak dapat terhubung ke server',
    };
  }
}

  // ── JADWAL KONSELOR ──
  static Future<Map<String, dynamic>> getJadwalKonselor(
    int konselorId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/mahasiswa/konselor/$konselorId/jadwal'),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server',
      };
    }
  }

  // ── SUBMIT PENGAJUAN KONSELING ──
  static Future<Map<String, dynamic>> submitKonseling(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/mahasiswa/submit-konseling'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server',
      };
    }
  }

  // ── RIWAYAT KONSELING ──
  static Future<Map<String, dynamic>> getRiwayat(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/mahasiswa/riwayat/$userId'),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server.',
      };
    }
  }

  // ── DETAIL PENGAJUAN ──
  static Future<Map<String, dynamic>> getDetailPengajuan(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/mahasiswa/pengajuan/$id'),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server.',
      };
    }
  }

  // ── DAFTAR SEMUA PENGAJUAN (semua status: pending/diterima/ditolak/selesai) ──
  static Future<Map<String, dynamic>> getPengajuanList(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/mahasiswa/pengajuan-list/$userId'),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server.',
      };
    }
  }

  // ── BATALKAN PENGAJUAN ──
  static Future<Map<String, dynamic>> batalkanPengajuan(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/mahasiswa/pengajuan/$id/batal'),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server.',
      };
    }
  }
}