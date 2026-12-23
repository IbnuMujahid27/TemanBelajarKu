import 'package:flutter/material.dart';
import '../models/pengguna.dart';
import '../services/notification_service.dart';
import '../utils/sesi_pengguna.dart';
import '../utils/warna_app.dart';
import '../widgets/baris_info.dart';
import '../widgets/dialog_keluar.dart';
import '../widgets/tampilan_kosong.dart';

/// Menampilkan data pengguna yang dibaca dari SharedPreferences
class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  Pengguna? _pengguna;
  bool _loading = true;
  String? _fcmToken;
  String _statusNotifikasi = 'Memeriksa status notifikasi...';

  @override
  void initState() {
    super.initState();
    _muatProfil();
    _muatStatusNotifikasi();
  }

  Future<void> _muatProfil() async {
    final data = await SesiPengguna().bacaTersimpan();
    if (!mounted) return;
    setState(() {
      _pengguna = data;
      _loading = false;
    });
  }

  Future<void> _muatStatusNotifikasi() async {
    final token = await NotificationService.getToken();
    if (!mounted) return;
    setState(() {
      _fcmToken = token;
      _statusNotifikasi = token == null
          ? 'Token FCM belum tersedia. Coba izinkan notifikasi.'
          : 'FCM aktif. Token siap dipakai untuk pengujian.';
    });
  }

  Future<void> _kirimNotifikasiUji() async {
    await NotificationService.showLocalNotification(
      title: 'TemanBelajarKu',
      body: 'Ini notifikasi uji lokal. FCM siap digunakan di aplikasi kamu.',
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notifikasi uji ditampilkan')),
    );
  }

  Future<void> _sinkronToken() async {
    final pengguna = _pengguna;
    if (pengguna == null) return;
    await NotificationService.syncTokenToServer(pengguna.id.toString());
    await _muatStatusNotifikasi();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sinkronisasi token FCM dicoba ke server')),
    );
  }

  Widget _bangunIsi(Pengguna pengguna) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Profil pengguna',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: WarnaApp.teks,
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 44,
                backgroundColor: WarnaApp.aksen,
                child: Icon(Icons.person, size: 48, color: WarnaApp.teks),
              ),
              const SizedBox(height: 12),
              Text(
                pengguna.nama,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: WarnaApp.teks,
                ),
              ),
              Text(
                '@${pengguna.username}',
                style: const TextStyle(color: WarnaApp.teksPudar),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              BarisInfo(
                ikon: Icons.badge_outlined,
                label: 'ID pengguna',
                nilai: '${pengguna.id}',
              ),
              const Divider(height: 1),
              BarisInfo(
                ikon: Icons.person_outline,
                label: 'Nama',
                nilai: pengguna.nama,
              ),
              const Divider(height: 1),
              BarisInfo(
                ikon: Icons.alternate_email,
                label: 'Username',
                nilai: pengguna.username,
              ),
              const Divider(height: 1),
              const BarisInfo(
                ikon: Icons.verified_user_outlined,
                label: 'Status',
                nilai: 'Sedang masuk',
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Data di atas dibaca dari penyimpanan lokal (SharedPreferences).',
            style: TextStyle(fontSize: 12, color: WarnaApp.teksPudar),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.notifications_active_outlined, color: WarnaApp.utama),
                  SizedBox(width: 8),
                  Text(
                    'Notifikasi Realtime (FCM)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: WarnaApp.teks,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(_statusNotifikasi, style: const TextStyle(color: WarnaApp.teksPudar)),
              if (_fcmToken != null) ...[
                const SizedBox(height: 8),
                const Text(
                  'FCM Token (untuk uji kirim dari Firebase Console):',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  _fcmToken!,
                  style: const TextStyle(fontSize: 11, color: WarnaApp.teksPudar),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: _kirimNotifikasiUji,
                    icon: const Icon(Icons.notification_add_outlined),
                    label: const Text('Uji Notifikasi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: WarnaApp.utama,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _sinkronToken,
                    icon: const Icon(Icons.sync),
                    label: const Text('Sinkron Token'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Tip: copy token ini lalu kirim test message dari Firebase Console > Cloud Messaging.',
                style: TextStyle(fontSize: 12, color: WarnaApp.teksPudar),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 52,
          child: OutlinedButton.icon(
            onPressed: () => konfirmasiDanKeluar(context),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar', style: TextStyle(fontSize: 16)),
            style: OutlinedButton.styleFrom(
              foregroundColor: WarnaApp.peringatan,
              side: const BorderSide(color: WarnaApp.peringatan),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pengguna = _pengguna;

    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : pengguna == null
                ? const TampilanKosong(
                    pesan: 'Data pengguna tidak ditemukan.',
                    ikon: Icons.person_off_outlined,
                  )
                : _bangunIsi(pengguna),
      ),
    );
  }
}
