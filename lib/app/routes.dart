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
import '../features/pusdalop/screens/riwayat_penanganan_screen.dart';
import '../features/pusdalop/screens/ekspor_laporan_screen.dart';
import '../features/pusdalop/screens/detail_dampak_screen.dart';
import '../features/pusdalop/screens/dokumentasi_screen.dart';
import '../features/pusdalop/screens/buat_laporan.dart';
import '../features/logistic/screens/logistic_login_screen.dart';
import '../features/prabencana/prabencana_routes.dart';
import '../features/prabencana/screens/login_screen.dart';
import '../features/prabencana/screens/dashboard_screen.dart';
import '../features/prabencana/screens/portal_screen.dart';
import '../features/prabencana/screens/detail_screen.dart';
import '../features/prabencana/screens/form_screen.dart';
import '../features/prabencana/screens/agenda_screen.dart';
import '../features/prabencana/screens/history_screen.dart';
import '../features/prabencana/screens/activity_detail_screen.dart';
import '../features/prabencana/screens/activity_program_selector_screen.dart';
import '../features/prabencana/screens/notification_screen.dart';
import '../features/prabencana/screens/account_screen.dart';
import '../features/trc/models/trc_models.dart';
import '../features/trc/screens/trc_login_screen.dart';
import '../features/trc/screens/trc_dashboard_screen.dart';
import '../features/trc/screens/trc_task_screens.dart';
import '../features/trc/screens/trc_report_screens.dart';
import '../features/trc/screens/trc_history_screens.dart';
import '../features/trc/screens/trc_profile_screens.dart';
import '../features/prabencana/bindings/prabencana_binding.dart';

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
  static const pusdalopRiwayat = '/pusdalop/riwayat';
  static const pusdalopEkspor = '/pusdalop/ekspor';
  static const pusdalopDampak = '/pusdalop/dampak';
  static const pusdalopDokumentasi = '/pusdalop/dokumentasi';
  static const buatLaporan = '/pusdalop/buat-laporan';
  static const prabencanaLogin = PrabencanaRoutes.login;
  static const prabencanaDashboard = PrabencanaRoutes.dashboard;
  static const prabencanaPortal = PrabencanaRoutes.portal;
  static const prabencanaDetail = PrabencanaRoutes.detail;
  static const prabencanaForm = PrabencanaRoutes.form;
  static const prabencanaAgenda = PrabencanaRoutes.agenda;
  static const prabencanaHistory = PrabencanaRoutes.history;
  static const prabencanaActivity = PrabencanaRoutes.activity;
  static const prabencanaNotifications = PrabencanaRoutes.notifications;
  static const prabencanaAccount = PrabencanaRoutes.account;
  static const trcLogin = TrcRoutes.login;
  static const trcDashboard = TrcRoutes.dashboard;
  static const trcDetail = TrcRoutes.detail;
  static const trcCoordinates = TrcRoutes.coordinates;
  static const trcImpact = TrcRoutes.impact;
  static const trcInitialCondition = TrcRoutes.initialCondition;
  static const trcNeeds = TrcRoutes.needs;
  static const trcActive = TrcRoutes.active;
  static const trcUpdate = TrcRoutes.update;
  static const trcRequest = TrcRoutes.request;
  static const trcFinalReport = TrcRoutes.finalReport;
  static const trcHistory = TrcRoutes.history;
  static const trcHistoryDetail = TrcRoutes.historyDetail;
  static const trcNotifications = TrcRoutes.notifications;
  static const trcAccount = TrcRoutes.account;
  static const trcAccountSub = TrcRoutes.accountSub;
}

