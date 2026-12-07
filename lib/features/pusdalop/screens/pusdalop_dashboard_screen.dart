import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'buat_laporan.dart';
import 'data_laporan/data_laporan_screen.dart';
import 'detail_laporan/pusdalop_detail_screen.dart';
import 'notifikasi_pusdalop_screen.dart';
import '../models/data_laporan/laporan_item_model.dart';
import '../controllers/pusdalop_dashboard_controller.dart';
import '../widgets/pusdalops_dashboard_widgets.dart';

typedef PusdalopDashboardScreen = PusdalopsDashboardScreen;

class PusdalopsDashboardScreen extends StatefulWidget {
  const PusdalopsDashboardScreen({super.key});

  @override
  State<PusdalopsDashboardScreen> createState() =>
      _PusdalopsDashboardScreenState();
}

class _PusdalopsDashboardScreenState extends State<PusdalopsDashboardScreen> {
  late final PusdalopsDashboardController controller;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    controller = Get.put(PusdalopsDashboardController());
  }

  @override
  void dispose() {
    if (Get.isRegistered<PusdalopsDashboardController>()) {
      Get.delete<PusdalopsDashboardController>();
    }
    super.dispose();
  }

  void _showAccountDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFF12385F),
                  child: Icon(Icons.person, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Operator Pusdalops BPBD',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'pusdalops@bpbd.jemberkab.go.id',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 24),
                ListTile(
                  leading: const Icon(Icons.refresh, color: Color(0xFF12385F)),
                  title: const Text('Sinkronkan Data Laporan'),
                  onTap: () {
                    Navigator.pop(context);
                    controller.fetchReports();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text(
                    'Keluar dari Akun',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    controller.logout();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onBottomNavigationTap(int index) {
    if (index == 2) {
      _showAccountDialog();
      return;
    }

    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pusdalopsBackground,
      body: _currentIndex == 1
          ? const DataLaporanScreen()
          : SafeArea(
              child: Column(
                children: [
                  PusdalopsHeader(
                    onNotificationTap: () {
                      Get.to(() => const NotifikasiPusdalopScreen());
                    },
                  ),
                  Expanded(
                    child: Obx(() {
                      final reports = controller.filteredReports;

                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const PusdalopsHeroCard(),
                            const SizedBox(height: 12),
                            DashboardSearchField(
                              onChanged: controller.updateSearch,
                            ),
                            const SizedBox(height: 12),
                            DashboardStatisticRow(
                              activeReports: controller.activeReportCount,
                            ),
                            const SizedBox(height: 12),
                            const InformationCard(),
                            const SizedBox(height: 12),
                            EmergencyReportCard(
                              onTap: () async {
                                final created = await Get.to(
                                  () => const BuatLaporanScreen(),
                                  transition: Transition.rightToLeft,
                                  duration: const Duration(milliseconds: 300),
                                );
                                if (created == true) {
                                  controller.fetchReports();
                                }
                              },
                            ),
                            const SizedBox(height: 16),
                            SectionHeading(
                              title: 'Daftar Kejadian (${reports.length})',
                              actionLabel: 'Lihat semua',
                              onAction: () {
                                setState(() => _currentIndex = 1);
                              },
                            ),
                            const SizedBox(height: 4),
                            if (controller.isLoading.value && reports.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 22),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (reports.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 22),
                                child: Center(
                                  child: Text(
                                    'Laporan tidak ditemukan',
                                    style: TextStyle(
                                      color: pusdalopsMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              )
                            else
                              ...reports.map(
                                (report) => IncidentListItem(
                                  report: report,
                                  onTap: () {
                                    final subLoc = report.location.split(',');
                                    Get.to(
                                      () => PusdalopDetailScreen(
                                        report: LaporanItemModel(
                                          reportCode: report.id,
                                          disasterType: report.title,
                                          subdistrict: subLoc.length > 1
                                              ? subLoc[1].trim()
                                              : subLoc.first.trim(),
                                          village: subLoc.first.trim(),
                                          reportedTime: report.time,
                                          dayGroup: 'Hari ini',
                                          statusType: report.status
                                                  .toLowerCase()
                                                  .contains('selesai')
                                              ? LaporanStatusType.selesai
                                              : (report.status
                                                      .toLowerCase()
                                                      .contains('menuju')
                                                  ? LaporanStatusType.menuju
                                                  : (report.status
                                                          .toLowerCase()
                                                          .contains('tangan')
                                                      ? LaporanStatusType
                                                          .ditangani
                                                      : LaporanStatusType.baru)),
                                          icon: Icons.warning_amber_rounded,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            const SizedBox(height: 16),
                            const SectionHeading(title: 'Ringkasan 7 hari'),
                            const SizedBox(height: 8),
                            WeeklySummaryCard(
                              totalReports: controller.reports.length,
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: PusdalopsBottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onBottomNavigationTap,
      ),
    );
  }
}
