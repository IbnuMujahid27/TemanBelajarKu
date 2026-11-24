import 'package:flutter/material.dart';
import '../models/tugas.dart';
import '../utils/format_tanggal.dart';
import '../utils/warna_app.dart';

class TugasItem extends StatelessWidget {
  final Tugas tugas;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onUbah;
  final VoidCallback onHapus;

  const TugasItem({
    super.key,
    required this.tugas,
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
        border: tugas.mendesak
            ? Border.all(color: WarnaApp.peringatan, width: 1.5)
            : null,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 14, right: 4, top: 4, bottom: 4),
        leading: CircleAvatar(
          backgroundColor: tugas.selesai ? WarnaApp.latar : WarnaApp.aksen,
          child: Icon(
            tugas.selesai ? Icons.check : Icons.edit_note,
            color: WarnaApp.teks,
          ),
        ),
        title: Text(
          tugas.judul,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: WarnaApp.teks,
            decoration: tugas.selesai ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tugas.mapel,
              style: const TextStyle(color: WarnaApp.teksPudar),
            ),
            Text(
              '${FormatTanggal.singkat(tugas.tenggat)} • ${tugas.labelTenggat}',
              style: TextStyle(
                color: tugas.mendesak
                    ? WarnaApp.peringatan
                    : WarnaApp.teksPudar,
                fontWeight:
                    tugas.mendesak ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: tugas.selesai,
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
