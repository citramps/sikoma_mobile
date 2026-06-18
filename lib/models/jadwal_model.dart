import 'sesi_model.dart';

class JadwalModel {
  final int id;
  final String tanggal;
  final List<SesiModel> sesi;

  JadwalModel({
    required this.id,
    required this.tanggal,
    required this.sesi,
  });

  factory JadwalModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return JadwalModel(
      id: json['id'] ?? 0,
      tanggal: json['tanggal'] ?? '',
      sesi: (json['sesi'] as List<dynamic>)
          .map(
            (e) => SesiModel.fromJson(e),
          )
          .toList(),
    );
  }
}