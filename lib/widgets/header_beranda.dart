import 'package:flutter/material.dart';

import '../utils/warna_app.dart';

class HeaderBeranda extends StatelessWidget {
  final String nama;
  final String tanggal;
  final VoidCallback onKeluar;

  /// Dipanggil saat avatar profil di kanan atas diketuk.
  final VoidCallback? onProfil;

  const HeaderBeranda({
    super.key,
    required this.nama,
    required this.tanggal,
    required this.onKeluar,
    this.onProfil,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tanggal,
                style: const TextStyle(fontSize: 14, color: WarnaApp.teksPudar),
              ),
              const SizedBox(height: 4),
              Text(
                'Halo, $nama!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: WarnaApp.teks,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onKeluar,
          tooltip: 'Keluar',
          icon: const Icon(Icons.logout, color: WarnaApp.utama),
        ),
        Tooltip(
          message: 'Profil',
          child: InkWell(
            onTap: onProfil,
            customBorder: const CircleBorder(),
            child: const CircleAvatar(
              radius: 24,
              backgroundColor: WarnaApp.aksen,
              child: Icon(Icons.person, color: WarnaApp.teks, size: 28),
            ),
          ),
        ),
      ],
    );
  }
}
