class SesiModel {
  final String start;
  final String end;
  final bool booked;
  final bool tooClose;

  SesiModel({
    required this.start,
    required this.end,
    required this.booked,
    required this.tooClose,
  });

  factory SesiModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return SesiModel(
      start: json['start'] ?? '',
      end: json['end'] ?? '',
      booked: json['booked'] ?? false,
      tooClose: json['too_close'] ?? false,
    );
  }
}