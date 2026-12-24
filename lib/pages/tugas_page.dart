import 'dart:async';

import 'package:flutter/material.dart';

import '../models/tugas.dart';
import '../services/api_client.dart';
import '../services/notification_service.dart';
import '../services/socket_service.dart';
import '../services/tugas_service.dart';
import '../utils/notifikasi.dart';
import '../utils/sesi_pengguna.dart';
import '../utils/warna_app.dart';
import '../widgets/dialog_hapus.dart';
import '../widgets/ringkasan_tugas.dart';
import '../widgets/tampilan_error.dart';
import '../widgets/tampilan_kosong.dart';
import '../widgets/tugas_item.dart';
import 'form_tugas_page.dart';

class TugasPage extends StatefulWidget {
  const TugasPage({super.key});

  @override
  State<TugasPage> createState() => _TugasPageState();
}

class _TugasPageState extends State<TugasPage> {
  final _service = TugasService();

  List<Tugas> _daftarTugas = [];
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
        .where((event) => event.entitas == 'tugas')
        .listen((_) {
          if (mounted) _muatData();
        });
  }

  @override
  void dispose() {
    _langgananRealtime?.cancel();
    super.dispose();
  }

  int get _jumlahSelesai => _daftarTugas.where((t) => t.selesai).length;
  int get _jumlahBelum => _daftarTugas.length - _jumlahSelesai;

  Future<void> _muatData() async {
    try {
      final data = await _service.ambilSemua(SesiPengguna().idPengguna);
      if (!mounted) return;
      setState(() {
        _daftarTugas = data;
        _pesanError = null;
        _loading = false;
      });
      // Pasang pengingat tenggat (H-2 jam) untuk tugas yang belum selesai
      await NotificationService.jadwalkanSemuaTugas(data);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = e.message;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = 'Data tugas tidak dapat diproses.';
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
  Future<void> _bukaForm({Tugas? tugas}) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => FormTugasPage(tugas: tugas)),
    );
    if (berhasil == true) {
      await _muatData();
    }
  }

  Future<void> _ubahStatus(Tugas tugas, bool? nilai) async {
    final statusBaru = nilai ?? false;
    final statusLama = tugas.selesai;

    // Perbarui tampilan lebih dulu, kembalikan jika server gagal
    setState(() {
      tugas.selesai = statusBaru;
    });
    try {
      await _service.ubahStatus(
        SesiPengguna().idPengguna,
        tugas.id,
        statusBaru,
      );
      // Selesai -> pengingat dibatalkan; belum selesai -> dipasang lagi
      await NotificationService.jadwalkanTugas(tugas);
      // Kabari perangkat lain se-akun (perangkat ini tidak menerima sendiri)
      SocketService.kirimEvent(
        entitas: 'tugas',
        jenis: statusBaru ? 'tugas-selesai' : 'tugas-status',
        judul: tugas.judul,
        pesan: statusBaru ? 'Tugas ${tugas.judul} sudah selesai' : null,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        tugas.selesai = statusLama;
      });
      Notifikasi.tampil(e.message, gagal: true);
    }
  }

  Future<void> _hapus(Tugas tugas) async {
    final yakin = await tampilkanDialogHapus(context, nama: tugas.judul);
    if (!yakin) return;

    setState(() => _memproses = true);
    try {
      final pesan = await _service.hapus(SesiPengguna().idPengguna, tugas.id);
      await NotificationService.batalkanTugas(tugas.id);
      SocketService.kirimEvent(
        entitas: 'tugas',
        jenis: 'tugas-dihapus',
        judul: tugas.judul,
        pesan: 'Tugas ${tugas.judul} telah dihapus',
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
      RingkasanTugas(selesai: _jumlahSelesai, belum: _jumlahBelum),
      const SizedBox(height: 24),
      const Text(
        'Daftar tugas',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: WarnaApp.teks,
        ),
      ),
      const SizedBox(height: 12),
      if (_daftarTugas.isEmpty)
        const TampilanKosong(
          pesan: 'Belum ada tugas sekolah.\nKetuk tombol + untuk menambah.',
          ikon: Icons.assignment_outlined,
        )
      else
        ..._daftarTugas.map(
          (tugas) => TugasItem(
            tugas: tugas,
            onChanged: (nilai) => _ubahStatus(tugas, nilai),
            onUbah: () => _bukaForm(tugas: tugas),
            onHapus: () => _hapus(tugas),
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
        tooltip: 'Tambah tugas',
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
              const Text(
                'Tugas sekolah',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: WarnaApp.teks,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Centang tugas yang sudah dikerjakan.',
                style: TextStyle(fontSize: 14, color: WarnaApp.teksPudar),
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
