import 'package:flutter/material.dart';

import '../models/tugas.dart';
import '../services/api_client.dart';
import '../services/socket_service.dart';
import '../services/tugas_service.dart';
import '../utils/dekorasi_input.dart';
import '../utils/format_tanggal.dart';
import '../utils/kunci_global.dart';
import '../utils/notifikasi.dart';
import '../utils/sesi_pengguna.dart';
import '../utils/warna_app.dart';
import '../widgets/tombol_utama.dart';

/// Form untuk menambah tugas baru, atau mengubah tugas jika [tugas] diisi.
class FormTugasPage extends StatefulWidget {
  final Tugas? tugas;

  const FormTugasPage({super.key, this.tugas});

  @override
  State<FormTugasPage> createState() => _FormTugasPageState();
}

class _FormTugasPageState extends State<FormTugasPage> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _mapelController = TextEditingController();
  final _tenggatController = TextEditingController();
  final _service = TugasService();

  DateTime? _tenggat;
  bool _loading = false;

  bool get _modeUbah => widget.tugas != null;

  @override
  void initState() {
    super.initState();
    final tugas = widget.tugas;
    if (tugas != null) {
      _judulController.text = tugas.judul;
      _mapelController.text = tugas.mapel;
      _tenggat = tugas.tenggat;
      _tenggatController.text = FormatTanggal.lengkap(tugas.tenggat);
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _mapelController.dispose();
    _tenggatController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tenggat ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil != null) {
      setState(() {
        _tenggat = hasil;
        _tenggatController.text = FormatTanggal.lengkap(hasil);
      });
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final judul = _judulController.text.trim();
    final mapel = _mapelController.text.trim();
    final tenggat = _tenggat!;

    setState(() => _loading = true);
    try {
      final pesan = _modeUbah
          ? await _service.ubah(
              SesiPengguna().idPengguna,
              id: widget.tugas!.id,
              judul: judul,
              mapel: mapel,
              tenggat: tenggat,
            )
          : await _service.tambah(
              SesiPengguna().idPengguna,
              judul: judul,
              mapel: mapel,
              tenggat: tenggat,
            );

      Notifikasi.tampil(pesan);
      // Kabari perangkat lain se-akun bahwa tugas berubah
      SocketService.kirimEvent(
        entitas: 'tugas',
        jenis: _modeUbah ? 'tugas-diubah' : 'tugas-dibuat',
        judul: judul,
        pesan: _modeUbah ? 'Tugas $judul telah diubah' : 'Tugas baru: $judul',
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
        title: Text(_modeUbah ? 'Ubah Tugas' : 'Tambah Tugas'),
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
                  controller: _judulController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: dekorasiInput('Judul tugas', Icons.edit_note),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul tugas tidak boleh kosong!';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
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
                  controller: _tenggatController,
                  readOnly: true,
                  onTap: _pilihTanggal,
                  decoration: dekorasiInput(
                    'Tenggat pengumpulan',
                    Icons.event,
                    akhiran: const Icon(Icons.arrow_drop_down),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Tenggat belum dipilih!';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                TombolUtama(
                  label: _modeUbah ? 'Simpan perubahan' : 'Tambah tugas',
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
