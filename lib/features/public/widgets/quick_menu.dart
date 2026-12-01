import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes.dart';

class QuickMenu extends StatelessWidget {
  const QuickMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 0.95,
      children: [
        _QuickMenuItem(
          icon: Icons.cell_tower_rounded,
          title: 'Pusdalops',
          onTap: () => Get.toNamed(AppRoutes.pusdalopLogin),
        ),
        _QuickMenuItem(
          icon: Icons.inventory_2_outlined,
          title: 'Logistik',
          onTap: () => Get.toNamed(AppRoutes.logisticLogin),
        ),
        _QuickMenuItem(
          icon: Icons.shield_outlined,
          title: 'Prabencana',
          onTap: () => Get.toNamed(AppRoutes.prabencanaLogin),
        ),
        _QuickMenuItem(
          icon: Icons.assignment_outlined,
          title: 'Jitupasna',
          onTap: () {
            Get.snackbar(
              'Info Layanan',
              'Portal Jitupasna saat ini sedang dalam proses integrasi data.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: const Color(0xFF102A50),
              colorText: Colors.white,
              margin: const EdgeInsets.all(12),
              duration: const Duration(seconds: 3),
            );
          },
        ),
      ],
    );
  }
}

class _QuickMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const _QuickMenuItem({
    required this.icon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F5FA),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF214D76),
                  size: 21,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF45556A),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}