import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/public_controller.dart';

class BeritaDetailScreen extends StatefulWidget {
  final Map<String, dynamic>? article;

  const BeritaDetailScreen({
    super.key,
    this.article,
  });

  @override
  State<BeritaDetailScreen> createState() => _BeritaDetailScreenState();
}

class _BeritaDetailScreenState extends State<BeritaDetailScreen> {
  static const String _defaultImage =
      'https://images.unsplash.com/photo-1547683905-f686c993aae5?w=1000';

  late final PublicController? _controller;
  int? _newsId;
  Map<String, dynamic> _initialData = {};

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<PublicController>()
        ? Get.find<PublicController>()
        : null;

    final args = Get.arguments;
    if (widget.article != null) {
      _initialData = widget.article!;
    } else if (args is Map<String, dynamic>) {
      _initialData = args;
    } else if (args is Map) {
      _initialData = Map<String, dynamic>.from(args);
    }

    _newsId = int.tryParse('${_initialData['id']}');

    if (_newsId != null && _controller != null) {
      _controller!.fetchNewsDetail(_newsId!);
    }
  }

  String _cleanImageUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return _defaultImage;
    var url = raw.trim();

    final markdownMatch =
        RegExp(r'^\[([^\]]+)\]\((https?://[^)]+)\)$').firstMatch(url);
    if (markdownMatch != null) {
      url = markdownMatch.group(2) ?? '';
    }

    final uri = Uri.tryParse(url);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return _defaultImage;
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Obx(() {
          final detailFromApi = _controller?.selectedNewsDetail.value;
          final isDetailCurrent =
              detailFromApi != null && detailFromApi.id == _newsId;

          final title = (isDetailCurrent ? detailFromApi.title : _initialData['title'])?.toString() ??
              'Detail Berita';

          final category = (isDetailCurrent
                  ? detailFromApi.category
                  : _initialData['category'])?.toString() ??
              'KEJADIAN';

          final date = (isDetailCurrent
                  ? detailFromApi.dateLabel
                  : _initialData['date'])?.toString() ??
              '';

          final author = (isDetailCurrent
                  ? detailFromApi.author
                  : _initialData['author'])?.toString() ??
              'Humas BPBD Jember';

          final rawImage = isDetailCurrent
              ? detailFromApi.imageUrl
              : _initialData['image']?.toString();

          final image = _cleanImageUrl(rawImage);

          final description = (isDetailCurrent
                  ? (detailFromApi.description ?? detailFromApi.excerpt)
                  : _initialData['description'])?.toString() ??
              '';

          final isLoading = _controller?.isDetailLoading.value ?? false;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),

                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: width < 360 ? 15 : 18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          image,
                          width: double.infinity,
                          height: 205,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            width: double.infinity,
                            height: 205,
                            color: const Color(0xFFF3F6F9),
                            child: const Icon(
                              Icons.image_not_supported_outlined,
                              size: 40,
                              color: Color(0xFF8995A5),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE9D6),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          category.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFF7800),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          height: 1.2,
                          color: Color(0xFF192C47),
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        [if (date.isNotEmpty) date, author].join(' • '),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF8995A5),
                        ),
                      ),

                      const SizedBox(height: 18),

                      if (isLoading && !isDetailCurrent)
                        const Padding(
                          padding: EdgeInsets.all(30),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFFF7800),
                            ),
                          ),
                        )
                      else ...[
                        Text(
                          description.isNotEmpty
                              ? description
                              : 'Tidak ada rincian konten berita.',
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.7,
                            color: Color(0xFF47576B),
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),

                      _buildWarningBox(),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 12),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(9),
            child: Container(
              width: 37,
              height: 37,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6F9),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 19,
                color: Color(0xFF405269),
              ),
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Text(
              'Detail Berita',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF25344B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3DF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: Color(0xFFFF8A00),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Imbauan Warga',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFDC7200),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Tetap waspada terhadap potensi bencana hidrometeorologi. Hubungi call center 112 atau Pusdalops BPBD Jember bila terjadi keadaan darurat.',
                  style: TextStyle(
                    fontSize: 9,
                    height: 1.4,
                    color: Color(0xFF876A3D),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
