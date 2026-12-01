import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'notifikasi_screen.dart';
import 'profil_detail_screen.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;

    final horizontalPadding = screenWidth < 360 ? 14.0 : 18.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),

                  const SizedBox(height: 4),

                  const Text(
                    'Informasi dan pengaturan aplikasi',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF8A95A5),
                    ),
                  ),

                  const SizedBox(height: 14),

                  _buildProfileCard(),

                  const SizedBox(height: 14),

                  const Text(
                    'Tentang',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF42546A),
                    ),
                  ),

                  const SizedBox(height: 7),

                  _buildMenuCard(
                    icon: Icons.badge_outlined,
                    title: 'Profil BPBD',
                    subtitle: 'Tugas, fungsi, dan profil BPBD',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProfilDetailScreen(),
                        ),
                      );
                    },
                  ),

                  _buildMenuCard(
                    icon: Icons.location_on_outlined,
                    title: 'Alamat Kantor',
                    subtitle: 'Jl. Danau Toba No. 16, Jember',
                    onTap: () => _launchUrl('https://maps.google.com/?q=BPBD+Kabupaten+Jember'),
                  ),

                  _buildMenuCard(
                    icon: Icons.phone_outlined,
                    title: 'Kontak darurat',
                    subtitle: '112 • (0331) 321885',
                    onTap: () => _launchUrl('tel:112'),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Informasi aplikasi',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF42546A),
                    ),
                  ),

                  const SizedBox(height: 7),

                  _buildMenuCard(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifikasi',
                    subtitle: 'Peringatan dan informasi terbaru',
                    trailing: _buildNewBadge('AKTIF'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotifikasiScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Profil',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Color(0xFF25344B),
            ),
          ),
        ),

        _iconButton(
          icon: Icons.info_outline_rounded,
          onTap: () {
            showAboutDialog(
              context: context,
              applicationName: 'SIBPBD Jember Mobile',
              applicationVersion: '1.0.0',
              applicationLegalese: '© 2026 BPBD Kabupaten Jember',
            );
          },
        ),
      ],
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF12385F),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.account_balance_rounded,
              color: Color(0xFFFF7800),
              size: 21,
            ),
          ),

          const SizedBox(width: 10),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BPBD Kabupaten Jember',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  'Tangguh • Tanggap • Tuntas',
                  style: TextStyle(
                    color: Color(0xFFB9C8D9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 9,
            vertical: 10,
          ),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Color(0xFFE8EDF2),
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F5FA),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: const Color(0xFF214F79),
                ),
              ),

              const SizedBox(width: 9),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF35475D),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF8A95A5),
                      ),
                    ),
                  ],
                ),
              ),

              if (trailing != null) trailing,

              const SizedBox(width: 5),

              const Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: Color(0xFF9AA7B5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNewBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1E8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 6,
          fontWeight: FontWeight.w800,
          color: Color(0xFFFF7800),
        ),
      ),
    );
  }

  Widget _iconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: const Color(0xFFE1E7EE),
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: const Color(0xFF526278),
          ),
        ),
      ),
    );
  }
}