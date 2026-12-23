import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http; // WAJIB pakai alias

import 'models/pengguna.dart';
import 'services/api_client.dart'; // ApiException
import 'utils/api_config.dart';

/// AuthProvider khusus untuk fitur Google Sign-In (google_sign_in v7.x).
/// Alur: Google -> Firebase Auth -> backend PHP -> Pengguna.
class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  User? _user;
  User? get user => _user;

  bool _initialized = false;
  Future<void>? _initFuture;

  AuthProvider() {
    _auth.authStateChanges().listen((User? newUser) {
      _user = newUser;
      notifyListeners();
    });
    _initFuture = _initGoogleSignIn();
  }

  Future<void> _initGoogleSignIn() async {
    if (_initialized) return;
    _initialized = true;

    // WAJIB dipanggil sebelum authenticate() di google_sign_in v7.x
    await _googleSignIn.initialize();

    // Silent sign-in jika pengguna pernah login
    final lightweight = _googleSignIn.attemptLightweightAuthentication();
    if (lightweight != null) {
      try {
        await lightweight;
      } catch (_) {}
    }
  }

  /// Login dengan akun Google. Mengembalikan Pengguna untuk disimpan ke sesi.
  Future<Pengguna> signInWithGoogle() async {
    await _initFuture;

    try {
      // API v7: authenticate(), bukan signIn()
      final GoogleSignInAccount googleUser =
          await _googleSignIn.authenticate();

      // v7: hanya idToken yang tersedia (tidak ada accessToken)
      final String? idToken = googleUser.authentication.idToken;
      if (idToken == null) {
        throw ApiException('ID Token tidak ditemukan.');
      }

      // Validasi token ke Firebase
      final AuthCredential credential =
          GoogleAuthProvider.credential(idToken: idToken);
      await _auth.signInWithCredential(credential);

      // Kirim token ke backend PHP untuk disimpan ke database
      final response = await http.post(
        ApiConfig.url('google_login.php'),
        body: {'id_token': idToken},
      );

      if (response.statusCode != 200) {
        throw ApiException('Server bermasalah (${response.statusCode})');
      }

      final hasil = jsonDecode(response.body);
      if (hasil is Map && hasil['success'] == true) {
        return Pengguna.fromJson(hasil['data'] as Map<String, dynamic>);
      }

      throw ApiException(
        hasil is Map
            ? (hasil['message'] ?? 'Login Google gagal').toString()
            : 'Respon server tidak valid',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Login Google gagal: $e');
    }
  }

  /// Logout dari Google dan Firebase.
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
