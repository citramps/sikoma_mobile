class KonselorModel {
  final int id;
  final String nama;
  final String status;
  final String? fotoProfil;

  KonselorModel({
    required this.id,
    required this.nama,
    required this.status,
    this.fotoProfil,
  });

  factory KonselorModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return KonselorModel(
      id: json['id'] ?? 0,
      nama: json['nama'] ?? '',
      status: json['status'] ?? '',
      fotoProfil: json['foto_profil'],
    );
  }
}