import 'package:get/get.dart';

import '../features/public/screens/main_screen.dart';
import '../features/public/screens/home_screen.dart';
import '../features/public/screens/aplikasi_screen.dart';
import '../features/public/screens/berita_screen.dart';
import '../features/public/screens/berita_detail_screen.dart';
import '../features/public/screens/profil_screen.dart';
import '../features/public/screens/profil_detail_screen.dart';
import '../features/public/screens/notifikasi_screen.dart';
import '../features/pusdalop/screens/pusdalop_login_screen.dart';
import '../features/pusdalop/screens/pusdalop_dashboard_screen.dart';
<<<<<<< HEAD
import '../features/pusdalop/screens/riwayat_penanganan_screen.dart';
import '../features/pusdalop/screens/ekspor_laporan_screen.dart';
import '../features/pusdalop/screens/detail_dampak_screen.dart';
import '../features/pusdalop/screens/dokumentasi_screen.dart';
=======
import '../features/pusdalop/screens/buat_laporan.dart';
>>>>>>> b5733ead5e53903bec850f13f02c3b31065c4d92
import '../features/logistic/screens/logistic_login_screen.dart';

abstract class AppRoutes {
  static const root = '/';
  static const home = '/home';
  static const aplikasi = '/aplikasi';
  static const berita = '/berita';
  static const beritaDetail = '/berita/detail';
  static const profil = '/profil';
  static const profilDetail = '/profil-detail';
  static const notifikasi = '/notifikasi';
  static const pusdalopLogin = '/pusdalop/login';
  static const logisticLogin = '/logistic/login';
  static const pusdalopDashboard = '/pusdalop/dashboard';
<<<<<<< HEAD
  static const pusdalopRiwayat = '/pusdalop/riwayat';
  static const pusdalopEkspor = '/pusdalop/ekspor';
  static const pusdalopDampak = '/pusdalop/dampak';
  static const pusdalopDokumentasi = '/pusdalop/dokumentasi';
=======
  static const buatLaporan = '/pusdalop/buat-laporan';
>>>>>>> b5733ead5e53903bec850f13f02c3b31065c4d92
}

class AppPages {
  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.root,
      page: () => const MainScreen(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const MainScreen(),
    ),
    GetPage(
      name: AppRoutes.aplikasi,
      page: () => const AplikasiScreen(),
    ),
    GetPage(
      name: AppRoutes.berita,
      page: () => const BeritaScreen(),
    ),
    GetPage(
      name: AppRoutes.beritaDetail,
      page: () => const BeritaDetailScreen(),
    ),
    GetPage(
      name: AppRoutes.profil,
      page: () => const ProfilScreen(),
    ),
    GetPage(
      name: AppRoutes.profilDetail,
      page: () => const ProfilDetailScreen(),
    ),
    GetPage(
      name: AppRoutes.notifikasi,
      page: () => const NotifikasiScreen(),
    ),
    GetPage(
      name: AppRoutes.pusdalopLogin,
      page: () => const PusdalopLoginScreen(),
    ),
    GetPage(
      name: AppRoutes.logisticLogin,
      page: () => const LogisticLoginScreen(),
    ),
    GetPage(
      name: AppRoutes.pusdalopDashboard,
      page: () => const PusdalopsDashboardScreen(),
    ),
    GetPage(
      name: AppRoutes.buatLaporan,
      page: () => const BuatLaporanScreen(),
    ),
    GetPage(
      name: AppRoutes.pusdalopRiwayat,
      page: () => const RiwayatPenangananScreen(),
    ),
    GetPage(
      name: AppRoutes.pusdalopEkspor,
      page: () => const EksporLaporanScreen(),
    ),
    GetPage(
      name: AppRoutes.pusdalopDampak,
      page: () => const DetailDampakScreen(),
    ),
    GetPage(
      name: AppRoutes.pusdalopDokumentasi,
      page: () => const DokumentasiScreen(),
    ),
  ];
}
