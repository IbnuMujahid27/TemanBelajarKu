import '../models/tugas.dart';
import '../utils/format_tanggal.dart';
import 'api_client.dart';

class TugasService {
  /// READ: ambil semua tugas milik pengguna yang login
  Future<List<Tugas>> ambilSemua(int idPengguna) async {
    final daftar = await ApiClient.ambilDaftar(
      'tugas/read.php?id_pengguna=$idPengguna',
    );
    return daftar
        .map((item) => Tugas.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// CREATE: tambah tugas baru. Mengembalikan pesan dari server.
  Future<String> tambah(int idPengguna, {
    required String judul,
    required String mapel,
    required DateTime tenggat,
  }) {
    return ApiClient.kirim('tugas/create.php', {
      'id_pengguna': '$idPengguna',
      'judul': judul,
      'mapel': mapel,
      'tenggat': FormatTanggal.untukApi(tenggat),
    });
  }

  /// UPDATE: ubah isi tugas
  Future<String> ubah(int idPengguna, {
    required int id,
    required String judul,
    required String mapel,
    required DateTime tenggat,
  }) {
    return ApiClient.kirim('tugas/edit.php', {
      'id_tugas': '$id',
      'id_pengguna': '$idPengguna',
      'judul': judul,
      'mapel': mapel,
      'tenggat': FormatTanggal.untukApi(tenggat),
    });
  }

  /// UPDATE: ubah status selesai (checkbox)
  Future<void> ubahStatus(int idPengguna, int idTugas, bool selesai) async {
    await ApiClient.kirim('tugas/status.php', {
      'id_tugas': '$idTugas',
      'id_pengguna': '$idPengguna',
      'selesai': selesai ? '1' : '0',
    });
  }

  /// DELETE: hapus tugas
  Future<String> hapus(int idPengguna, int id) {
    return ApiClient.kirim('tugas/delete.php', {
      'id_tugas': '$id',
      'id_pengguna': '$idPengguna',
    });
  }
}
