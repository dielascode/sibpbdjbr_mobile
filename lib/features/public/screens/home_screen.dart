import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/public_controller.dart';
import '../widgets/home_header.dart';
import '../widgets/disaster_banner.dart';
import '../widgets/new_section.dart';
import '../widgets/recent_disaster.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final horizontalPadding = screenWidth < 360 ? 14.0 : 18.0;

    final controller = Get.isRegistered<PublicController>()
        ? Get.find<PublicController>()
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            if (controller != null) {
              await controller.refreshHome();
            }
          },
          color: const Color(0xFFFF7900),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 12,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HomeHeader(),

                      const SizedBox(height: 14),

                      const DisasterBanner(),

                      const SizedBox(height: 16),

                      _buildSituationTitle(context),

                      const SizedBox(height: 10),

                      _buildSituationGrid(context, controller),

                      const SizedBox(height: 16),

                      const RecentDisasterCard(),

                      const SizedBox(height: 20),

                      const NewsSection(),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSituationTitle(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Situasi terkini Jember',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF24344D),
          ),
        ),
        GestureDetector(
          onTap: () {
            // Bisa diarahkan ke peta atau informasi bencana
          },
          child: const Text(
            '30 hari terakhir',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFFFF7900),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSituationGrid(BuildContext context, PublicController? controller) {
    if (controller == null) {
      return GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.15,
        children: const [
          _SituationCard(
            value: '0',
            label: 'Laporan diverifikasi',
            icon: Icons.warning_rounded,
            iconColor: Color(0xFFE75C55),
          ),
          _SituationCard(
            value: '0',
            label: 'Wilayah terdampak',
            icon: Icons.location_on_rounded,
            iconColor: Color(0xFFFFA000),
          ),
          _SituationCard(
            value: '0',
            label: 'Dalam penanganan',
            icon: Icons.verified_user_rounded,
            iconColor: Color(0xFF42A568),
          ),
        ],
      );
    }

    return Obx(() {
      final stats = controller.homeData.value?.stats;
      final verified = stats?.verifiedReports ?? 0;
      final villages = stats?.affectedVillages ?? 0;
      final handling = stats?.reportsWithHandling ?? 0;

      return GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.15,
        children: [
          _SituationCard(
            value: '$verified',
            label: 'Laporan diverifikasi',
            icon: Icons.warning_rounded,
            iconColor: const Color(0xFFE75C55),
          ),
          _SituationCard(
            value: '$villages',
            label: 'Desa terdampak',
            icon: Icons.location_on_rounded,
            iconColor: const Color(0xFFFFA000),
          ),
          _SituationCard(
            value: '$handling',
            label: 'Dalam penanganan',
            icon: Icons.verified_user_rounded,
            iconColor: const Color(0xFF42A568),
          ),
        ],
      );
    });
  }
}

class _SituationCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color iconColor;

  const _SituationCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE4EAF2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF24344D),
                ),
              ),
              Icon(
                icon,
                size: 26,
                color: iconColor,
              ),
            ],
          ),
          const Spacer(),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF68778C),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
