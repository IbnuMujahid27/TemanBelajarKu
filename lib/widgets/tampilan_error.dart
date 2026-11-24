import 'package:flutter/material.dart';
import '../utils/warna_app.dart';

/// Tampilan saat data gagal dimuat, lengkap dengan tombol coba lagi
class TampilanError extends StatelessWidget {
  final String pesan;
  final VoidCallback onCobaLagi;

  const TampilanError({
    super.key,
    required this.pesan,
    required this.onCobaLagi,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: [
          const Icon(Icons.cloud_off, size: 56, color: WarnaApp.teksPudar),
          const SizedBox(height: 12),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(color: WarnaApp.teks, fontSize: 15),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onCobaLagi,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
            style: ElevatedButton.styleFrom(
              backgroundColor: WarnaApp.utama,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
