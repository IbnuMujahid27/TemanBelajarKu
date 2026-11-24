import "package:flutter/material.dart";
import "../utils/warna_app.dart";
 
class RingkasanTugas extends StatelessWidget {
  final int selesai;
  final int belum;
 
  const RingkasanTugas({super.key, required this.selesai, required this.belum});
 
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _KotakAngka(
            angka: belum,
            label: "Belum selesai",
            warnaLatar: WarnaApp.aksen,
            warnaTeks: WarnaApp.teks,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _KotakAngka(
            angka: selesai,
            label: "Selesai",
            warnaLatar: WarnaApp.utama,
            warnaTeks: Colors.white,
          ),
        ),
      ],
    );
  }
}
 
class _KotakAngka extends StatelessWidget {
  final int angka;
  final String label;
  final Color warnaLatar;
  final Color warnaTeks;
 
  const _KotakAngka({
    required this.angka,
    required this.label,
    required this.warnaLatar,
    required this.warnaTeks,
  });
 
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$angka",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: warnaTeks,
            ),
          ),
          Text(label, style: TextStyle(fontSize: 14, color: warnaTeks)),
        ],
      ),
    );
  }
}
 