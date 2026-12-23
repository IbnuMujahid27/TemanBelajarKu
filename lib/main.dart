import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_provider.dart';
import 'firebase_options.dart';
import 'pages/splash_page.dart';
import 'services/notification_service.dart';
import 'utils/kunci_global.dart';
import 'utils/warna_app.dart';

// Handler notifikasi saat aplikasi berada di background / terminated
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint('Notifikasi diterima di background: ${message.messageId}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Daftarkan background handler FCM sebelum runApp
  NotificationService.registerBackgroundHandler(
    _firebaseMessagingBackgroundHandler,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: const MyApp(),
    ),
  );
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
