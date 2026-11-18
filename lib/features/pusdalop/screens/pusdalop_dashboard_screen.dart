import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes.dart';
import 'buat_laporan.dart';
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
    if (index == 0) return;

    final feature = index == 1 ? 'Halaman Data Laporan' : 'Halaman Akun';
    controller.showComingSoon(feature);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pusdalopsBackground,
      body: SafeArea(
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

                      DashboardSearchField(onChanged: controller.updateSearch),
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
        currentIndex: 0,
        onTap: _onBottomNavigationTap,
      ),
    );
  }
}
