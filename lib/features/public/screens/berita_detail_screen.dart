
import 'package:flutter/material.dart';

class BeritaDetailScreen extends StatelessWidget {
  final Map<String, dynamic>? article;

  const BeritaDetailScreen({
    super.key,
    this.article,
  });

  static const String _defaultImage =
      'https://images.unsplash.com/photo-1547683905-f686c993aae5?w=1000';

  String _getImageUrl() {
    final rawImage = article?['image'];

    if (rawImage == null || rawImage.toString().trim().isEmpty) {
      return _defaultImage;
    }

    var imageUrl = rawImage.toString().trim();

    // Mengubah URL berformat Markdown menjadi URL biasa.
    final markdownMatch = RegExp(
      r'^\[([^\]]+)\]\((https?://[^)]+)\)$',
    ).firstMatch(imageUrl);

    if (markdownMatch != null) {
      imageUrl = markdownMatch.group(2)!;
    }

    // Memastikan URL menggunakan protokol HTTP atau HTTPS.
    final uri = Uri.tryParse(imageUrl);

    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return _defaultImage;
    }

    return imageUrl;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final title = article?['title']?.toString().trim().isNotEmpty == true
        ? article!['title'].toString()
        : 'Respons cepat banjir di Kecamatan Sumberbaru';

    final image = _getImageUrl();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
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
                        loadingBuilder: (
                            context,
                            child,
                            loadingProgress,
                            ) {
                          if (loadingProgress == null) {
                            return child;
                          }

                          final expectedBytes =
                              loadingProgress.expectedTotalBytes;

                          final progress = expectedBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                              expectedBytes
                              : null;

                          return Container(
                            width: double.infinity,
                            height: 205,
                            color: const Color(0xFFF3F6F9),
                            alignment: Alignment.center,
                            child: CircularProgressIndicator(
                              value: progress,
                              color: const Color(0xFF21543C),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: double.infinity,
                            height: 205,
                            color: const Color(0xFFF3F6F9),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 40,
                                  color: Color(0xFF8995A5),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Gambar tidak dapat dimuat',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF8995A5),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE9D6),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        'KEJADIAN',
                        style: TextStyle(
                          fontSize: 8,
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
                        height: 1.15,
                        color: Color(0xFF192C47),
                      ),
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'Rabu, 30 September 2026 • Humas BPBD Jember',
                      style: TextStyle(
                        fontSize: 8,
                        color: Color(0xFF8995A5),
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'Hujan intensitas tinggi sejak Selasa malam '
                          'menyebabkan genangan di Desa Yosorati, '
                          'Jambitoro, dan Jambesari. Pusdalops menerima '
                          'laporan pada pukul 05.42 WIB dan segera '
                          'mengerahkan tim gabungan.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.65,
                        color: Color(0xFF47576B),
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Sebanyak 86 kepala keluarga terdampak. '
                          'Hingga pukul 09.00 WIB, petugas melakukan '
                          'asesmen, evakuasi kelompok rentan, serta '
                          'distribusi kebutuhan dasar.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.65,
                        color: Color(0xFF47576B),
                      ),
                    ),

                    const SizedBox(height: 18),

                    _buildWarningBox(),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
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

          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F6F9),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.share_outlined,
              size: 18,
              color: Color(0xFF405269),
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
                  'Imbauan warga',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFDC7200),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Hindari arus deras, matikan listrik saat air meningkat, '
                      'dan hubungi 112 bila membutuhkan bantuan.',
                  style: TextStyle(
                    fontSize: 8,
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
