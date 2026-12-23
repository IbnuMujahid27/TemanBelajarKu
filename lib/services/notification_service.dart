import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static const String _channelId = 'high_importance_channel';
  static const String _channelName = 'Notifikasi Penting';
  static const String _channelDesc =
      'Channel untuk notifikasi realtime TemanBelajarKu';

  /// Inisialisasi layanan notifikasi (izin, channel, handler foreground)
  static Future<void> initialize() async {
    await _requestPermission();
    await _setupAndroidChannel();
    await _initLocalNotifications();
    _listenForeground();
  }

  static Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('Status izin notifikasi: ${settings.authorizationStatus}');
  }

  static Future<void> _setupAndroidChannel() async {
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDesc,
      importance: Importance.max,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static Future<void> _initLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _localNotifications.initialize(settings: initSettings);
  }

  /// Menampilkan notifikasi lokal saat pesan FCM masuk di foreground
  static void _listenForeground() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM Foreground: ${message.notification?.title}');
      final notification = message.notification;
      if (notification != null) {
        showLocalNotification(
          title: notification.title ?? 'Notifikasi',
          body: notification.body ?? '',
        );
      }
    });
  }

  static Future<void> showLocalNotification({
    required String title,
    required String body,
    int id = 0,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    await _localNotifications.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(android: androidDetails),
    );
  }

  static Future<String?> getToken() async {
    // getToken() masih digunakan di praktikum FCM dan kompatibel luas.
    // ignore: deprecated_member_use
    final token = await _messaging.getToken();
    debugPrint('FCM Token: $token');
    return token;
  }

  /// Daftarkan handler pesan background (dipanggil dari main sebelum runApp)
  static void registerBackgroundHandler(
    Future<void> Function(RemoteMessage) handler,
  ) {
    FirebaseMessaging.onBackgroundMessage(handler);
  }

  /// Ambil token FCM lalu kirim ke server (sekali per token/user).
  /// Gagal kirim ke server tidak melempar error agar login tetap lancar.
  static Future<void> syncTokenToServer(String userId) async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString('fcm_token');
      final savedUser = prefs.getString('fcm_token_user');

      if (savedToken == token && savedUser == userId) return;

      await ApiClient.post('register_token.php', {
        'user_id': userId,
        'fcm_token': token,
      });

      await prefs.setString('fcm_token', token);
      await prefs.setString('fcm_token_user', userId);
      debugPrint('FCM token terdaftar ke server untuk user $userId');
    } catch (e) {
      // Jangan gagalkan alur utama jika server token belum siap / offline
      debugPrint('Gagal sinkronisasi FCM token: $e');
    }
  }

  /// Hapus token lokal saat logout (opsional, agar user berikutnya tersinkron)
  static Future<void> clearSavedToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fcm_token');
    await prefs.remove('fcm_token_user');
  }
}
