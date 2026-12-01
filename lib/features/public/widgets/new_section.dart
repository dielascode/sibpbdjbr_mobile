import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/public_controller.dart';
import '../models/public_models.dart';

class NewsSection extends StatelessWidget {
  const NewsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<PublicController>()
        ? Get.find<PublicController>()
        : null;

    if (controller == null) {
      return const SizedBox.shrink();
    }

    return Obx(() {
      final newsItems = controller.newsList.isNotEmpty
          ? controller.newsList.take(3).toList()
          : (controller.homeData.value?.latestNews ?? []);
      final isLoading =
          (controller.isNewsLoading.value || controller.isHomeLoading.value) &&
              newsItems.isEmpty;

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

          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (newsItems.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE6EBF1)),
              ),
              child: const Text(
                'Belum ada berita terbaru.',
                style: TextStyle(fontSize: 12, color: Color(0xFF8A95A5)),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: newsItems.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = newsItems[index];
                return _NewsCard(item: item);
              },
            ),
        ],
      );
    });
  }
}

class _NewsCard extends StatelessWidget {
  final PublicNews item;

  const _NewsCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final image = item.imageUrl ??
        'https://images.unsplash.com/photo-1547683905-f686c993aae5?w=800';

    final category = item.category ?? 'INFORMASI';
    final date = item.dateLabel ?? 'Terbaru';

    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: () {
        Navigator.pushNamed(
          context,
          '/berita/detail',
          arguments: {
            'id': item.id,
            'title': item.title,
            'image': image,
            'category': category,
            'date': date,
            'description': item.description ?? item.excerpt,
            'author': item.author,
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
                errorBuilder: (context, error, stackTrace) {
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
                    '$date • $category',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF8A95A5),
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: Color(0xFF26364E),
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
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
