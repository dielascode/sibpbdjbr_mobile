import 'package:flutter/material.dart';

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 68,
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Color(0xFFE7EBF0),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            _NavItem(
              icon: Icons.home_rounded,
              label: 'Beranda',
              index: 0,
              currentIndex: currentIndex,
              onTap: onTap,
            ),

            _NavItem(
              icon: Icons.grid_view_rounded,
              label: 'Aplikasi',
              index: 1,
              currentIndex: currentIndex,
              onTap: onTap,
            ),

            _NavItem(
              icon: Icons.article_rounded,
              label: 'Berita',
              index: 2,
              currentIndex: currentIndex,
              onTap: onTap,
            ),

            _NavItem(
              icon: Icons.person_outline_rounded,
              label: 'Profil',
              index: 3,
              currentIndex: currentIndex,
              onTap: onTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool active = currentIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 21,
              color: active
                  ? const Color(0xFFFF7800)
                  : const Color(0xFF8D99A8),
            ),

            const SizedBox(height: 4),

            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight:
                active ? FontWeight.w700 : FontWeight.w500,
                color: active
                    ? const Color(0xFFFF7800)
                    : const Color(0xFF8D99A8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}