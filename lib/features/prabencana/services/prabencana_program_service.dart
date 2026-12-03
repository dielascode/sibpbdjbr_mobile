import 'dart:typed_data';
import 'package:dio/dio.dart';

import '../../../core/services/api_service.dart';
import '../models/models.dart';

class PrabencanaProgramService {
  final ApiService _api;

  PrabencanaProgramService(this._api);

  List<Map<String, dynamic>> _extractItems(dynamic responseBody) {
    final data = (responseBody as Map<String, dynamic>)['data'];
    if (data is Map<String, dynamic> && data['data'] is List) {
      return (data['data'] as List).cast<Map<String, dynamic>>();
    }
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    return const <Map<String, dynamic>>[];
  }

  // --------------------------------------------------------------------------
  // MASTER DATA
  // --------------------------------------------------------------------------

  Future<PrabencanaMasterData> fetchMasterData() async {
    final response = await _api.get('/prabencana/master-data');
    final body = response.data as Map<String, dynamic>;
    return PrabencanaMasterData.fromJson(
      (body['data'] ?? <String, dynamic>{}) as Map<String, dynamic>,
    );
  }

  // --------------------------------------------------------------------------
  // DESTANA (GET, POST/PUT Multipart file_sk, DELETE)
  // --------------------------------------------------------------------------

