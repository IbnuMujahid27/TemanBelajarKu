import 'package:flutter/material.dart';
import '../models/tugas.dart';
import '../services/api_client.dart';
import '../services/tugas_service.dart';

/// State global daftar tugas sekolah
class TugasProvider extends ChangeNotifier {
  final TugasService _service = TugasService();

  List<Tugas> _daftar = [];
  bool _loading = true;
  bool _memproses = false; // true saat proses hapus berjalan
  String? _pesanError;
  int _idPengguna = 0;

  List<Tugas> get daftar => _daftar;
  bool get loading => _loading;
  bool get memproses => _memproses;
  String? get pesanError => _pesanError;
  int get total => _daftar.length;
  int get jumlahSelesai => _daftar.where((t) => t.selesai).length;
  int get jumlahBelum => total - jumlahSelesai;

  /// READ: memuat tugas milik pengguna dari server
  Future<void> muat(int idPengguna) async {
    _idPengguna = idPengguna;
    try {
      final data = await _service.ambilSemua(idPengguna);
      // Abaikan hasil jika pengguna sudah berganti/logout saat menunggu
      if (_idPengguna != idPengguna) return;
      _daftar = data;
      _pesanError = null;
    } on ApiException catch (e) {
      if (_idPengguna != idPengguna) return;
      _pesanError = e.message;
    } catch (e) {
      if (_idPengguna != idPengguna) return;
      _pesanError = 'Data tugas tidak dapat diproses.';
    }
    _loading = false;
    notifyListeners();
  }

  /// Memuat ulang tanpa menampilkan loading penuh (pull-to-refresh)
  Future<void> muatUlang() => muat(_idPengguna);

  /// Memuat ulang dengan loading penuh (tombol "Coba lagi")
  Future<void> cobaLagi() {
    _loading = true;
    _pesanError = null;
    notifyListeners();
    return muat(_idPengguna);
  }

  /// CREATE: tambah tugas, lalu muat ulang daftar. Mengembalikan pesan server.
  Future<String> tambah({
    required String judul,
    required String mapel,
    required DateTime tenggat,
  }) async {
    final pesan = await _service.tambah(
      _idPengguna,
      judul: judul,
      mapel: mapel,
      tenggat: tenggat,
    );
    await muat(_idPengguna);
    return pesan;
  }

  /// UPDATE: ubah isi tugas, lalu muat ulang daftar
  Future<String> ubah({
    required int id,
    required String judul,
    required String mapel,
    required DateTime tenggat,
  }) async {
    final pesan = await _service.ubah(
      _idPengguna,
      id: id,
      judul: judul,
      mapel: mapel,
      tenggat: tenggat,
    );
    await muat(_idPengguna);
    return pesan;
  }

  /// UPDATE: ubah status selesai. Tampilan diperbarui lebih dulu,
  /// dikembalikan jika server gagal.
  Future<void> ubahStatus(Tugas tugas, bool selesai) async {
    final statusLama = tugas.selesai;
    tugas.selesai = selesai;
    notifyListeners();
    try {
      await _service.ubahStatus(_idPengguna, tugas.id, selesai);
    } on ApiException {
      tugas.selesai = statusLama;
      notifyListeners();
      rethrow;
    }
  }

  /// DELETE: hapus tugas, lalu muat ulang daftar
  Future<String> hapus(Tugas tugas) async {
    _memproses = true;
    notifyListeners();
    try {
      final pesan = await _service.hapus(_idPengguna, tugas.id);
      await muat(_idPengguna);
      return pesan;
    } finally {
      _memproses = false;
      notifyListeners();
    }
  }

  /// Dipanggil saat logout agar data pengguna sebelumnya tidak tersisa
  void reset() {
    _idPengguna = 0;
    _daftar = [];
    _loading = true;
    _memproses = false;
    _pesanError = null;
    notifyListeners();
  }
}
