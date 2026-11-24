import '../models/pengguna.dart';
import 'api_client.dart';

class AuthService {
  /// Login ke API. Mengembalikan data Pengguna jika berhasil,
  /// atau melempar ApiException jika gagal.
  Future<Pengguna> login(String username, String password) async {
    final hasil = await ApiClient.post('login.php', {
      'username': username,
      'password': password,
    });

    if (hasil is Map && hasil['success'] == true) {
      return Pengguna.fromJson(hasil['data'] as Map<String, dynamic>);
    }

    throw ApiException(
      hasil is Map
          ? (hasil['message'] ?? 'Login gagal').toString()
          : 'Respon server tidak valid',
    );
  }
}
