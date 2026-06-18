import 'package:flutter/material.dart';

import '../models/konselor_model.dart';

class KonselorCard extends StatelessWidget {
  final KonselorModel konselor;
  final VoidCallback onAjukan;

  const KonselorCard({
    super.key,
    required this.konselor,
    required this.onAjukan,
  });

  @override
  Widget build(BuildContext context) {
    final tersedia =
        konselor.status.toLowerCase() ==
        'aktif';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color(0xFFE4E7ED),
        ),
        borderRadius:
            BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration:
                      BoxDecoration(
                    color: const Color(
                      0xFFF5F6F8,
                    ),
                    borderRadius:
                        BorderRadius
                            .circular(8),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Text(
                        konselor.nama,
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                        height: 4,
                      ),

                      const Text(
                        'Konselor Mahasiswa',
                        style:
                            TextStyle(
                          fontSize: 12,
                          color:
                              Colors.grey,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      Container(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration:
                            BoxDecoration(
                          color: tersedia
                              ? const Color(
                                  0xFFF0FDF4)
                              : const Color(
                                  0xFFFDF2F2),
                          borderRadius:
                              BorderRadius
                                  .circular(
                                      4),
                        ),
                        child: Text(
                          tersedia
                              ? 'Tersedia'
                              : 'Tidak Tersedia',
                          style:
                              TextStyle(
                            fontSize: 11,
                            fontWeight:
                                FontWeight
                                    .w600,
                            color: tersedia
                                ? const Color(
                                    0xFF166534)
                                : const Color(
                                    0xFF991B1B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.all(12),
            decoration:
                const BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Color(
                    0xFFF0F2F5,
                  ),
                ),
              ),
            ),
            child: ElevatedButton(
              onPressed:
                  tersedia
                      ? onAjukan
                      : null,
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(
                  0xFF6D5B8C,
                ),
                foregroundColor:
                    Colors.white,
              ),
              child: const Text(
                'Ajukan Konseling',
              ),
            ),
          ),
        ],
      ),
    );
  }
}