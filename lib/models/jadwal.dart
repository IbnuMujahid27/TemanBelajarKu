/// Model data satu kegiatan belajar
class Jadwal {
  final int id;
  final String mapel;
  final String jam;
  final String catatan;
  bool selesai;

  Jadwal({
    required this.id,
    required this.mapel,
    required this.jam,
    required this.catatan,
    this.selesai = false,
  });

  /// Mengubah JSON dari API (jadwal/read.php) menjadi objek Jadwal
  factory Jadwal.fromJson(Map<String, dynamic> json) {
    return Jadwal(
      id: json['id_jadwal'],
      mapel: json['mapel'],
      jam: json['jam'],
      catatan: json['catatan'] ?? '',
      selesai: json['selesai'] == true,
    );
  }
}
