import 'package:flutter/material.dart';

class QuickMenu extends StatelessWidget {
  const QuickMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.05,
      children: const [
        _QuickMenuItem(
          icon: Icons.cell_tower_rounded,
          title: 'Pusdalops',
        ),
        _QuickMenuItem(
          icon: Icons.inventory_2_outlined,
          title: 'Logistik',
        ),
        _QuickMenuItem(
          icon: Icons.shield_outlined,
          title: 'Prabencana',
        ),
        _QuickMenuItem(
          icon: Icons.assignment_outlined,
          title: 'Jitupasna',
        ),
      ],
    );
  }
}

class _QuickMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const _QuickMenuItem({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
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
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 9,
              color: Color(0xFF45556A),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}