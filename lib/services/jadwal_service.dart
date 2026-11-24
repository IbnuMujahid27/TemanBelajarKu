import '../models/jadwal.dart';
import 'api_client.dart';

class JadwalService {
  /// READ: ambil semua jadwal milik pengguna yang login
  Future<List<Jadwal>> ambilSemua(int idPengguna) async {
    final daftar = await ApiClient.ambilDaftar(
      'jadwal/read.php?id_pengguna=$idPengguna',
    );
    return daftar
        .map((item) => Jadwal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// CREATE: tambah jadwal baru. Mengembalikan pesan dari server.
  Future<String> tambah(int idPengguna, {
    required String mapel,
    required String jam,
    required String catatan,
  }) {
    return ApiClient.kirim('jadwal/create.php', {
      'id_pengguna': '$idPengguna',
      'mapel': mapel,
      'jam': jam,
      'catatan': catatan,
    });
  }

  /// UPDATE: ubah isi jadwal
  Future<String> ubah(int idPengguna, {
    required int id,
    required String mapel,
    required String jam,
    required String catatan,
  }) {
    return ApiClient.kirim('jadwal/edit.php', {
      'id_jadwal': '$id',
      'id_pengguna': '$idPengguna',
      'mapel': mapel,
      'jam': jam,
      'catatan': catatan,
    });
  }

  /// UPDATE: ubah status selesai (checkbox)
  Future<void> ubahStatus(int idPengguna, int idJadwal, bool selesai) async {
    await ApiClient.kirim('jadwal/status.php', {
      'id_jadwal': '$idJadwal',
      'id_pengguna': '$idPengguna',
      'selesai': selesai ? '1' : '0',
    });
  }

  /// DELETE: hapus jadwal
  Future<String> hapus(int idPengguna, int id) {
    return ApiClient.kirim('jadwal/delete.php', {
      'id_jadwal': '$id',
      'id_pengguna': '$idPengguna',
    });
  }
}
