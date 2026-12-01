class PublicStats {
  final int periodDays;
  final int verifiedReports;
  final int affectedVillages;
  final int reportsWithHandling;

  PublicStats({
    required this.periodDays,
    required this.verifiedReports,
    required this.affectedVillages,
    required this.reportsWithHandling,
  });

  factory PublicStats.fromJson(Map<String, dynamic> json) {
    return PublicStats(
      periodDays: int.tryParse('${json['period_days']}') ?? 30,
      verifiedReports: int.tryParse('${json['verified_reports']}') ?? 0,
      affectedVillages: int.tryParse('${json['affected_villages']}') ?? 0,
      reportsWithHandling: int.tryParse('${json['reports_with_handling']}') ?? 0,
    );
  }

  factory PublicStats.empty() {
    return PublicStats(
      periodDays: 30,
      verifiedReports: 0,
      affectedVillages: 0,
      reportsWithHandling: 0,
    );
  }
}

class PublicIncident {
  final int id;
  final String? date;
  final String? dateLabel;
  final String? event;
  final String? incidentType;
  final String? village;
  final String? subdistrict;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? imageUrl;

  PublicIncident({
    required this.id,
    this.date,
    this.dateLabel,
    this.event,
    this.incidentType,
    this.village,
    this.subdistrict,
    this.description,
    this.latitude,
    this.longitude,
    this.imageUrl,
  });

  factory PublicIncident.fromJson(Map<String, dynamic> json) {
    return PublicIncident(
      id: int.tryParse('${json['id']}') ?? 0,
      date: json['date']?.toString(),
      dateLabel: json['date_label']?.toString(),
      event: json['event']?.toString(),
      incidentType: json['incident_type']?.toString(),
      village: json['village']?.toString(),
      subdistrict: json['subdistrict']?.toString(),
      description: json['description']?.toString(),
      latitude: double.tryParse('${json['latitude']}'),
      longitude: double.tryParse('${json['longitude']}'),
      imageUrl: json['image_url']?.toString(),
    );
  }
}

class PublicNews {
  final int id;
  final String title;
  final String excerpt;
  final int? categoryId;
  final String? category;
  final String? createdAt;
  final String? dateLabel;
  final String? author;
  final String? imageUrl;
  final List<String> images;
  final String? description;

  PublicNews({
    required this.id,
    required this.title,
    required this.excerpt,
    this.categoryId,
    this.category,
    this.createdAt,
    this.dateLabel,
    this.author,
    this.imageUrl,
    this.images = const [],
    this.description,
  });

  factory PublicNews.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final imageList = <String>[];
    if (rawImages is List) {
      for (final item in rawImages) {
        if (item is Map && item['url'] != null) {
          imageList.add(item['url'].toString());
        } else if (item is String) {
          imageList.add(item);
        }
      }
    }

    return PublicNews(
      id: int.tryParse('${json['id']}') ?? 0,
      title: json['title']?.toString() ?? '',
      excerpt: json['excerpt']?.toString() ?? '',
      categoryId: int.tryParse('${json['category_id']}'),
      category: json['category']?.toString(),
      createdAt: json['created_at']?.toString(),
      dateLabel: json['date_label']?.toString(),
      author: json['author']?.toString(),
      imageUrl: json['image_url']?.toString(),
      images: imageList,
      description: json['description']?.toString(),
    );
  }
}

class PublicCategory {
  final int id;
  final String name;

  PublicCategory({required this.id, required this.name});

  factory PublicCategory.fromJson(Map<String, dynamic> json) {
    return PublicCategory(
      id: int.tryParse('${json['id']}') ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }
}

class PublicHomeData {
  final PublicStats stats;
  final PublicIncident? latestIncident;
  final List<PublicNews> latestNews;

  PublicHomeData({
    required this.stats,
    this.latestIncident,
    required this.latestNews,
  });

  factory PublicHomeData.fromJson(Map<String, dynamic> json) {
    final statsJson = json['stats'];
    final incidentJson = json['latest_incident'];
    final rawNews = json['latest_news'];

    return PublicHomeData(
      stats: statsJson is Map<String, dynamic>
          ? PublicStats.fromJson(statsJson)
          : PublicStats.empty(),
      latestIncident: incidentJson is Map<String, dynamic>
          ? PublicIncident.fromJson(incidentJson)
          : null,
      latestNews: rawNews is List
          ? rawNews
              .whereType<Map<String, dynamic>>()
              .map(PublicNews.fromJson)
              .toList()
          : [],
    );
  }
}

class PublicNewsPagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  PublicNewsPagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory PublicNewsPagination.fromJson(Map<String, dynamic> json) {
    return PublicNewsPagination(
      currentPage: int.tryParse('${json['current_page']}') ?? 1,
      lastPage: int.tryParse('${json['last_page']}') ?? 1,
      perPage: int.tryParse('${json['per_page']}') ?? 10,
      total: int.tryParse('${json['total']}') ?? 0,
    );
  }

  factory PublicNewsPagination.empty() {
    return PublicNewsPagination(
      currentPage: 1,
      lastPage: 1,
      perPage: 10,
      total: 0,
    );
  }
}
