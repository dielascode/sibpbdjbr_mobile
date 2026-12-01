import '../../../core/services/api_service.dart';
import '../models/public_models.dart';

class PublicService {
  final ApiService _api;

  PublicService(this._api);

  Future<PublicHomeData> getHome() async {
    final response = await _api.get('/public/home');
    final body = response.data as Map<String, dynamic>;

    if (body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal mengambil data beranda');
    }

    final data = Map<String, dynamic>.from(body['data'] ?? {});
    return PublicHomeData.fromJson(data);
  }

  Future<({
    List<PublicCategory> categories,
    List<PublicNews> news,
    PublicNewsPagination pagination,
  })> getNews({
    int? categoryId,
    String? search,
    int page = 1,
    int perPage = 10,
  }) async {
    final queryParameters = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      if (categoryId != null) 'category_id': categoryId,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };

    final response = await _api.get(
      '/public/news',
      queryParameters: queryParameters,
    );

    final body = response.data as Map<String, dynamic>;

    if (body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal mengambil daftar berita');
    }

    final data = Map<String, dynamic>.from(body['data'] ?? {});

    final rawCategories = data['categories'];
    final categories = rawCategories is List
        ? rawCategories
            .whereType<Map<String, dynamic>>()
            .map(PublicCategory.fromJson)
            .toList()
        : <PublicCategory>[];

    final rawNews = data['news'];
    final news = rawNews is List
        ? rawNews
            .whereType<Map<String, dynamic>>()
            .map(PublicNews.fromJson)
            .toList()
        : <PublicNews>[];

    final rawPagination = data['pagination'];
    final pagination = rawPagination is Map<String, dynamic>
        ? PublicNewsPagination.fromJson(rawPagination)
        : PublicNewsPagination.empty();

    return (categories: categories, news: news, pagination: pagination);
  }

  Future<PublicNews> getNewsDetail(int id) async {
    final response = await _api.get('/public/news/$id');
    final body = response.data as Map<String, dynamic>;

    if (body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal mengambil detail berita');
    }

    final data = Map<String, dynamic>.from(body['data'] ?? {});
    return PublicNews.fromJson(data);
  }
}
