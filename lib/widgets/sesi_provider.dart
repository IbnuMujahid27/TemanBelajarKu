import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pengguna.dart';

/// State global sesi login. Data pengguna disimpan di SharedPreferences
/// (tetap ada setelah aplikasi ditutup), lalu disalin ke memori agar
/// seluruh aplikasi bisa membacanya lewat Provider.
class SesiProvider extends ChangeNotifier {
  // Kunci (key) pada SharedPreferences
  static const String _kunciLogin = 'sudah_login';
  static const String _kunciId = 'id_pengguna';
  static const String _kunciNama = 'nama';
  static const String _kunciUsername = 'username';

  Pengguna? _pengguna;

  Pengguna? get pengguna => _pengguna;
  int get idPengguna => _pengguna?.id ?? 0;
  String get nama => _pengguna?.nama ?? '';
  bool get sudahLogin => _pengguna != null;

  /// Membaca data pengguna dari SharedPreferences.
  /// Mengembalikan null jika belum login atau data tidak lengkap.
  Future<Pengguna?> bacaTersimpan() async {
    final pref = await SharedPreferences.getInstance();

    final sudahLogin = pref.getBool(_kunciLogin) ?? false;
    final id = pref.getInt(_kunciId);
    final nama = pref.getString(_kunciNama);
    final username = pref.getString(_kunciUsername);

    // Hasil get* bisa null, jadi harus diperiksa dulu
    if (!sudahLogin || id == null || nama == null || username == null) {
      return null;
    }
    return Pengguna(id: id, nama: nama, username: username);
  }

  /// Dipanggil saat aplikasi dibuka: memuat sesi dari penyimpanan
  Future<void> muat() async {
    _pengguna = await bacaTersimpan();
    notifyListeners();
  }

  /// Dipanggil setelah login berhasil: simpan sesi
  Future<void> masuk(Pengguna dataPengguna) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setBool(_kunciLogin, true);
    await pref.setInt(_kunciId, dataPengguna.id);
    await pref.setString(_kunciNama, dataPengguna.nama);
    await pref.setString(_kunciUsername, dataPengguna.username);
    _pengguna = dataPengguna;
    notifyListeners();
  }

  /// Dipanggil saat logout: hapus semua data sesi
  Future<void> keluar() async {
    final pref = await SharedPreferences.getInstance();
    await pref.remove(_kunciLogin);
    await pref.remove(_kunciId);
    await pref.remove(_kunciNama);
    await pref.remove(_kunciUsername);
    _pengguna = null;
    notifyListeners();
  }
}
