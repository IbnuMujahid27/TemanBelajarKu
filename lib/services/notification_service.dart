import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/jadwal.dart';
import '../models/tugas.dart';
import '../utils/format_tanggal.dart';
import 'api_client.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static const String _channelId = 'high_importance_channel';
  static const String _channelName = 'Notifikasi Penting';
  static const String _channelDesc =
      'Channel untuk notifikasi realtime TemanBelajarKu';

  static const AndroidNotificationDetails _scheduledDetails =
      AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        showWhen: true,
      );

  static bool _zonaWaktuSiap = false;

  /// Inisialisasi layanan notifikasi (izin, channel, handler foreground)
  static Future<void> initialize() async {
    await _initZonaWaktu();
    await _requestPermission();
    await _setupAndroidChannel();
    await _initLocalNotifications();
    await _mintaIzinAlarmTepat();
    _listenForeground();
  }

  /// Menyiapkan database zona waktu dan menyetel lokasi lokal perangkat,
  /// supaya jadwal notifikasi dihitung dari jam dinding perangkat.
  static Future<void> _initZonaWaktu() async {
    if (_zonaWaktuSiap) return;
    tz.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('Gagal membaca zona waktu perangkat: $e');
    }
    _zonaWaktuSiap = true;
  }

  /// Meminta izin alarm tepat (Android 14+) agar notifikasi terjadwal
  /// muncul pada jam yang ditentukan, bukan tertunda mode hemat daya.
  static Future<void> _mintaIzinAlarmTepat() async {
    try {
      final android = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return;
      final sudahBoleh = await android.canScheduleExactNotifications() ?? false;
      if (!sudahBoleh) {
        await android.requestExactAlarmsPermission();
      }
    } catch (e) {
      debugPrint('Gagal meminta izin alarm tepat: $e');
    }
  }

  static Future<AndroidScheduleMode> _modeJadwal() async {
    try {
      final android = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final bolehTepat = await android?.canScheduleExactNotifications() ?? true;
      return bolehTepat
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
    } catch (_) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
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
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  static Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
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

  // ===========================================================================
  // Penjadwalan notifikasi lokal dari data jadwal dan tugas.
  // Jadwal belajar (kolom jam) diulang harian pada jam tersebut; tugas
  // diingatkan satu kali, 2 jam sebelum tenggat. Jadwal yang sudah selesai
  // dan tugas yang sudah selesai tidak dibuat pengingatnya.
  // ===========================================================================

  static int idNotifikasiJadwal(int idJadwal) => 100000 + idJadwal;
  static int idNotifikasiTugas(int idTugas) => 200000 + idTugas;
  static int idNotifikasiLewatTenggat(int idTugas) => 300000 + idTugas;

  /// Waktu pengingat tugas: tenggat di aplikasi hanya berupa tanggal
  /// (tanpa jam), jadi batas akhir dianggap akhir hari tenggat (23:59).
  /// Pengingat dipasang 2 jam sebelumnya, yaitu pukul 21:59 di hari tenggat.
  static DateTime waktuPengingatTugas(DateTime tenggat) {
    final batasAkhir = DateTime(
      tenggat.year,
      tenggat.month,
      tenggat.day,
      23,
      59,
    );
    return batasAkhir.subtract(const Duration(hours: 2));
  }

  /// Waktu pengingat "sudah lewat tenggat": tepat setelah hari tenggat
  /// berakhir, yaitu pukul 00:00 pada hari berikutnya.
  static DateTime waktuLewatTenggat(DateTime tenggat) {
    return DateTime(tenggat.year, tenggat.month, tenggat.day + 1);
  }

  /// Jadwalkan pengingat harian pada jam mulai jadwal. Bila jadwal sudah
  /// selesai, pengingatnya dibatalkan.
  static Future<void> jadwalkanJadwal(Jadwal jadwal) async {
    try {
      if (jadwal.selesai) {
        await batalkanJadwal(jadwal.id);
        return;
      }
      final jam = FormatTanggal.parseJam(jadwal.jam);
      if (jam == null) return;
      await _initZonaWaktu();
      final sekarang = tz.TZDateTime.now(tz.local);
      final dijadwalkan = tz.TZDateTime(
        tz.local,
        sekarang.year,
        sekarang.month,
        sekarang.day,
        jam.hour,
        jam.minute,
      );
      await _localNotifications.zonedSchedule(
        id: idNotifikasiJadwal(jadwal.id),
        title: 'Waktunya belajar ${jadwal.mapel}',
        body: jadwal.catatan.isNotEmpty
            ? jadwal.catatan
            : 'Pukul ${jadwal.jam}',
        scheduledDate: dijadwalkan,
        notificationDetails: const NotificationDetails(
          android: _scheduledDetails,
        ),
        androidScheduleMode: await _modeJadwal(),
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'jadwal:${jadwal.id}',
      );
    } catch (e) {
      debugPrint('Gagal menjadwalkan pengingat jadwal ${jadwal.id}: $e');
    }
  }

  static Future<void> batalkanJadwal(int idJadwal) async {
    try {
      await _localNotifications.cancel(id: idNotifikasiJadwal(idJadwal));
    } catch (e) {
      debugPrint('Gagal membatalkan pengingat jadwal $idJadwal: $e');
    }
  }

  static Future<void> jadwalkanSemuaJadwal(Iterable<Jadwal> daftar) async {
    for (final jadwal in daftar) {
      await jadwalkanJadwal(jadwal);
    }
  }

  /// Jadwalkan pengingat tugas: satu kali 2 jam sebelum tenggat, dan satu
  /// kali lagi tepat setelah tenggat lewat ("sudah lewat tenggat") bila
  /// tugas belum selesai. Tugas yang sudah selesai dibatalkan keduanya.
  /// Bila tenggat sudah lewat saat dipasang, pengingat lewat-tenggat
  /// dipasang untuk tengah malam berikutnya.
  static Future<void> jadwalkanTugas(Tugas tugas) async {
    try {
      if (tugas.selesai) {
        await batalkanTugas(tugas.id);
        return;
      }
      await _initZonaWaktu();
      final sekarang = tz.TZDateTime.now(tz.local);
      const details = NotificationDetails(android: _scheduledDetails);
      final mode = await _modeJadwal();

      // 1) Pengingat H-2 jam (hanya bila waktunya masih di masa depan)
      final waktuH2 = waktuPengingatTugas(tugas.tenggat);
      final jadwalH2 = tz.TZDateTime(
        tz.local,
        waktuH2.year,
        waktuH2.month,
        waktuH2.day,
        waktuH2.hour,
        waktuH2.minute,
      );
      if (jadwalH2.isAfter(sekarang)) {
        await _localNotifications.zonedSchedule(
          id: idNotifikasiTugas(tugas.id),
          title: 'Tenggat tugas dalam 2 jam',
          body: '${tugas.judul} \u00b7 ${tugas.mapel}',
          scheduledDate: jadwalH2,
          notificationDetails: details,
          androidScheduleMode: mode,
          payload: 'tugas:${tugas.id}',
        );
      } else {
        await _localNotifications.cancel(id: idNotifikasiTugas(tugas.id));
      }

      // 2) Pengingat sudah lewat tenggat (tepat setelah hari tenggat lewat;
      //    bila sudah lewat, pasang untuk tengah malam berikutnya)
      final waktuLewat = waktuLewatTenggat(tugas.tenggat);
      var jadwalLewat = tz.TZDateTime(
        tz.local,
        waktuLewat.year,
        waktuLewat.month,
        waktuLewat.day,
      );
      if (!jadwalLewat.isAfter(sekarang)) {
        jadwalLewat = tz.TZDateTime(
          tz.local,
          sekarang.year,
          sekarang.month,
          sekarang.day + 1,
        );
      }
      await _localNotifications.zonedSchedule(
        id: idNotifikasiLewatTenggat(tugas.id),
        title: 'Ups, tenggatnya sudah lewat!',
        body:
            'Tugas "${tugas.judul}" (${tugas.mapel}) sudah melewati tenggat. '
            'Tidak apa-apa, yuk kerjakan sekarang sebelum makin menumpuk!',
        scheduledDate: jadwalLewat,
        notificationDetails: details,
        androidScheduleMode: mode,
        payload: 'tugas-lewat:${tugas.id}',
      );
    } catch (e) {
      debugPrint('Gagal menjadwalkan pengingat tugas ${tugas.id}: $e');
    }
  }

  static Future<void> batalkanTugas(int idTugas) async {
    try {
      await _localNotifications.cancel(id: idNotifikasiTugas(idTugas));
      await _localNotifications.cancel(id: idNotifikasiLewatTenggat(idTugas));
    } catch (e) {
      debugPrint('Gagal membatalkan pengingat tugas $idTugas: $e');
    }
  }

  static Future<void> jadwalkanSemuaTugas(Iterable<Tugas> daftar) async {
    for (final tugas in daftar) {
      await jadwalkanTugas(tugas);
    }
  }

  /// Batalkan semua pengingat terjadwal (dipakai saat logout).
  static Future<void> batalkanSemuaPengingat() async {
    try {
      await _localNotifications.cancelAllPendingNotifications();
    } catch (e) {
      debugPrint('Gagal membatalkan pengingat terjadwal: $e');
    }
  }
}
