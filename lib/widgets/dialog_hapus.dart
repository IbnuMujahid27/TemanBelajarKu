import 'package:flutter/material.dart';
import '../utils/warna_app.dart';

/// Dialog konfirmasi hapus. Mengembalikan true jika pengguna memilih Hapus.
Future<bool> tampilkanDialogHapus(
  BuildContext context, {
  required String nama,
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: const Text('Hapus data'),
      content: Text('Yakin ingin menghapus "$nama"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(
            'Hapus',
            style: TextStyle(color: WarnaApp.peringatan),
          ),
        ),
      ],
    ),
  );
  return hasil ?? false;
}
