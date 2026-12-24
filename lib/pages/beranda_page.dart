import 'dart:async';

import 'package:flutter/material.dart';

import '../models/jadwal.dart';
import '../services/api_client.dart';
import '../services/jadwal_service.dart';
import '../services/notification_service.dart';
import '../services/socket_service.dart';
import '../utils/format_tanggal.dart';
import '../utils/notifikasi.dart';
import '../utils/sesi_pengguna.dart';
import '../utils/warna_app.dart';
import '../widgets/dialog_hapus.dart';
import '../widgets/dialog_keluar.dart';
import '../widgets/header_beranda.dart';
import '../widgets/jadwal_item.dart';
import '../widgets/kartu_progres.dart';
import '../widgets/tampilan_error.dart';
import '../widgets/tampilan_kosong.dart';
import 'form_jadwal_page.dart';

class BerandaPage extends StatefulWidget {
  /// Dipanggil saat avatar profil di kanan atas diketuk
  /// (diisi oleh HalamanUtama untuk pindah ke tab Profil).
  final VoidCallback? onProfil;

  const BerandaPage({super.key, this.onProfil});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  final _service = JadwalService();

  List<Jadwal> _daftarJadwal = [];
  bool _loading = true;
  bool _memproses = false; // true saat proses hapus berjalan
  String? _pesanError;
  StreamSubscription<RealtimeEvent>? _langgananRealtime;

  @override
  void initState() {
    super.initState();
    _muatData();
    // Event realtime dari perangkat lain se-akun: muat ulang daftar ini
    _langgananRealtime = SocketService.events
        .where((event) => event.entitas == 'jadwal')
        .listen((_) {
          if (mounted) _muatData();
        });
  }

  @override
  void dispose() {
    _langgananRealtime?.cancel();
    super.dispose();
  }

  int get _jumlahSelesai => _daftarJadwal.where((j) => j.selesai).length;

  Future<void> _muatData() async {
    try {
      final data = await _service.ambilSemua(SesiPengguna().idPengguna);
      if (!mounted) return;
      setState(() {
        _daftarJadwal = data;
        _pesanError = null;
        _loading = false;
      });
      // Pasang pengingat harian untuk semua jadwal yang belum selesai
      await NotificationService.jadwalkanSemuaJadwal(data);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = e.message;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = 'Data jadwal tidak dapat diproses.';
        _loading = false;
      });
    }
  }

  void _cobaLagi() {
    setState(() {
      _loading = true;
      _pesanError = null;
    });
    _muatData();
  }

  /// Membuka form; jika form mengirim true (data tersimpan), muat ulang daftar
  Future<void> _bukaForm({Jadwal? jadwal}) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => FormJadwalPage(jadwal: jadwal)),
    );
    if (berhasil == true) {
      await _muatData();
    }
  }

  Future<void> _ubahStatus(Jadwal jadwal, bool? nilai) async {
    final statusBaru = nilai ?? false;
    final statusLama = jadwal.selesai;

    // Perbarui tampilan lebih dulu, kembalikan jika server gagal
    setState(() {
      jadwal.selesai = statusBaru;
    });
    try {
      await _service.ubahStatus(
        SesiPengguna().idPengguna,
        jadwal.id,
        statusBaru,
      );
      // Selesai -> pengingat dibatalkan; belum selesai -> dipasang lagi
      await NotificationService.jadwalkanJadwal(jadwal);
      // Kabari perangkat lain se-akun (perangkat ini tidak menerima sendiri)
      SocketService.kirimEvent(
        entitas: 'jadwal',
        jenis: statusBaru ? 'jadwal-selesai' : 'jadwal-status',
        judul: jadwal.mapel,
        pesan: statusBaru ? 'Jadwal ${jadwal.mapel} sudah selesai' : null,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        jadwal.selesai = statusLama;
      });
      Notifikasi.tampil(e.message, gagal: true);
    }
  }

  Future<void> _hapus(Jadwal jadwal) async {
    final yakin = await tampilkanDialogHapus(context, nama: jadwal.mapel);
    if (!yakin) return;

    setState(() => _memproses = true);
    try {
      final pesan = await _service.hapus(SesiPengguna().idPengguna, jadwal.id);
      await NotificationService.batalkanJadwal(jadwal.id);
      SocketService.kirimEvent(
        entitas: 'jadwal',
        jenis: 'jadwal-dihapus',
        judul: jadwal.mapel,
        pesan: 'Jadwal ${jadwal.mapel} telah dihapus',
      );
      Notifikasi.tampil(pesan);
      await _muatData();
    } on ApiException catch (e) {
      Notifikasi.tampil(e.message, gagal: true);
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
  }

  List<Widget> _bangunIsi() {
    if (_loading) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 80),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (_pesanError != null) {
      return [TampilanError(pesan: _pesanError!, onCobaLagi: _cobaLagi)];
    }

    return [
      KartuProgres(selesai: _jumlahSelesai, total: _daftarJadwal.length),
      const SizedBox(height: 24),
      const Text(
        'Jadwal belajar',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: WarnaApp.teks,
        ),
      ),
      const SizedBox(height: 12),
      if (_daftarJadwal.isEmpty)
        const TampilanKosong(
          pesan: 'Belum ada jadwal belajar.\nKetuk tombol + untuk menambah.',
          ikon: Icons.event_note,
        )
      else
        ..._daftarJadwal.map(
          (jadwal) => JadwalItem(
            jadwal: jadwal,
            onChanged: (nilai) => _ubahStatus(jadwal, nilai),
            onUbah: () => _bukaForm(jadwal: jadwal),
            onHapus: () => _hapus(jadwal),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaForm(),
        backgroundColor: WarnaApp.aksen,
        foregroundColor: WarnaApp.teks,
        tooltip: 'Tambah jadwal',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _muatData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: [
              if (_memproses) ...const [
                LinearProgressIndicator(),
                SizedBox(height: 12),
              ],
              HeaderBeranda(
                nama: SesiPengguna().nama,
                tanggal: FormatTanggal.lengkap(DateTime.now()),
                onKeluar: () => konfirmasiDanKeluar(context),
                onProfil: widget.onProfil,
              ),
              const SizedBox(height: 20),
              ..._bangunIsi(),
            ],
          ),
        ),
      ),
    );
  }
}
