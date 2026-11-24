import 'package:flutter/material.dart';
import '../models/jadwal.dart';
import '../utils/warna_app.dart';

class JadwalItem extends StatelessWidget {
  final Jadwal jadwal;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onUbah;
  final VoidCallback onHapus;

  const JadwalItem({
    super.key,
    required this.jadwal,
    required this.onChanged,
    required this.onUbah,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 14, right: 4, top: 4, bottom: 4),
        leading: CircleAvatar(
          backgroundColor: jadwal.selesai ? WarnaApp.latar : WarnaApp.aksen,
          child: Icon(
            jadwal.selesai ? Icons.check : Icons.menu_book,
            color: WarnaApp.teks,
          ),
        ),
        title: Text(
          jadwal.mapel,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: WarnaApp.teks,
            decoration: jadwal.selesai ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          jadwal.catatan.isEmpty ? jadwal.jam : '${jadwal.jam} • ${jadwal.catatan}',
          style: const TextStyle(color: WarnaApp.teksPudar),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: jadwal.selesai,
              activeColor: WarnaApp.utama,
              onChanged: onChanged,
            ),
            PopupMenuButton<String>(
              onSelected: (pilihan) {
                if (pilihan == 'ubah') {
                  onUbah();
                } else {
                  onHapus();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'ubah', child: Text('Ubah')),
                PopupMenuItem(value: 'hapus', child: Text('Hapus')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
