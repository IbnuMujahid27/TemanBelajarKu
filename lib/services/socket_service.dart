import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as sio;

import '../utils/api_config.dart';
import 'notification_service.dart';

/// Satu kejadian perubahan data yang diterima dari perangkat lain se-akun.
class RealtimeEvent {
  final String entitas;
  final String jenis;
  final String judul;
  final String? pesan;

  const RealtimeEvent({
    required this.entitas,
    required this.jenis,
    this.judul = '',
    this.pesan,
  });

  factory RealtimeEvent.fromJson(Map<String, dynamic> json) {
    return RealtimeEvent(
      entitas: json['entitas']?.toString() ?? '',
      jenis: json['jenis']?.toString() ?? '',
      judul: json['judul']?.toString() ?? '',
      pesan: json['pesan']?.toString(),
    );
  }
}

/// Koneksi Socket.IO ke server realtime (folder realtime-server).
///
/// Server mengelompokkan socket per room akun (`user_<id_pengguna>`),
/// jadi event dari satu perangkat hanya sampai ke perangkat lain se-akun,
/// dan tidak pernah kembali ke perangkat pengirimnya sendiri.
/// Event yang diterima diteruskan ke [events] (halaman memuat ulang daftar
/// darinya) dan ditampilkan sebagai notifikasi lokal bila ada pesannya.
class SocketService {
  static sio.Socket? _socket;

  static final StreamController<RealtimeEvent> _controller =
      StreamController<RealtimeEvent>.broadcast();

  /// Semua event masuk dari perangkat lain se-akun.
  static Stream<RealtimeEvent> get events => _controller.stream;

  static bool get terhubung => _socket?.connected ?? false;

  /// Terhubung ke server realtime sebagai akun [idPengguna].
  /// Aman dipanggil berulang; koneksi lama ditutup dulu.
  static Future<void> connect(int idPengguna) async {
    if (idPengguna <= 0) return;
    disconnect();
    try {
      _socket = sio.io(
        ApiConfig.realtimeUrl,
        sio.OptionBuilder()
            .setTransports(['websocket'])
            .setAuth({'id_pengguna': idPengguna.toString()})
            .enableAutoConnect()
            .build(),
      );
      _socket!.onConnect(
        (_) => debugPrint('Socket realtime terhubung (akun $idPengguna)'),
      );
      _socket!.onDisconnect((_) => debugPrint('Socket realtime terputus'));
      _socket!.on('notifikasi', (data) {
        if (data is! Map) return;
        final event = RealtimeEvent.fromJson(Map<String, dynamic>.from(data));
        _controller.add(event);
        final pesan = event.pesan;
        if (pesan != null && pesan.isNotEmpty) {
          NotificationService.showLocalNotification(
            id: DateTime.now().millisecondsSinceEpoch & 0x7fffffff,
            title: 'TemanBelajarKu',
            body: pesan,
          );
        }
      });
      _socket!.connect();
    } catch (e) {
      debugPrint('Gagal terhubung ke server realtime: $e');
    }
  }

  /// Kirim kejadian perubahan data ke perangkat lain se-akun.
  /// Diam saja bila socket belum/belum terhubung (fitur lain tetap jalan).
  static void kirimEvent({
    required String entitas,
    required String jenis,
    String judul = '',
    String? pesan,
  }) {
    final socket = _socket;
    if (socket == null || !socket.connected) return;
    socket.emit('kirim_event', <String, dynamic>{
      'entitas': entitas,
      'jenis': jenis,
      'judul': judul,
      'pesan': ?pesan,
    });
  }

  static void disconnect() {
    try {
      _socket?.disconnect();
      _socket?.dispose();
    } catch (_) {
      // abaikan: socket memang sedang tidak aktif
    }
    _socket = null;
  }
}
