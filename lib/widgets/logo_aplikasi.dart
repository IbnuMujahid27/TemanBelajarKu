import 'package:flutter/material.dart';
import '../utils/warna_app.dart';

/// Logo dan nama aplikasi (dipakai di halaman login)
class LogoAplikasi extends StatelessWidget {
  const LogoAplikasi({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: WarnaApp.utama,
          child: Icon(Icons.menu_book, size: 40, color: Colors.white),
        ),
        SizedBox(height: 16),
        Text(
          'TemanBelajarKu',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: WarnaApp.teks,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Teman belajar sederhana untuk mengatur\njadwal belajar anak di rumah',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: WarnaApp.teksPudar),
        ),
      ],
    );
  }
}
