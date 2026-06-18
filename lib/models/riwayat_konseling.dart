class RiwayatKonseling {
  final int id;
  final String tanggal;
  final String jamMulai;
  final String jamSelesai;
  final String hasilKonseling;
  final String tindakLanjut;
  final String? catatanTambahan;

  RiwayatKonseling({
    required this.id,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    required this.hasilKonseling,
    required this.tindakLanjut,
    this.catatanTambahan,
  });

  factory RiwayatKonseling.fromJson(
    Map<String, dynamic> json,
  ) {
    return RiwayatKonseling(
      id: json['id'],
      tanggal: json['tanggal'] ?? '',
      jamMulai: json['jam_mulai'] ?? '',
      jamSelesai: json['jam_selesai'] ?? '',
      hasilKonseling: json['hasil_konseling'] ?? '',
      tindakLanjut: json['tindak_lanjut'] ?? '',
      catatanTambahan: json['catatan_tambahan'],
    );
  }
}