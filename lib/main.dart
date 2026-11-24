import 'package:flutter/material.dart';
import 'pages/splash_page.dart';
import 'utils/kunci_global.dart';
import 'utils/warna_app.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TemanBelajarKu',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: scaffoldMessengerKey,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: WarnaApp.utama),
        scaffoldBackgroundColor: WarnaApp.latar,
      ),
      // Halaman pertama memeriksa sesi login tersimpan
      home: const SplashPage(),
    );
  }
}