class AppPages {
  static final pages = <GetPage>[
    GetPage(name: AppRoutes.root, page: () => const MainScreen()),
    GetPage(name: AppRoutes.home, page: () => const MainScreen()),
    GetPage(name: AppRoutes.aplikasi, page: () => const AplikasiScreen()),
    GetPage(name: AppRoutes.berita, page: () => const BeritaScreen()),
    GetPage(
      name: AppRoutes.beritaDetail,
      page: () => const BeritaDetailScreen(),
    ),
    GetPage(name: AppRoutes.profil, page: () => const ProfilScreen()),
    GetPage(
      name: AppRoutes.profilDetail,
      page: () => const ProfilDetailScreen(),
    ),
    GetPage(name: AppRoutes.notifikasi, page: () => const NotifikasiScreen()),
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
    GetPage(name: AppRoutes.buatLaporan, page: () => const BuatLaporanScreen()),
    GetPage(
      name: AppRoutes.prabencanaLogin,
      page: () => const PrabencanaLoginScreen(),
    ),
    GetPage(
      name: AppRoutes.prabencanaDashboard,
      page: () => const PrabencanaDashboardScreen(),
    ),
    GetPage(
      name: AppRoutes.prabencanaPortal,
      page: () => const PrabencanaPortalScreen(),
    ),
    GetPage(
      name: AppRoutes.prabencanaDetail,
      page: () {
        final args = Get.arguments;
        final map = args is Map ? args : <String, dynamic>{};
        return PrabencanaDetailScreen(
          program: map['program']?.toString() ?? 'DESTANA',
          id: int.tryParse('${map['id'] ?? -1}') ?? -1,
        );
      },
    ),
    GetPage(
      name: AppRoutes.prabencanaForm,
      page: () {
        final args = Get.arguments;
        final map = args is Map ? args : <String, dynamic>{};
        return PrabencanaFormScreen(
          program: map['program']?.toString() ?? 'DESTANA',
          refId: int.tryParse('${map['refId']}'),
        );
      },
    ),
    GetPage(
      name: AppRoutes.prabencanaAgenda,
      page: () => const PrabencanaAgendaScreen(),
    ),
    GetPage(
      name: AppRoutes.prabencanaHistory,
      page: () => const PrabencanaHistoryScreen(),
    ),
    GetPage(
      name: AppRoutes.prabencanaActivity,
      page: () {
        final args = Get.arguments;
        final map = args is Map ? args : <String, dynamic>{};
        return PrabencanaActivityDetailScreen(
          id: int.tryParse('${map['id'] ?? -1}') ?? -1,
        );
      },
    ),
    GetPage(
      name: AppRoutes.prabencanaNotifications,
      page: () => const PrabencanaNotificationsScreen(),
    ),
    GetPage(
      name: AppRoutes.prabencanaAccount,
      page: () => const PrabencanaAccountScreen(),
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

    GetPage(
      name: AppRoutes.prabencanaLogin,
      page: () => const PrabencanaLoginScreen(),
      binding: PrabencanaBinding(),
    ),
    GetPage(
      name: AppRoutes.prabencanaDashboard,
      page: () => const PrabencanaDashboardScreen(),
      binding: PrabencanaBinding(),
    ),
    GetPage(
      name: AppRoutes.prabencanaPortal,
      page: () => const PrabencanaPortalScreen(),
      binding: PrabencanaBinding(),
    ),
    GetPage(
      name: AppRoutes.prabencanaDetail,
      binding: PrabencanaBinding(),
      page: () {
        final args = Get.arguments;
        final map = args is Map ? args : <String, dynamic>{};
        return PrabencanaDetailScreen(
          program: map['program']?.toString() ?? 'DESTANA',
          id: int.tryParse('${map['id'] ?? -1}') ?? -1,
        );
      },
    ),
    GetPage(
      name: AppRoutes.prabencanaForm,
      binding: PrabencanaBinding(),
      page: () {
        final args = Get.arguments;
        final map = args is Map ? args : <String, dynamic>{};
        return PrabencanaFormScreen(
          program: map['program']?.toString() ?? 'DESTANA',
          refId: int.tryParse('${map['refId']}'),
        );
      },
    ),
    GetPage(
      name: AppRoutes.prabencanaAgenda,
      page: () => const PrabencanaAgendaScreen(),
      binding: PrabencanaBinding(),
    ),
    GetPage(
      name: AppRoutes.prabencanaHistory,
      page: () => const PrabencanaHistoryScreen(),
      binding: PrabencanaBinding(),
    ),
    GetPage(
      name: AppRoutes.prabencanaActivity,
      binding: PrabencanaBinding(),
      page: () {
        final args = Get.arguments;
        final map = args is Map ? args : <String, dynamic>{};
        return PrabencanaActivityDetailScreen(
          id: int.tryParse('${map['id'] ?? -1}') ?? -1,
        );
      },
    ),
    GetPage(
      name: AppRoutes.prabencanaNotifications,
      page: () => const PrabencanaNotificationsScreen(),
      binding: PrabencanaBinding(),
    ),
    GetPage(
      name: AppRoutes.prabencanaAccount,
      page: () => const PrabencanaAccountScreen(),
      binding: PrabencanaBinding(),
    ),

    GetPage(name: AppRoutes.trcLogin, page: () => const TrcLoginScreen()),
    GetPage(
      name: AppRoutes.trcDashboard,
      page: () => const TrcDashboardScreen(),
    ),
    GetPage(name: AppRoutes.trcDetail, page: () => const TrcDetailScreen()),
    GetPage(
      name: AppRoutes.trcCoordinates,
      page: () => const TrcCoordinatesScreen(),
    ),
    GetPage(name: AppRoutes.trcImpact, page: () => const TrcImpactScreen()),
    GetPage(
      name: AppRoutes.trcInitialCondition,
      page: () => const TrcInitialConditionScreen(),
    ),
    GetPage(name: AppRoutes.trcNeeds, page: () => const TrcNeedsScreen()),
    GetPage(name: AppRoutes.trcActive, page: () => const TrcActiveTaskScreen()),
    GetPage(name: AppRoutes.trcUpdate, page: () => const TrcUpdateScreen()),
    GetPage(name: AppRoutes.trcRequest, page: () => const TrcRequestScreen()),
    GetPage(
      name: AppRoutes.trcFinalReport,
      page: () => const TrcFinalReportScreen(),
    ),
    GetPage(name: AppRoutes.trcHistory, page: () => const TrcHistoryScreen()),
    GetPage(
      name: AppRoutes.trcHistoryDetail,
      page: () => const TrcHistoryDetailScreen(),
    ),
    GetPage(
      name: AppRoutes.trcNotifications,
      page: () => const TrcNotificationsScreen(),
    ),
    GetPage(name: AppRoutes.trcAccount, page: () => const TrcAccountScreen()),
    GetPage(
      name: AppRoutes.trcAccountSub,
      page: () => const TrcAccountSubScreen(),
    ),
  ];
}
