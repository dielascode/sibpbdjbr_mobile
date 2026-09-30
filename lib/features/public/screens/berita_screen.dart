import 'package:flutter/material.dart';

class BeritaScreen extends StatefulWidget {
  const BeritaScreen({super.key});

  @override
  State<BeritaScreen> createState() => _BeritaScreenState();
}

class _BeritaScreenState extends State<BeritaScreen> {
  String selectedCategory = 'Semua';

  final List<String> categories = [
    'Semua',
    'Kejadian',
    'Kesiapsiagaan',
    'Edukasi',
  ];

  final List<Map<String, dynamic>> berita = [
    {
      'category': 'Kejadian',
      'date': '30 September 2026',
      'location': 'Kec. Sumberbaru',
      'title': 'Respons cepat banjir di Kecamatan Sumberbaru',
      'image':
      'https://images.unsplash.com/photo-1547683905-f686c993aae5?w=1000',
    },
    {
      'category': 'Kejadian',
      'date': '18 Mei 2024',
      'location': 'Kec. Puger',
      'title': 'BPBD Jember Gelar Simulasi Gempa Megathrust di Pesisir...',
      'image':
      'https://images.unsplash.com/photo-1547683905-f686c993aae5?w=800',
    },
    {
      'category': 'Tanggap Darurat',
      'date': '17 Mei 2024',
      'location': 'Kec. Sumbersari',
      'title': 'Distribusi Logistik Bantuan untuk Warga Terdampak Angin Puting...',
      'image':
      'https://images.unsplash.com/photo-1582213782179-e0d53f98f2ca?w=800',
    },
    {
      'category': 'Infrastruktur',
      'date': '15 Mei 2024',
      'location': 'Kec. Silo',
      'title': 'Uji Coba 4 Sensor Pergerakan Tanah Baru di Wilayah Rawan...',
      'image':
      'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=800',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    final width = mediaQuery.size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                _buildHeader(),

                _buildCategories(),

                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: width < 360 ? 14 : 18,
                      vertical: 12,
                    ),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _buildFeaturedNews(),

                      const SizedBox(height: 18),

                      const Text(
                        'Berita terbaru',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF25344B),
                        ),
                      ),

                      const SizedBox(height: 10),

                      ..._buildNewsList(),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Berita & Informasi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF25344B),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Kabar resmi BPBD Kabupaten Jember',
                  style: TextStyle(
                    fontSize: 9,
                    color: Color(0xFF8A95A5),
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: const Color(0xFFE0E6ED),
              ),
            ),
            child: const Icon(
              Icons.search_rounded,
              size: 20,
              color: Color(0xFF526278),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 7),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = selectedCategory == category;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = category;
              });
            },
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF16385F)
                    : const Color(0xFFFFE8D5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? Colors.white
                      : const Color(0xFFE26F1A),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedNews() {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/berita/detail',
          arguments: berita.first,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE2E8EF),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              berita.first['image'],
              height: 185,
              width: double.infinity,
              fit: BoxFit.cover,
            ),

            Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'KEJADIAN',
                    style: TextStyle(
                      fontSize: 8,
                      color: Color(0xFFFF7800),
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    berita.first['title'],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF25344B),
                      height: 1.25,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '${berita.first['date']} • 09:10 WIB',
                    style: const TextStyle(
                      fontSize: 8,
                      color: Color(0xFF8C97A5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildNewsList() {
    final filtered = selectedCategory == 'Semua'
        ? berita
        : berita.where((item) {
      return item['category'] == selectedCategory;
    }).toList();

    return filtered.skip(1).map((item) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _NewsListItem(
          item: item,
          onTap: () {
            Navigator.pushNamed(
              context,
              '/berita/detail',
              arguments: item,
            );
          },
        ),
      );
    }).toList();
  }
}

class _NewsListItem extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;

  const _NewsListItem({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: const Color(0xFFE3E8EF),
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                item['image'],
                width: 67,
                height: 67,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(width: 9),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item['date']} • ${item['location']}',
                    style: const TextStyle(
                      fontSize: 7,
                      color: Color(0xFF8995A5),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    item['title'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: Color(0xFF25344B),
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Baca ›',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF344C68),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}