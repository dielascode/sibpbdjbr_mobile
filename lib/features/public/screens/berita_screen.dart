import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/public_controller.dart';
import '../models/public_models.dart';

class BeritaScreen extends StatefulWidget {
  const BeritaScreen({super.key});

  @override
  State<BeritaScreen> createState() => _BeritaScreenState();
}

class _BeritaScreenState extends State<BeritaScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final PublicController _controller;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<PublicController>()
        ? Get.find<PublicController>()
        : Get.put(PublicController(Get.find()));

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _controller.loadMoreNews();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final width = mediaQuery.size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildCategories(),
            Expanded(
              child: Obx(() {
                final isLoading = _controller.isNewsLoading.value;
                final news = _controller.newsList;
                final error = _controller.newsError.value;

                if (isLoading && news.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFFF7800),
                    ),
                  );
                }

                if (error.isNotEmpty && news.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Color(0xFFE75C55),
                            size: 40,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            error,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF526278),
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: () => _controller.fetchNews(resetPage: true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF16385F),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Coba Lagi',
                              style: TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (news.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => _controller.fetchNews(resetPage: true),
                    color: const Color(0xFFFF7800),
                    child: ListView(
                      children: const [
                        SizedBox(height: 120),
                        Center(
                          child: Text(
                            'Tidak ada berita ditemukan.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF8A95A5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => _controller.fetchNews(resetPage: true),
                  color: const Color(0xFFFF7800),
                  child: ListView(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(
                      horizontal: width < 360 ? 14 : 18,
                      vertical: 12,
                    ),
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    children: [
                      // Featured News (Berita pertama)
                      _buildFeaturedNews(news.first),

                      const SizedBox(height: 18),

                      const Text(
                        'Berita lainnya',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF25344B),
                        ),
                      ),

                      const SizedBox(height: 10),

                      ...news.skip(1).map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _NewsListItem(
                            item: item,
                            onTap: () => _openDetail(item),
                          ),
                        );
                      }),

                      if (_controller.isNewsLoadingMore.value)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFFFF7800),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(PublicNews item) {
    Navigator.pushNamed(
      context,
      '/berita/detail',
      arguments: {
        'id': item.id,
        'title': item.title,
        'image': item.imageUrl,
        'category': item.category,
        'date': item.dateLabel,
        'description': item.description ?? item.excerpt,
        'author': item.author,
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
      child: Column(
        children: [
          Row(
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
                        fontSize: 12,
                        color: Color(0xFF8A95A5),
                      ),
                    ),
                  ],
                ),
              ),

              InkWell(
                onTap: () {
                  setState(() {
                    _isSearching = !_isSearching;
                    if (!_isSearching) {
                      _searchController.clear();
                      _controller.searchNews('');
                    }
                  });
                },
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  width: 37,
                  height: 37,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: const Color(0xFFE0E6ED),
                    ),
                  ),
                  child: Icon(
                    _isSearching ? Icons.close_rounded : Icons.search_rounded,
                    size: 20,
                    color: const Color(0xFF526278),
                  ),
                ),
              ),
            ],
          ),

          if (_isSearching) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _searchController,
              autofocus: true,
              onSubmitted: (query) => _controller.searchNews(query),
              decoration: InputDecoration(
                hintText: 'Cari berita bencana, edukasi, mitigasi...',
                hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF8A95A5)),
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 16),
                        onPressed: () {
                          _searchController.clear();
                          _controller.searchNews('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE0E6ED)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE0E6ED)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Obx(() {
      final categories = _controller.categories;
      final selectedId = _controller.selectedCategoryId.value;

      return SizedBox(
        height: 40,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          scrollDirection: Axis.horizontal,
          children: [
            // Opsi 'Semua'
            _buildCategoryChip(
              title: 'Semua',
              isSelected: selectedId == null,
              onTap: () => _controller.filterByCategory(null),
            ),
            const SizedBox(width: 7),
            ...categories.map((cat) {
              return Padding(
                padding: const EdgeInsets.only(right: 7),
                child: _buildCategoryChip(
                  title: cat.name,
                  isSelected: selectedId == cat.id,
                  onTap: () => _controller.filterByCategory(cat.id),
                ),
              );
            }),
          ],
        ),
      );
    });
  }

  Widget _buildCategoryChip({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF16385F) : const Color(0xFFFFE8D5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : const Color(0xFFE26F1A),
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedNews(PublicNews item) {
    final image = item.imageUrl ??
        'https://images.unsplash.com/photo-1547683905-f686c993aae5?w=1000';
    final category = item.category ?? 'INFORMASI';
    final date = item.dateLabel ?? 'Terbaru';

    return GestureDetector(
      onTap: () => _openDetail(item),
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
              image,
              height: 185,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 185,
                color: const Color(0xFFE8EDF3),
                child: const Icon(Icons.image_outlined, size: 40, color: Colors.grey),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFFFF7800),
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF25344B),
                      height: 1.25,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    date,
                    style: const TextStyle(
                      fontSize: 12,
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
}

class _NewsListItem extends StatelessWidget {
  final PublicNews item;
  final VoidCallback onTap;

  const _NewsListItem({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final image = item.imageUrl ??
        'https://images.unsplash.com/photo-1547683905-f686c993aae5?w=800';
    final date = item.dateLabel ?? '';
    final category = item.category ?? 'Informasi';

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
                image,
                width: 67,
                height: 67,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 67,
                  height: 67,
                  color: const Color(0xFFE8EDF3),
                  child: const Icon(Icons.image_outlined, color: Colors.grey),
                ),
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
                      fontSize: 10,
                      color: Color(0xFF8995A5),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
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
                        fontSize: 12,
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
