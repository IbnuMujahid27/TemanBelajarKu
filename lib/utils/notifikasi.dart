import 'package:flutter/material.dart';
import 'kunci_global.dart';
import 'warna_app.dart';

/// Penampil SnackBar seragam untuk seluruh aplikasi
class Notifikasi {
  static void tampil(String pesan, {bool gagal = false}) {
    scaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          behavior: SnackBarBehavior.floating,
          backgroundColor: gagal ? WarnaApp.peringatan : WarnaApp.utama,
        ),
      );
  }
}
