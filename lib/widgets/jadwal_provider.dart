import 'package:flutter/material.dart';
import '../models/jadwal.dart';
import '../services/api_client.dart';
import '../services/jadwal_service.dart';

/// State global daftar jadwal belajar. Semua halaman yang membutuhkan
/// data jadwal membaca dari sini, sehingga selalu sinkron.
class JadwalProvider extends ChangeNotifier {
  final JadwalService _service = JadwalService();

  List<Jadwal> _daftar = [];
  bool _loading = true;
  bool _memproses = false; // true saat proses hapus berjalan
  String? _pesanError;
  int _idPengguna = 0;

  List<Jadwal> get daftar => _daftar;
  bool get loading => _loading;
  bool get memproses => _memproses;
  String? get pesanError => _pesanError;
  int get total => _daftar.length;
  int get jumlahSelesai => _daftar.where((j) => j.selesai).length;

  /// READ: memuat jadwal milik pengguna dari server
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
      _pesanError = 'Data jadwal tidak dapat diproses.';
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

  /// CREATE: tambah jadwal, lalu muat ulang daftar. Mengembalikan pesan server.
  Future<String> tambah({
    required String mapel,
    required String jam,
    required String catatan,
  }) async {
    final pesan = await _service.tambah(
      _idPengguna,
      mapel: mapel,
      jam: jam,
      catatan: catatan,
    );
    await muat(_idPengguna);
    return pesan;
  }

  /// UPDATE: ubah isi jadwal, lalu muat ulang daftar
  Future<String> ubah({
    required int id,
    required String mapel,
    required String jam,
    required String catatan,
  }) async {
    final pesan = await _service.ubah(
      _idPengguna,
      id: id,
      mapel: mapel,
      jam: jam,
      catatan: catatan,
    );
    await muat(_idPengguna);
    return pesan;
  }

  /// UPDATE: ubah status selesai. Tampilan diperbarui lebih dulu,
  /// dikembalikan jika server gagal.
  Future<void> ubahStatus(Jadwal jadwal, bool selesai) async {
    final statusLama = jadwal.selesai;
    jadwal.selesai = selesai;
    notifyListeners();
    try {
      await _service.ubahStatus(_idPengguna, jadwal.id, selesai);
    } on ApiException {
      jadwal.selesai = statusLama;
      notifyListeners();
      rethrow;
    }
  }

  /// DELETE: hapus jadwal, lalu muat ulang daftar
  Future<String> hapus(Jadwal jadwal) async {
    _memproses = true;
    notifyListeners();
    try {
      final pesan = await _service.hapus(_idPengguna, jadwal.id);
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
