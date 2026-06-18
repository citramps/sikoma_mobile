import 'package:flutter/material.dart';

// TODO: Kirim blade dashboard admin ke Claude untuk dibuatkan versi Flutter-nya
const kPurple     = Color(0xFF6D5B8C);
const kBg         = Color(0xFFF5F6F8);
const kGrayText   = Color(0xFF6B7585);

class DashboardScreen extends StatelessWidget {
  final String namaUser;

  const DashboardScreen({super.key, required this.namaUser});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  color: kPurple,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('SISTEM LAYANAN KONSELING',
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: Colors.white60,
                              letterSpacing: 1.2)),
                      const SizedBox(height: 6),
                      Text('Selamat Datang,\n$namaUser',
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.3)),
                      const SizedBox(height: 4),
                      const Text('Dashboard Administrator',
                          style:
                              TextStyle(fontSize: 12, color: Colors.white60)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'Dashboard admin sedang dalam pengembangan.\nKirim blade dashboard admin untuk dibuatkan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: kGrayText, height: 1.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}