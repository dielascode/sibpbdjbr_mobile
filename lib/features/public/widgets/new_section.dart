import 'package:flutter/material.dart';

class NewsSection extends StatelessWidget {
  const NewsSection({super.key});

  static const List<Map<String, dynamic>> news = [
    {
      'category': 'MITIGASI',
      'date': '18 Mei 2024',
      'location': 'Kec. Puger',
      'title': 'BPBD Jember Gelar Simulasi Gempa Megathrust di Pesisir...',
      'image':
      'https://images.unsplash.com/photo-1547683905-f686c993aae5?w=800',
      'read': 'Dibaca 1.4k kali',
    },
    {
      'category': 'TANGGAP DARURAT',
      'date': '17 Mei 2024',
      'location': 'Kec. Sumbersari',
      'title': 'Distribusi Logistik Bantuan untuk Warga Terdampak Angin Puting...',
      'image':
      'https://images.unsplash.com/photo-1582213782179-e0d53f98f2ca?w=800',
      'read': 'Dibaca 980 kali',
    },
    {
      'category': 'INFRASTRUKTUR',
      'date': '15 Mei 2024',
      'location': 'Kec. Silo',
      'title': 'Uji Coba 4 Sensor Pergerakan Tanah Baru di Wilayah Rawan...',
      'image':
      'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=800',
      'read': 'Dibaca 2.1k kali',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Berita BPBD',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF25344B),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/berita');
              },
              child: const Text(
                'Lihat semua',
                style: TextStyle(
                  color: Color(0xFFFF7800),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 4),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: news.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = news[index];

            return _NewsCard(
              category: item['category'],
              date: item['date'],
              location: item['location'],
              title: item['title'],
              image: item['image'],
              read: item['read'],
            );
          },
        ),
      ],
    );
  }
}

class _NewsCard extends StatelessWidget {
  final String category;
  final String date;
  final String location;
  final String title;
  final String image;
  final String read;

  const _NewsCard({
    required this.category,
    required this.date,
    required this.location,
    required this.title,
    required this.image,
    required this.read,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: () {
        Navigator.pushNamed(
          context,
          '/berita/detail',
          arguments: {
            'title': title,
            'image': image,
            'category': category,
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: const Color(0xFFE6EBF1),
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                image,
                width: 75,
                height: 82,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Container(
                    width: 75,
                    height: 82,
                    color: const Color(0xFFE8EDF3),
                    child: const Icon(
                      Icons.image_outlined,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(width: 9),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$date • $location',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF8A95A5),
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: Color(0xFF26364E),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        read,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF9AA4B2),
                        ),
                      ),
                      const Text(
                        'Baca ›',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF344C68),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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