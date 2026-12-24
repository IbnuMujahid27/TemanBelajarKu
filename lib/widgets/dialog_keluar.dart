import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth_provider.dart';
import '../pages/login_page.dart';
import '../services/notification_service.dart';
import '../services/socket_service.dart';
import '../utils/kunci_global.dart';
import '../utils/notifikasi.dart';
import '../utils/sesi_pengguna.dart';

/// Menampilkan konfirmasi keluar. Jika disetujui, sesi login di
/// SharedPreferences dihapus dan pengguna kembali ke halaman login.
Future<void> konfirmasiDanKeluar(BuildContext context) async {
  final auth = context.read<AuthProvider>();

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

  await auth.signOut();
  SocketService.disconnect();
  await NotificationService.batalkanSemuaPengingat();
  await NotificationService.clearSavedToken();
  await SesiPengguna().keluar();
  navigatorKey.currentState!.pushAndRemoveUntil(
    MaterialPageRoute(builder: (context) => const LoginPage()),
    (route) => false,
  );
  Notifikasi.tampil('Anda sudah keluar');
}
