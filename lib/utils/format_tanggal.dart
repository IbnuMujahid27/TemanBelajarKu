import 'package:flutter/material.dart' show TimeOfDay;

/// Pemformat tanggal dan jam berbahasa Indonesia (tanpa package tambahan)
class FormatTanggal {
  static const List<String> _hari = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
  ];

  static const List<String> _bulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static const List<String> _bulanSingkat = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  /// Contoh: Senin, 2 November 2026
  static String lengkap(DateTime tanggal) {
    return '${_hari[tanggal.weekday - 1]}, ${tanggal.day} '
        '${_bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  /// Contoh: 2 Nov 2026
  static String singkat(DateTime tanggal) {
    return '${tanggal.day} ${_bulanSingkat[tanggal.month - 1]} ${tanggal.year}';
  }

  /// Format yang diminta API/MySQL. Contoh: 2026-11-02
  static String untukApi(DateTime tanggal) {
    final bulan = tanggal.month.toString().padLeft(2, '0');
    final hari = tanggal.day.toString().padLeft(2, '0');
    return '${tanggal.year}-$bulan-$hari';
  }

  /// Contoh: 15:30
  static String jam(TimeOfDay waktu) {
    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }

  /// Mengubah teks "15:30" menjadi TimeOfDay (null jika format salah)
  static TimeOfDay? parseJam(String teks) {
    final bagian = teks.split(':');
    if (bagian.length != 2) return null;
    final jam = int.tryParse(bagian[0]);
    final menit = int.tryParse(bagian[1]);
    if (jam == null || menit == null) return null;
    return TimeOfDay(hour: jam, minute: menit);
  }
}
