/// Model data pengguna yang login
class Pengguna {
  final int id;
  final String nama;
  final String username;

  const Pengguna({
    required this.id,
    required this.nama,
    required this.username,
  });

  /// Mengubah JSON dari API (login.php) menjadi objek Pengguna
  factory Pengguna.fromJson(Map<String, dynamic> json) {
    return Pengguna(
      id: json['id_pengguna'],
      nama: json['nama'],
      username: json['username'],
    );
  }
}
