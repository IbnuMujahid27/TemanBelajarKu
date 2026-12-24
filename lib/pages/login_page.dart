import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth_provider.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/socket_service.dart';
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
  bool _loadingGoogle = false;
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
      await NotificationService.syncTokenToServer(pengguna.id.toString());
      await SocketService.connect(pengguna.id);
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

  Future<void> _masukDenganGoogle() async {
    setState(() => _loadingGoogle = true);

    try {
      final pengguna = await context.read<AuthProvider>().signInWithGoogle();

      await SesiPengguna().masuk(pengguna);
      await NotificationService.syncTokenToServer(pengguna.id.toString());
      await SocketService.connect(pengguna.id);
      Notifikasi.tampil('Selamat datang, ${pengguna.nama}!');

      navigatorKey.currentState!.pushReplacement(
        MaterialPageRoute(builder: (context) => const HalamanUtama()),
      );
    } on ApiException catch (e) {
      Notifikasi.tampil(e.message, gagal: true);
    } finally {
      if (mounted) setState(() => _loadingGoogle = false);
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
                  const SizedBox(height: 20),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'atau',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: (_loading || _loadingGoogle)
                          ? null
                          : _masukDenganGoogle,
                      icon: _loadingGoogle
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.g_mobiledata, color: Colors.red),
                      label: Text(
                        _loadingGoogle ? 'Memproses...' : 'Login dengan Google',
                        style: const TextStyle(fontSize: 16),
                      ),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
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
