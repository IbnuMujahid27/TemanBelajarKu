import 'package:flutter/material.dart';

import '../utils/warna_app.dart';
import 'beranda_page.dart';
import 'profil_page.dart';
import 'tugas_page.dart';

/// Kerangka utama aplikasi: menampung navigasi tab bawah
class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int _tabAktif = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack menjaga state tiap layar saat berpindah tab
      body: IndexedStack(
        index: _tabAktif,
        children: [
          // Avatar profil di kanan atas Beranda -> pindah ke tab Profil (indeks 2)
          BerandaPage(onProfil: () => setState(() => _tabAktif = 2)),
          const TugasPage(),
          const ProfilPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabAktif,
        indicatorColor: WarnaApp.aksen,
        onDestinationSelected: (index) {
          setState(() {
            _tabAktif = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'Jadwal',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Tugas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
