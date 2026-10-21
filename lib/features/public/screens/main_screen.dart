import 'package:flutter/material.dart';
import 'package:sibpbdjbr_mobile/features/public/screens/aplikasi_screen.dart';

import 'home_screen.dart';
import 'aplikasi_screen.dart';
import 'berita_screen.dart';
import 'profil_screen.dart';
import '../../../core/widgets/app_bottom_nav.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    AplikasiScreen(),
    BeritaScreen(),
    ProfilScreen(),
  ];

  void _changePage(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),

      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: _changePage,
      ),
    );
  }
}


// ============================================================
// SEMENTARA UNTUK HALAMAN APLIKASI
// ============================================================

class _AplikasiPlaceholder extends StatelessWidget {
  const _AplikasiPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF7F9FC),
      body: SafeArea(
        child: Center(
          child: Text(
            'Aplikasi BPBD',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}


// ============================================================
// SEMENTARA UNTUK HALAMAN PROFIL
// ============================================================

class _ProfilPlaceholder extends StatelessWidget {
  const _ProfilPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF7F9FC),
      body: SafeArea(
        child: Center(
          child: Text(
            'Profil',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}