import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  bool _allRead = false;

  void _markAllAsRead() {
    setState(() {
      _allRead = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua notifikasi telah ditandai sudah dibaca'),
        duration: Duration(seconds: 2),
      ),
    );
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
                vertical: 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),

                  const SizedBox(height: 15),

                  const Text(
                    'Hari ini',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF42546A),
                    ),
                  ),

                  const SizedBox(height: 7),

                  _buildWarningNotification(),

                  const SizedBox(height: 7),

                  _buildNotification(
                    icon: Icons.warning_amber_rounded,
                    title: 'Pembaruan banjir Sumberbaru',
                    subtitle: 'Status: Dalam Penanganan • 08:35',
                    badge: _allRead ? null : 'BARU',
                    unread: !_allRead,
                  ),

                  _buildNotification(
                    icon: Icons.article_outlined,
                    title: 'Berita baru telah terbit',
                    subtitle: 'Simulasi evakuasi Desa Wonosari • 07:20',
                    badge: _allRead ? null : 'BARU',
                    unread: !_allRead,
                  ),

                  const SizedBox(height: 14),

                  const Text(
                    'Sebelumnya',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF42546A),
                    ),
                  ),

                  const SizedBox(height: 7),

                  _buildNotification(
                    icon: Icons.cloud_outlined,
                    title: 'Prakiraan cuaca mingguan',
                    subtitle: 'BMKG Jundia • Kemarin, 17:00',
                  ),

                  _buildNotification(
                    icon: Icons.shield_outlined,
                    title: 'Longsor Arjasa selesai ditangani',
                    subtitle: '29 September • 16:20',
                    badge: 'SELESAI',
                    badgeColor: const Color(0xFFE4F7ED),
                    badgeTextColor: const Color(0xFF2F9B68),
                  ),

                  _buildNotification(
                    icon: Icons.inventory_2_outlined,
                    title: 'Bantuan telah didistribusikan',
                    subtitle: '28 September • 14:10',
                  ),

                  const SizedBox(height: 12),

                  _buildMarkAllButton(),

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
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9),
          child: InkWell(
            onTap: () => Navigator.pop(context),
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
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 18,
                color: Color(0xFF526278),
              ),
            ),
          ),
        ),

        const SizedBox(width: 9),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notifikasi',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF25344B),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _allRead ? 'Semua notifikasi sudah dibaca' : '3 pemberitahuan belum dibaca',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF8A95A5),
                ),
              ),
            ],
          ),
        ),

        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _markAllAsRead,
            borderRadius: BorderRadius.circular(9),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: const Color(0xFFE1E7EE),
                ),
              ),
              child: const Icon(
                Icons.done_all_rounded,
                size: 17,
                color: Color(0xFF526278),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWarningNotification() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF12385F),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 3),
            decoration: const BoxDecoration(
              color: Color(0xFFFF7800),
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(width: 7),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Peringatan dini hujan lebat',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Potensi hujan lebat dan angin kencang '
                      'di wilayah Jember selatan hingga 18:00 WIB.',
                  style: TextStyle(
                    color: Color(0xFFD8E2ED),
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '10 menit lalu',
                  style: TextStyle(
                    color: Color(0xFFFFA76B),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotification({
    required IconData icon,
    required String title,
    required String subtitle,
    String? badge,
    bool unread = false,
    Color? badgeColor,
    Color? badgeTextColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 10,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE7ECF1),
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F5FA),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(
              icon,
              size: 15,
              color: const Color(0xFF53677D),
            ),
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                    unread ? FontWeight.w700 : FontWeight.w600,
                    color: const Color(0xFF35475D),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF8A95A5),
                  ),
                ),
              ],
            ),
          ),

          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: badgeColor ??
                    const Color(0xFFFFF1E8),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: badgeTextColor ??
                      const Color(0xFFFF7800),
                ),
              ),
            ),

          const SizedBox(width: 5),

          const Icon(
            Icons.chevron_right_rounded,
            size: 15,
            color: Color(0xFFA1ADBA),
          ),
        ],
      ),
    );
  }

  Widget _buildMarkAllButton() {
    return SizedBox(
      width: double.infinity,
      height: 38,
      child: ElevatedButton.icon(
        onPressed: _markAllAsRead,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF671F),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: const Icon(
          Icons.done_all_rounded,
          size: 15,
        ),
        label: const Text(
          'Tandai semua sudah dibaca',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}