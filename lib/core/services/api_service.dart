import 'package:dio/dio.dart';

import '../constant/api_config.dart';
import 'storage_service.dart';

class ApiService {
  late final Dio dio;
  final StorageService storageService;

  ApiService(this.storageService) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = storageService.getToken();

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          handler.next(options);
        },
      ),
    );
  }

  Future<Response> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return dio.get(endpoint, queryParameters: queryParameters);
  }

  Future<Response> post(String endpoint, {dynamic data}) async {
    return dio.post(endpoint, data: data);
  }

  Future<Response> put(String endpoint, {dynamic data}) async {
    return dio.put(endpoint, data: data);
  }
  
    Future<Response> patch(String endpoint, {dynamic data}) async {
    return dio.patch(endpoint, data: data);
  }

  Future<Response> delete(String endpoint) async {
    return dio.delete(endpoint);
  }
  
    Future<Response> postMultipartFiles(
    String endpoint, {
    required Map<String, dynamic> fields,
    required List<Map<String, dynamic>> photos,
  }) async {
    final Map<String, dynamic> payload = {
      ...fields,
    };

    for (int i = 0; i < photos.length; i++) {
      final dynamic bytes = photos[i]['bytes'];
      final String filename =
          photos[i]['name']?.toString() ?? 'photo_${i + 1}.jpg';

      if (bytes is! List<int> || bytes.isEmpty) {
        throw Exception('Data foto ke-${i + 1} tidak valid.');
      }

      payload['photos[$i]'] = MultipartFile.fromBytes(
        bytes,
        filename: filename,
      );
    }

    final formData = FormData.fromMap(payload);

    return dio.post(
      endpoint,
      data: formData,
      options: Options(
        contentType: Headers.multipartFormDataContentType,
      ),
    );
  }
}
