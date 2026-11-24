import "package:flutter/material.dart";
import "../utils/warna_app.dart";
 
class KartuProgres extends StatelessWidget {
  final int selesai;
  final int total;
 
  const KartuProgres({super.key, required this.selesai, required this.total});
 
  @override
  Widget build(BuildContext context) {
    final double nilai = total == 0 ? 0 : selesai / total;
    final bool semuaSelesai = total > 0 && selesai == total;
 
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: WarnaApp.utama,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Belajar hari ini",
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            "$selesai dari $total kegiatan selesai",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: nilai,
              minHeight: 10,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(WarnaApp.aksen),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            semuaSelesai
                ? "Hebat! Semua kegiatan hari ini sudah selesai."
                : "Ayo lanjutkan, sedikit lagi selesai.",
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
 