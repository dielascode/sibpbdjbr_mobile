import 'package:flutter/material.dart';

void main() {
  runApp(const SiBpbdApp());
}

class SiBpbdApp extends StatelessWidget {
  const SiBpbdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SI-BPBD',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF21543C),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 600;

            final horizontalPadding = isTablet ? 32.0 : 20.0;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),

              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const SizedBox(height: 16),
                    _buildNavbar(),

                    const SizedBox(height: 24),
                    _buildBanner(
                      isTablet,
                      screenWidth,
                      screenHeight,
                    ),

                    const SizedBox(height: 28),
                    _buildSectionHeader(
                      title: 'Berita Terkini',
                      action: 'Lihat Semua',
                    ),

                    const SizedBox(height: 14),

                    _buildNewsList(isTablet),

                    const SizedBox(height: 28),
                    _buildSectionHeader(
                      title: 'Menu Cepat',
                      action: '',
                    ),

                    const SizedBox(height: 14),

                    _buildQuickMenu(isTablet),

                    const SizedBox(height: 28),

                    _buildSectionHeader(
                      title: 'Data Bencana Terkini',
                      action: 'Lihat Semua',
                    ),

                    const SizedBox(height: 14),

                    _buildDisasterList(),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
  Widget _buildNavbar() {
    return Row(
      children: [

        // Logo
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFF21543C),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Text(
              'SI',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        // Nama aplikasi
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SI-BPBD',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Kabupaten Jember',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),

      ],
    );
  }

  Widget _buildBanner(
      bool isTablet,
      double screenWidth,
      double screenHeight,
      ) {
    final bannerHeight = isTablet
        ? 220.0
        : screenHeight * 0.24;

    return Container(
      width: double.infinity,
      height: bannerHeight,
      padding: EdgeInsets.all(
        isTablet ? 32 : 24,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF21543C),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(
                    alpha: 0.15,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'SIAGA BENCANA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Siap Siaga\nHadapi Bencana',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 30 : 25,
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Kenali risiko, siapkan diri,\ndan lindungi lingkungan sekitar.',
                style: TextStyle(
                  color: Colors.white.withValues(
                    alpha: 0.85,
                  ),
                  fontSize: isTablet ? 15 : 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String action,
  }) {
    return Row(
      children: [

        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
        ),

        if (action.isNotEmpty)
          TextButton(
            onPressed: () {},
            child: Text(
              action,
              style: const TextStyle(
                color: Color(0xFF21543C),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }


  Widget _buildNewsList(bool isTablet) {
    final news = [
      {
        'title': 'Kenali Langkah Siaga Menghadapi Bencana',
        'category': 'Edukasi',
        'date': '24 September 2026',
        'icon': Icons.menu_book_rounded,
      },
      {
        'title': 'Informasi Kesiapsiagaan Masyarakat Jember',
        'category': 'Berita',
        'date': '23 September 2026',
        'icon': Icons.newspaper_rounded,
      },
      {
        'title': 'Pentingnya Mitigasi Bencana di Lingkungan',
        'category': 'Edukasi',
        'date': '22 September 2026',
        'icon': Icons.health_and_safety_rounded,
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: news.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(
            bottom: 12,
          ),
          child: _buildNewsCard(
            news[index],
          ),
        );
      },
    );
  }

  Widget _buildNewsCard(
      Map<String, dynamic> news,
      ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        children: [

          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3EE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              news['icon'],
              color: const Color(0xFF21543C),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                Text(
                  news['category'],
                  style: const TextStyle(
                    color: Color(0xFF21543C),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  news['title'],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  news['date'],
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF9CA3AF),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickMenu(bool isTablet) {
    final menus = [
      {
        'title': 'Jitupasna',
        'subtitle': 'Kajian pascabencana',
        'icon': Icons.assessment_rounded,
      },
      {
        'title': 'Gudang',
        'subtitle': 'Logistik bencana',
        'icon': Icons.warehouse_rounded,
      },
      {
        'title': 'Prabencana',
        'subtitle': 'Mitigasi bencana',
        'icon': Icons.shield_rounded,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: menus.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: isTablet ? 16 : 10,
        mainAxisSpacing: 10,
        childAspectRatio: isTablet ? 1.5 : 0.85,
      ),
      itemBuilder: (context, index) {
        return _buildMenuItem(
          menus[index],
        );
      },
    );
  }

  Widget _buildMenuItem(
      Map<String, dynamic> menu,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3EE),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              menu['icon'],
              color: const Color(0xFF21543C),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            menu['title'],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),

          const SizedBox(height: 3),

          Text(
            menu['subtitle'],
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9,
              color: Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisasterList() {
    final disasters = [
      {
        'type': 'Banjir',
        'location': 'Kecamatan Kaliwates',
        'time': '2 jam yang lalu',
        'icon': Icons.water_rounded,
      },
      {
        'type': 'Tanah Longsor',
        'location': 'Kecamatan Silo',
        'time': '5 jam yang lalu',
        'icon': Icons.terrain_rounded,
      },
      {
        'type': 'Angin Kencang',
        'location': 'Kecamatan Patrang',
        'time': '1 hari yang lalu',
        'icon': Icons.air_rounded,
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: disasters.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(
            bottom: 12,
          ),
          child: _buildDisasterCard(
            disasters[index],
          ),
        );
      },
    );
  }

  Widget _buildDisasterCard(
      Map<String, dynamic> disaster,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        children: [

          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              disaster['icon'],
              color: const Color(0xFFE58A00),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                Text(
                  disaster['type'],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  children: [

                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: Color(0xFF6B7280),
                    ),

                    const SizedBox(width: 3),

                    Expanded(
                      child: Text(
                        disaster['location'],
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment:
            CrossAxisAlignment.end,
            children: [

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Terkini',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFFE58A00),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 5),

              Text(
                disaster['time'],
                style: const TextStyle(
                  fontSize: 9,
                  color: Color(0xFF9CA3AF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}