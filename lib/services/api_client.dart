import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../utils/api_config.dart';

/// Exception khusus untuk kesalahan yang berkaitan dengan API
class ApiException implements Exception {
  final String message;

  ApiException(this.message);

  @override
  String toString() => message;
}

/// Satu pintu untuk semua permintaan HTTP ke API PHP
class ApiClient {
  static final Logger _logger = Logger();
  static const Duration _batasWaktu = Duration(seconds: 10);

  /// GET: mengembalikan hasil jsonDecode
  static Future<dynamic> get(String path) async {
    try {
      final respon = await http.get(ApiConfig.url(path)).timeout(_batasWaktu);
      return _proses(respon);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _ubahError(e);
    }
  }

  /// POST (form): mengembalikan hasil jsonDecode
  static Future<dynamic> post(String path, Map<String, String> body) async {
    try {
      final respon =
          await http.post(ApiConfig.url(path), body: body).timeout(_batasWaktu);
      return _proses(respon);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _ubahError(e);
    }
  }

  /// GET khusus endpoint yang mengembalikan daftar (read.php)
  static Future<List<dynamic>> ambilDaftar(String path) async {
    final hasil = await get(path);
    if (hasil is List) return hasil;
    if (hasil is Map && hasil['message'] != null) {
      throw ApiException(hasil['message'].toString());
    }
    throw ApiException('Format respon server tidak sesuai');
  }

  /// POST khusus endpoint {success, message}. Mengembalikan pesan sukses,
  /// atau melempar ApiException jika success bernilai false.
  static Future<String> kirim(String path, Map<String, String> body) async {
    final hasil = await post(path, body);
    if (hasil is Map && hasil['success'] == true) {
      return (hasil['message'] ?? 'Berhasil').toString();
    }
    throw ApiException(
      hasil is Map
          ? (hasil['message'] ?? 'Permintaan gagal').toString()
          : 'Respon server tidak valid',
    );
  }

  static dynamic _proses(http.Response respon) {
    if (respon.statusCode != 200) {
      throw ApiException('Server bermasalah (kode ${respon.statusCode})');
    }
    try {
      return jsonDecode(respon.body);
    } on FormatException {
      _logger.e('Respon bukan JSON: ${respon.body}');
      throw ApiException('Respon server tidak valid');
    }
  }

  static ApiException _ubahError(Object e) {
    _logger.e('Kesalahan jaringan: $e');
    if (e is TimeoutException) {
      return ApiException(
        'Server tidak merespons. Periksa jaringan dan alamat IP.',
      );
    }
    return ApiException(
      'Tidak dapat terhubung ke server. Pastikan XAMPP menyala dan '
      'perangkat berada di jaringan yang sama.',
    );
  }
}
