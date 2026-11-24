import 'package:flutter/material.dart';
import '../models/pengguna.dart';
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

  @override
  void initState() {
    super.initState();
    _muatProfil();
  }

  Future<void> _muatProfil() async {
    final data = await SesiPengguna().bacaTersimpan();
    if (!mounted) return;
    setState(() {
      _pengguna = data;
      _loading = false;
    });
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
