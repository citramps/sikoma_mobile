import 'package:flutter/material.dart';

import '../models/sesi_model.dart';

class JadwalGroup extends StatelessWidget {
  final String tanggal;
  final List<SesiModel> sesi;

  const JadwalGroup({
    super.key,
    required this.tanggal,
    required this.sesi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color(
            0xFFE4E7ED,
          ),
        ),
        borderRadius:
            BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.all(12),
            decoration:
                const BoxDecoration(
              color: Color(
                0xFFFAFBFC,
              ),
              border: Border(
                bottom: BorderSide(
                  color: Color(
                    0xFFF0F2F5,
                  ),
                ),
              ),
            ),
            child: Text(
              tanggal,
              style: const TextStyle(
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),

          ...sesi.map(
            (item) => ListTile(
              title: Text(
                '${item.start} - ${item.end}',
              ),
              trailing: item.booked
                  ? const Text(
                      'Penuh',
                    )
                  : const Text(
                      'Tersedia',
                    ),
            ),
          ),
        ],
      ),
    );
  }
}