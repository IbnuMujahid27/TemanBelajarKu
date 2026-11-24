import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../utils/dekorasi_input.dart';
import '../utils/kunci_global.dart';
import '../utils/notifikasi.dart';
import '../utils/sesi_pengguna.dart';
import '../utils/warna_app.dart';
import '../widgets/logo_aplikasi.dart';
import 'halaman_utama.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _loading = false;
  bool _sembunyikanPassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final pengguna = await _authService.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );
      await SesiPengguna().masuk(pengguna);
      Notifikasi.tampil('Selamat datang, ${pengguna.nama}!');
      navigatorKey.currentState!.pushReplacement(
        MaterialPageRoute(builder: (context) => const HalamanUtama()),
      );
    } on ApiException catch (e) {
      Notifikasi.tampil(e.message, gagal: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const LogoAplikasi(),
                  const SizedBox(height: 36),
                  TextFormField(
                    controller: _usernameController,
                    textInputAction: TextInputAction.next,
                    decoration: dekorasiInput('Username', Icons.person_outline),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Username tidak boleh kosong!';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _sembunyikanPassword,
                    onFieldSubmitted: (_) => _loading ? null : _masuk(),
                    decoration: dekorasiInput(
                      'Password',
                      Icons.lock_outline,
                      akhiran: IconButton(
                        onPressed: () {
                          setState(() {
                            _sembunyikanPassword = !_sembunyikanPassword;
                          });
                        },
                        icon: Icon(
                          _sembunyikanPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password tidak boleh kosong!';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _masuk,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: WarnaApp.utama,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _loading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Masuk', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
