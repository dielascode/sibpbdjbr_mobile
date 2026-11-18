import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'buat_laporan.dart';
import 'data_laporan/data_laporan_screen.dart';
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

  void _onBottomNavigationTap(int index) {
    if (index == 2) {
      controller.showComingSoon('Halaman Akun');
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
                      controller.showComingSoon('Notifikasi');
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
                              onTap: () {
                                Get.to(
                                  () => const BuatLaporanScreen(),
                                  transition: Transition.rightToLeft,
                                  duration: const Duration(milliseconds: 300),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            SectionHeading(
                              title: 'Perlu ditindaklanjuti',
                              actionLabel: 'Lihat semua',
                              onAction: () {
                                controller.showComingSoon('Daftar Laporan');
                              },
                            ),
                            const SizedBox(height: 4),
                            if (reports.isEmpty)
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
                              ...reports
                                  .take(3)
                                  .map(
                                    (report) => IncidentListItem(
                                      report: report,
                                      onTap: () {
                                        controller.showComingSoon(
                                          'Detail ${report.id}',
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
