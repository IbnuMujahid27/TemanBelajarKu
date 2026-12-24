import 'package:flutter/material.dart';

import '../models/jadwal.dart';
import '../services/api_client.dart';
import '../services/jadwal_service.dart';
import '../services/socket_service.dart';
import '../utils/dekorasi_input.dart';
import '../utils/format_tanggal.dart';
import '../utils/kunci_global.dart';
import '../utils/notifikasi.dart';
import '../utils/sesi_pengguna.dart';
import '../utils/warna_app.dart';
import '../widgets/tombol_utama.dart';

/// Form untuk menambah jadwal baru, atau mengubah jadwal jika [jadwal] diisi.
class FormJadwalPage extends StatefulWidget {
  final Jadwal? jadwal;

  const FormJadwalPage({super.key, this.jadwal});

  @override
  State<FormJadwalPage> createState() => _FormJadwalPageState();
}

class _FormJadwalPageState extends State<FormJadwalPage> {
  final _formKey = GlobalKey<FormState>();
  final _mapelController = TextEditingController();
  final _jamController = TextEditingController();
  final _catatanController = TextEditingController();
  final _service = JadwalService();

  bool _loading = false;

  bool get _modeUbah => widget.jadwal != null;

  @override
  void initState() {
    super.initState();
    final jadwal = widget.jadwal;
    if (jadwal != null) {
      _mapelController.text = jadwal.mapel;
      _jamController.text = jadwal.jam;
      _catatanController.text = jadwal.catatan;
    }
  }

  @override
  void dispose() {
    _mapelController.dispose();
    _jamController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihJam() async {
    final jamAwal =
        FormatTanggal.parseJam(_jamController.text) ?? TimeOfDay.now();
    final hasil = await showTimePicker(context: context, initialTime: jamAwal);
    if (hasil != null) {
      setState(() {
        _jamController.text = FormatTanggal.jam(hasil);
      });
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final mapel = _mapelController.text.trim();
    final jam = _jamController.text.trim();
    final catatan = _catatanController.text.trim();

    setState(() => _loading = true);
    try {
      final pesan = _modeUbah
          ? await _service.ubah(
              SesiPengguna().idPengguna,
              id: widget.jadwal!.id,
              mapel: mapel,
              jam: jam,
              catatan: catatan,
            )
          : await _service.tambah(
              SesiPengguna().idPengguna,
              mapel: mapel,
              jam: jam,
              catatan: catatan,
            );

      Notifikasi.tampil(pesan);
      // Kabari perangkat lain se-akun bahwa jadwal berubah
      SocketService.kirimEvent(
        entitas: 'jadwal',
        jenis: _modeUbah ? 'jadwal-diubah' : 'jadwal-dibuat',
        judul: mapel,
        pesan: _modeUbah ? 'Jadwal $mapel telah diubah' : 'Jadwal baru: $mapel',
      );
      // Kirim true ke halaman sebelumnya sebagai tanda data perlu dimuat ulang
      navigatorKey.currentState!.pop(true);
    } on ApiException catch (e) {
      Notifikasi.tampil(e.message, gagal: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Jadwal' : 'Tambah Jadwal'),
        backgroundColor: WarnaApp.latar,
        foregroundColor: WarnaApp.teks,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _mapelController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: dekorasiInput(
                    'Mata pelajaran',
                    Icons.menu_book_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Mata pelajaran tidak boleh kosong!';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _jamController,
                  readOnly: true,
                  onTap: _pilihJam,
                  decoration: dekorasiInput(
                    'Jam belajar',
                    Icons.access_time,
                    akhiran: const Icon(Icons.arrow_drop_down),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Jam belajar belum dipilih!';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _catatanController,
                  maxLines: 2,
                  maxLength: 300,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: dekorasiInput(
                    'Catatan (opsional)',
                    Icons.notes_outlined,
                  ),
                ),
                const SizedBox(height: 12),
                TombolUtama(
                  label: _modeUbah ? 'Simpan perubahan' : 'Tambah jadwal',
                  loading: _loading,
                  onPressed: _simpan,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
