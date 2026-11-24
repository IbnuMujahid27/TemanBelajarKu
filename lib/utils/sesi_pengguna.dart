import 'package:shared_preferences/shared_preferences.dart';
import '../models/pengguna.dart';

/// Mengelola sesi login. Data disimpan ke SharedPreferences agar tetap ada
/// setelah aplikasi ditutup. Memakai pola Singleton (factory constructor).
class SesiPengguna {
  static final SesiPengguna _instance = SesiPengguna._internal();

  factory SesiPengguna() => _instance;

  SesiPengguna._internal();

  // Kunci (key) pada SharedPreferences
  static const String _kunciLogin = 'sudah_login';
  static const String _kunciId = 'id_pengguna';
  static const String _kunciNama = 'nama';
  static const String _kunciUsername = 'username';

  /// Salinan di memori agar mudah diakses tanpa await
  Pengguna? pengguna;

  int get idPengguna => pengguna?.id ?? 0;
  String get nama => pengguna?.nama ?? '';
  bool get sudahLogin => pengguna != null;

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
    pengguna = await bacaTersimpan();
  }

  /// Dipanggil setelah login berhasil: simpan sesi
  Future<void> masuk(Pengguna dataPengguna) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setBool(_kunciLogin, true);
    await pref.setInt(_kunciId, dataPengguna.id);
    await pref.setString(_kunciNama, dataPengguna.nama);
    await pref.setString(_kunciUsername, dataPengguna.username);
    pengguna = dataPengguna;
  }

  /// Dipanggil saat logout: hapus semua data sesi
  Future<void> keluar() async {
    final pref = await SharedPreferences.getInstance();
    await pref.remove(_kunciLogin);
    await pref.remove(_kunciId);
    await pref.remove(_kunciNama);
    await pref.remove(_kunciUsername);
    pengguna = null;
  }
}
