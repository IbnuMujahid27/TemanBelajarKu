import 'package:flutter/material.dart';
import '../pages/login_page.dart';
import '../utils/kunci_global.dart';
import '../utils/notifikasi.dart';
import '../utils/sesi_pengguna.dart';

/// Menampilkan konfirmasi keluar. Jika disetujui, sesi login di
/// SharedPreferences dihapus dan pengguna kembali ke halaman login.
Future<void> konfirmasiDanKeluar(BuildContext context) async {
  final yakin = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Keluar'),
      content: const Text('Yakin ingin keluar dari akun?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Keluar'),
        ),
      ],
    ),
  );

  if (yakin != true) return;

  await SesiPengguna().keluar();
  navigatorKey.currentState!.pushAndRemoveUntil(
    MaterialPageRoute(builder: (context) => const LoginPage()),
    (route) => false,
  );
  Notifikasi.tampil('Anda sudah keluar');
}
