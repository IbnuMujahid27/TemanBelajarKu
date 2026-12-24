/// Konfigurasi alamat API. Cukup ubah IP di sini jika jaringan berganti.
class ApiConfig {
  // Ganti dengan IPv4 komputer Anda (hasil ipconfig).
  // Emulator Android: gunakan "10.0.2.2"
  static const String ip = "192.168.16.69";

  static const String baseUrl = "http://$ip/api_temanbelajarku";

  /// Server realtime Socket.IO (folder realtime-server di proyek).
  /// Berjalan di laptop yang sama dengan XAMPP, port berbeda.
  static const int portRealtime = 3000;
  static String get realtimeUrl => "http://$ip:$portRealtime";

  /// Contoh: ApiConfig.url("login.php") atau ApiConfig.url("jadwal/read.php")
  static Uri url(String path) => Uri.parse("$baseUrl/$path");
}
