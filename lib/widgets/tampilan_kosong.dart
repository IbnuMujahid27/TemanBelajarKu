import 'package:flutter/material.dart';
import '../utils/warna_app.dart';

/// Tampilan saat daftar belum berisi data
class TampilanKosong extends StatelessWidget {
  final String pesan;
  final IconData ikon;

  const TampilanKosong({super.key, required this.pesan, required this.ikon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(ikon, size: 56, color: WarnaApp.teksPudar),
          const SizedBox(height: 12),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(color: WarnaApp.teksPudar, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
