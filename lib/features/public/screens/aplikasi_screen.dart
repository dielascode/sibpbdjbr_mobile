import 'package:flutter/material.dart';
import 'package:sibpbdjbr_mobile/features/pusdalop/screens/pusdalop_login_screen.dart';
import 'package:sibpbdjbr_mobile/features/logistic/screens/logistic_login_screen.dart';

class AplikasiScreen extends StatelessWidget {
  const AplikasiScreen({super.key});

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
                  _buildHeader(),

                  const SizedBox(height: 4),

                  const Text(
                    'Pilih layanan sesuai kebutuhan',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF8A95A5),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildAccessBanner(),

                  const SizedBox(height: 18),

                  _buildServiceGrid(),

                  const SizedBox(height: 18),

                  _buildFieldTeamCard(),

                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Aplikasi BPBD',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Color(0xFF25344B),
            ),
          ),
        ),

        Container(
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
            Icons.help_outline_rounded,
            size: 19,
            color: Color(0xFF526278),
          ),
        ),
      ],
    );
  }

  Widget _buildAccessBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFF7800),
        borderRadius: BorderRadius.circular(11),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF7800).withOpacity(.20),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.campaign_rounded,
              color: Colors.white,
              size: 19,
            ),
          ),

          const SizedBox(width: 10),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Akses petugas',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  'Setiap portal menggunakan akun dan hak akses '
                      'masing-masing.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceGrid() {
    final services = [
      const _ServiceItem(
        icon: Icons.cell_tower_rounded,
        title: 'Pusdalops',
        description:
        'Laporan dan pemantauan kejadian bencana terkini serta penanganan.',
        color: Color(0xFF214F79),
      ),
      const _ServiceItem(
        icon: Icons.inventory_2_outlined,
        title: 'Logistik',
        description:
        'Stok logistik darurat, pencatatan bantuan masuk dan alokasi.',
        color: Color(0xFF214F79),
      ),
      const _ServiceItem(
        icon: Icons.shield_outlined,
        title: 'Prabencana',
        description:
        'Data kesiapsiagaan: Desa Tangguh, DESTANA, dan Kencana.',
        color: Color(0xFF214F79),
      ),
      const _ServiceItem(
        icon: Icons.assignment_outlined,
        title: 'Jitupasna',
        description:
        'Pengkajian kebutuhan pascabencana dan rencana rehabilitasi.',
        color: Color(0xFF214F79),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 340;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: services.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,

            // Memberi ruang lebih tinggi untuk deskripsi dan tombol.
            childAspectRatio: isSmallScreen ? 0.78 : 0.82,
          ),
          itemBuilder: (context, index) {
            return services[index];
          },
        );
      },
    );
  }

  Widget _buildFieldTeamCard() {
    return Container( //satu container hanya boleh punya satu child
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF12385F),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column( //disini childnya
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                //untuk icon
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.engineering_outlined,
                    color: Colors.white,
                    size: 35,
                  ),
                ),

                const SizedBox(width: 10),
                //untuk teks
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Akses Khusus Tim TRC',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      SizedBox(height: 2),

                      Text(
                        'Dikhususkan untuk Personel TRC, Basarnas, dan Relawan penanganan cepat di titik koordinat bencana.',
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
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: (){

                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)
                    )
                  ),
                  child: const Text(
                    "Login Tim Lapangan",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800
                    ),
                  )
              ),
            )
          ],
        ),
    );
  }
}

class _ServiceItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _ServiceItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        if (title == 'Pusdalops') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PusdalopLoginScreen(),
            ),
          );
        }
        if (title == 'Logistik') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const LogisticLoginScreen(),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          10,
          11,
          10,
          9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFFE1E7EE),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F5FA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
                size: 36,
              ),
            ),

            const SizedBox(height: 27),

            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF25344B),
              ),
            ),

            const SizedBox(height: 4),

            Expanded(
              child: Text(
                description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF7B8797),
                ),
              ),
            ),

            const SizedBox(height: 0),

            SizedBox(
              width: double.infinity,
              height: 37,
              child: ElevatedButton(
                onPressed: () {
                  if (title == 'Pusdalops') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PusdalopLoginScreen(),
                      ),
                    );
                  }
                  if (title == 'Logistik') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LogisticLoginScreen(),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF12385F),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Masuk',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 12,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}