import 'package:flutter/material.dart';
import '../utils/warna_app.dart';

/// Satu baris informasi (ikon, label, nilai) untuk halaman profil
class BarisInfo extends StatelessWidget {
  final IconData ikon;
  final String label;
  final String nilai;

  const BarisInfo({
    super.key,
    required this.ikon,
    required this.label,
    required this.nilai,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(ikon, color: WarnaApp.utama),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: WarnaApp.teksPudar,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  nilai,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: WarnaApp.teks,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
