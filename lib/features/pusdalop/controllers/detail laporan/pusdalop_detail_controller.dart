import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/data_laporan/laporan_item_model.dart';
import '../../models/detail laporan/pusdalop_detail_model.dart';
import '../../models/pusdalop_models.dart';
import '../../screens/detail_dampak_screen.dart' as dampak_lain;
import '../../screens/detail_kejadian/detail_kejadian_screen.dart';
import '../../screens/detail_dampak/detail_dampak_screen.dart';
import '../../screens/dampak_rumah/dampak_penduduk_screen.dart';
import '../../screens/dokumentasi_screen.dart';
import '../../screens/riwayat_penanganan_screen.dart';

class PusdalopDetailController extends ChangeNotifier {
  late PusdalopDetailModel _detail;
  PusdalopDetailModel get detail => _detail;

  PusdalopDetailController({LaporanItemModel? initialReport}) {
    _loadDetail(initialReport);
  }

  void _loadDetail(LaporanItemModel? report) {
    _detail = PusdalopDetailModel(
      reportCode: report?.reportCode ?? 'LP-260930-018',
      statusLabel: report?.detailHeroStatusText ?? 'DALAM PENANGANAN',
      reportedTime: report?.reportedTime ?? '08:35 WIB',
      disasterType: report?.disasterType ?? 'Banjir',
      locationText: report != null
          ? '${report.village}, Kec. ${report.subdistrict}'
          : 'Desa Yosorati, Kec. Sumberbaru',
      infoMenus: const [
        IncidentInfoMenuModel(
          id: 'detail_kejadian',
          title: 'Detail Kejadian',
          subtitle: 'Rincian kejadian yang dilaporkan',
          icon: Icons.access_time_rounded,
        ),
        IncidentInfoMenuModel(
          id: 'dampak_rumah',
          title: 'Dampak Rumah dan Infrastruktur',
          subtitle: '86 KK • 312 jiwa • 18 mengungsi',
          icon: Icons.groups_outlined,
        ),
        IncidentInfoMenuModel(
          id: 'dampak_penduduk',
          title: 'Dampak Penduduk dan Korban',
          subtitle: '86 KK • 312 jiwa • 18 mengungsi',
          icon: Icons.groups_outlined,
        ),
        IncidentInfoMenuModel(
          id: 'dampak_lain',
          title: 'Dampak Lain',
          subtitle: '86 KK • 312 jiwa • 18 mengungsi',
          icon: Icons.groups_outlined,
        ),
        IncidentInfoMenuModel(
          id: 'dokumentasi',
          title: 'Dokumentasi Kejadian',
          subtitle: '86 KK • 312 jiwa • 18 mengungsi',
          icon: Icons.groups_outlined,
        ),
      ],
      responseTeam: const ResponseTeamModel(
        badgeLabel: 'UNIT RESMI DIKERAHKAN',
        deploymentStatus: 'Menuju\nTKP',
        teamName: 'TRC Regu 2 - BPBD\nJember',
        commanderName: 'Agus Hermawan, S.Sos',
        commanderPhone: '081234567890',
        personnelSummary: '7 Anggota Rescue',
        fleetSummary: '1 Truk + Rubber Boat',
      ),
    );
  }

  void onMenuTap(BuildContext context, IncidentInfoMenuModel menu) {
    if (menu.id == 'detail_kejadian') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const DetailKejadianScreen()),
      );
    } else if (menu.id == 'dampak_rumah') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const DetailDampakScreen()),
      );
    } else if (menu.id == 'dampak_penduduk') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DampakPendudukScreen(
            laporanId: _currentLaporanRef.id.toString(),
          ),
        ),
      );
    } else if (menu.id == 'dampak_lain') {
      Get.to(
        () => const dampak_lain.DetailDampakScreen(),
        arguments: _currentLaporanRef,
      );
    } else if (menu.id == 'dokumentasi') {
      Get.to(() => const DokumentasiScreen(), arguments: _currentLaporanRef);
    }
  }

  LaporanRef get _currentLaporanRef =>
      LaporanRef(id: _detail.reportCode, kategori: _detail.disasterType);

  void onChangeTeamTap(BuildContext context) {
    debugPrint('Buka modal/halaman Ubah Tim Penanganan');
  }

  Future<void> onCallCommanderTap() async {
    final phone = _detail.responseTeam.commanderPhone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void onHistoryTap(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RiwayatPenangananScreen(laporan: _currentLaporanRef),
      ),
    );
  }

  Future<void> onMapTap() async {
    final query = Uri.encodeComponent('${_detail.locationText}, Jember');
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
