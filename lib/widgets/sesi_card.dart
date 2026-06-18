import 'package:flutter/material.dart';

import '../models/sesi_model.dart';

class SesiCard extends StatelessWidget {
  final SesiModel sesi;
  final VoidCallback onTap;

  const SesiCard({
    super.key,
    required this.sesi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final penuh = sesi.booked;

    return Container(
      padding:
          const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: penuh
            ? const Color(
                0xFFFFF0F0,
              )
            : Colors.white,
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
          Text(
            '${sesi.start} - ${sesi.end}',
            style: const TextStyle(
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          ElevatedButton(
            onPressed:
                penuh ? null : onTap,
            child: Text(
              penuh
                  ? 'Penuh'
                  : 'Pilih',
            ),
          ),
        ],
      ),
    );
  }
}