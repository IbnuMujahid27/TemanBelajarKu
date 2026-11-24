import 'package:flutter/material.dart';

/// Kunci global agar navigasi dan SnackBar bisa dipanggil dari mana saja
/// (termasuk dari luar widget, misalnya dari class service).
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();