  Future<List<PrabencanaDestana>> fetchDestanas({
    int? subdistrictId,
    int? villageId,
    String? search,
    int perPage = 50,
  }) async {
    final response = await _api.get(
      '/prabencana/destana',
      queryParameters: <String, dynamic>{
        'per_page': perPage,
        if (subdistrictId != null) 'subdistrict_id': subdistrictId,
        if (villageId != null) 'village_id': villageId,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return _extractItems(response.data)
        .map(PrabencanaDestana.fromJson)
        .toList();
  }

  Future<PrabencanaDestana> saveDestana({
    int? id,
    required int villageId,
    required String leaderName,
    required String phoneNumber,
    String? fileSkPath,
    Uint8List? fileSkBytes,
    String? fileSkName,
  }) async {
    final map = <String, dynamic>{
      'village_id': villageId,
      'leader_name': leaderName,
      'phone_number': phoneNumber,
    };

    var hasFile = false;
    if (fileSkBytes != null && fileSkBytes.isNotEmpty) {
      hasFile = true;
      map['file_sk'] = MultipartFile.fromBytes(
        fileSkBytes,
        filename: (fileSkName != null && fileSkName.isNotEmpty)
            ? fileSkName
            : 'sk_destana.pdf',
      );
    } else if (fileSkPath != null && fileSkPath.isNotEmpty) {
      hasFile = true;
      map['file_sk'] = await MultipartFile.fromFile(
        fileSkPath,
        filename: fileSkPath.split(RegExp(r'[/\\]')).last,
      );
    }

    final payload = hasFile ? FormData.fromMap(map) : map;
    final endpoint = id == null
        ? '/prabencana/destana'
        : '/prabencana/destana/$id';

    // routes/api.php menyediakan POST /prabencana/destana/{id} untuk multipart update
    final response = await _api.post(endpoint, data: payload);
    final body = response.data as Map<String, dynamic>;
    return PrabencanaDestana.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> deleteDestana(int id) async {
    await _api.delete('/prabencana/destana/$id');
  }

  // --------------------------------------------------------------------------
  // KENCANA (GET, POST, PUT, DELETE)
  // --------------------------------------------------------------------------

  Future<List<PrabencanaKencana>> fetchKencanas({
    int? subdistrictId,
    String? status,
    String? search,
    int perPage = 50,
  }) async {
    final response = await _api.get(
      '/prabencana/kencana',
      queryParameters: <String, dynamic>{
        'per_page': perPage,
        if (subdistrictId != null) 'subdistrict_id': subdistrictId,
        if (status != null && status.isNotEmpty) 'status': status,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return _extractItems(response.data)
        .map(PrabencanaKencana.fromJson)
        .toList();
  }

  Future<PrabencanaKencana> saveKencana({
    int? id,
    required int subdistrictId,
    required String activityName,
    required String desc,
    required String status,
  }) async {
    final payload = <String, dynamic>{
      'subdistrict_id': subdistrictId,
      'activity_name': activityName,
      'desc': desc,
      'status': status,
    };

    final response = id == null
        ? await _api.post('/prabencana/kencana', data: payload)
        : await _api.put('/prabencana/kencana/$id', data: payload);

    final body = response.data as Map<String, dynamic>;
    return PrabencanaKencana.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> deleteKencana(int id) async {
    await _api.delete('/prabencana/kencana/$id');
  }

  // --------------------------------------------------------------------------
  // PESTANA (GET, POST, PUT, DELETE)
  // --------------------------------------------------------------------------

  Future<List<PrabencanaPestana>> fetchPestanas({
    int? subdistrictId,
    int? villageId,
    String? status,
    String? search,
    int perPage = 50,
  }) async {
    final response = await _api.get(
      '/prabencana/pestana',
      queryParameters: <String, dynamic>{
        'per_page': perPage,
        if (subdistrictId != null) 'subdistrict_id': subdistrictId,
        if (villageId != null) 'village_id': villageId,
        if (status != null && status.isNotEmpty) 'status': status,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return _extractItems(response.data)
        .map(PrabencanaPestana.fromJson)
        .toList();
  }

  Future<PrabencanaPestana> savePestana({
    int? id,
    required int subdistrictId,
    required int villageId,
    required String name,
    required String address,
    required String contact,
    required String description,
    required String status,
  }) async {
    final payload = <String, dynamic>{
      'subdistrict_id': subdistrictId,
      'village_id': villageId,
      'name': name,
      'address': address,
      'contact': contact,
      'description': description,
      'status': status,
    };

    final response = id == null
        ? await _api.post('/prabencana/pestana', data: payload)
        : await _api.put('/prabencana/pestana/$id', data: payload);

    final body = response.data as Map<String, dynamic>;
    return PrabencanaPestana.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> deletePestana(int id) async {
    await _api.delete('/prabencana/pestana/$id');
  }

  // --------------------------------------------------------------------------
  // SPAB (GET, POST/PUT Multipart dokumen_spab, DELETE)
  // --------------------------------------------------------------------------

  Future<List<PrabencanaSpab>> fetchSpabs({
    int? subdistrictId,
    int? villageId,
    String? status,
    String? search,
    int perPage = 50,
  }) async {
    final response = await _api.get(
      '/prabencana/spab',
      queryParameters: <String, dynamic>{
        'per_page': perPage,
        if (subdistrictId != null) 'subdistrict_id': subdistrictId,
        if (villageId != null) 'village_id': villageId,
        if (status != null && status.isNotEmpty) 'status': status,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return _extractItems(response.data).map(PrabencanaSpab.fromJson).toList();
  }

  Future<PrabencanaSpab> saveSpab({
    int? id,
    required int subdistrictId,
    required int villageId,
    required String name,
    required String address,
    required String desc,
    String? youtubeUrl,
    required String institution,
    required String levelEducation,
    required String status,
    String? tanggalPelaksanaan,
    int jumlahSiswa = 0,
    int jumlahGuru = 0,
    int jumlahTenagaKependidikan = 0,
    String? dokumenSpabPath,
    Uint8List? dokumenSpabBytes,
    String? dokumenSpabName,
  }) async {
    final map = <String, dynamic>{
      'subdistrict_id': subdistrictId,
      'village_id': villageId,
      'name': name,
      'address': address,
      'desc': desc,
      if (youtubeUrl != null && youtubeUrl.isNotEmpty)
        'youtube_url': youtubeUrl,
      'institution': institution,
      'level_education': levelEducation,
      'status': status,
      if (tanggalPelaksanaan != null && tanggalPelaksanaan.isNotEmpty)
        'tanggal_pelaksanaan': tanggalPelaksanaan,
      'jumlah_siswa': jumlahSiswa,
      'jumlah_guru': jumlahGuru,
      'jumlah_tenaga_kependidikan': jumlahTenagaKependidikan,
    };

    var hasFile = false;
    if (dokumenSpabBytes != null && dokumenSpabBytes.isNotEmpty) {
      hasFile = true;
      map['dokumen_spab'] = MultipartFile.fromBytes(
        dokumenSpabBytes,
        filename: (dokumenSpabName != null && dokumenSpabName.isNotEmpty)
            ? dokumenSpabName
            : 'dokumen_spab.pdf',
      );
    } else if (dokumenSpabPath != null && dokumenSpabPath.isNotEmpty) {
      hasFile = true;
      map['dokumen_spab'] = await MultipartFile.fromFile(
        dokumenSpabPath,
        filename: dokumenSpabPath.split(RegExp(r'[/\\]')).last,
      );
    }

    final payload = hasFile ? FormData.fromMap(map) : map;
    final endpoint = id == null ? '/prabencana/spab' : '/prabencana/spab/$id';

    // routes/api.php menyediakan POST /prabencana/spab/{id} untuk multipart update
    final response = await _api.post(endpoint, data: payload);
    final body = response.data as Map<String, dynamic>;
    return PrabencanaSpab.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> deleteSpab(int id) async {
    await _api.delete('/prabencana/spab/$id');
  }
}
