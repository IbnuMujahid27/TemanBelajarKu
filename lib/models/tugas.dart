/// Model data satu tugas sekolah
class Tugas {
  final int id;
  final String judul;
  final String mapel;
  final DateTime tenggat;
  bool selesai;

  Tugas({
    required this.id,
    required this.judul,
    required this.mapel,
    required this.tenggat,
    this.selesai = false,
  });

  /// Mengubah JSON dari API (tugas/read.php) menjadi objek Tugas
  factory Tugas.fromJson(Map<String, dynamic> json) {
    return Tugas(
      id: json['id_tugas'],
      judul: json['judul'],
      mapel: json['mapel'],
      tenggat: DateTime.parse(json['tenggat']),
      selesai: json['selesai'] == true,
    );
  }

  /// Selisih hari antara hari ini dan tenggat (negatif = terlambat)
  int get sisaHari {
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    final hariTenggat = DateTime(tenggat.year, tenggat.month, tenggat.day);
    return hariTenggat.difference(hariIni).inDays;
  }

  /// Tugas belum selesai dan tenggatnya hari ini, besok, atau sudah lewat
  bool get mendesak => !selesai && sisaHari <= 1;

  String get labelTenggat {
    if (sisaHari < 0) return 'Terlambat ${-sisaHari} hari';
    if (sisaHari == 0) return 'Tenggat hari ini';
    if (sisaHari == 1) return 'Tenggat besok';
    return 'Tenggat $sisaHari hari lagi';
  }
}
