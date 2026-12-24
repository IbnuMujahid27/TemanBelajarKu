import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../services/socket_service.dart';
import '../utils/kunci_global.dart';
import '../utils/sesi_pengguna.dart';
import '../utils/warna_app.dart';
import '../widgets/logo_aplikasi.dart';
import 'halaman_utama.dart';
import 'login_page.dart';

/// Halaman pertama saat aplikasi dibuka. Memeriksa sesi login yang tersimpan
/// di SharedPreferences, lalu menentukan tujuan: Beranda atau Login.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _periksaSesi();
  }

  Future<void> _periksaSesi() async {
    // Muat sesi dan tahan splash minimal 1,5 detik
    await Future.wait([
      SesiPengguna().muat(),
      Future.delayed(const Duration(milliseconds: 1500)),
    ]);

    // Inisialisasi notifikasi (izin + channel + listener foreground)
    await NotificationService.initialize();

    // Jika sudah login, sinkronkan FCM token ke server dan
    // hubungkan socket realtime untuk notifikasi antar perangkat se-akun
    if (SesiPengguna().sudahLogin) {
      await NotificationService.syncTokenToServer(
        SesiPengguna().idPengguna.toString(),
      );
      await SocketService.connect(SesiPengguna().idPengguna);
    }

    if (!mounted) return;

    final Widget tujuan = SesiPengguna().sudahLogin
        ? const HalamanUtama()
        : const LoginPage();

    navigatorKey.currentState!.pushReplacement(
      MaterialPageRoute(builder: (context) => tujuan),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LogoAplikasi(),
            SizedBox(height: 40),
            CircularProgressIndicator(color: WarnaApp.utama),
            SizedBox(height: 16),
            Text(
              'Memeriksa sesi, mohon tunggu...',
              style: TextStyle(color: WarnaApp.teksPudar),
            ),
          ],
        ),
      ),
    );
  }
}
