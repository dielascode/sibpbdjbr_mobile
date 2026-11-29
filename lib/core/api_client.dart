import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiClient {
  // Chrome/Windows pakai 127.0.0.1, emulator Android pakai 10.0.2.2
  static String get baseUrl {
    if (kIsWeb) return 'http://127.0.0.1:8000/api/v1';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://127.0.0.1:8000/api/v1';
  }

  static String? _token;
  static String? get token => _token;

static Future<void> loadToken() async {
  _token = GetStorage().read('token');
}

static Future<void> _saveToken(String? t) async {
  _token = t;
  if (t == null) {
    await GetStorage().remove('token');
  } else {
    await GetStorage().write('token', t);
  }
}

  static Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  // Baca respons Laravel; kalau gagal, lempar pesan error yang jelas
  static Map<String, dynamic> _handle(http.Response res) {
    Map<String, dynamic> body = {};
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {}

    if (res.statusCode >= 200 && res.statusCode < 300) return body;

    throw ApiException(
      body['message']?.toString() ?? 'Terjadi kesalahan (${res.statusCode})',
      res.statusCode,
    );
  }

  static Future<Map<String, dynamic>> get(String path) async {
    final res = await http.get(Uri.parse('$baseUrl$path'), headers: _headers);
    return _handle(res);
  }

  static Future<Map<String, dynamic>> post(
      String path, Map<String, dynamic> body) async {
    final res = await http.post(Uri.parse('$baseUrl$path'),
        headers: _headers, body: jsonEncode(body));
    return _handle(res);
  }

  static Future<Map<String, dynamic>> put(
      String path, Map<String, dynamic> body) async {
    final res = await http.put(Uri.parse('$baseUrl$path'),
        headers: _headers, body: jsonEncode(body));
    return _handle(res);
  }

  static Future<Map<String, dynamic>> delete(String path) async {
    final res =
        await http.delete(Uri.parse('$baseUrl$path'), headers: _headers);
    return _handle(res);
  }

  // Login: simpan token dari Laravel
  static Future<void> login(String email, String password) async {
    final res = await post('/login', {'email': email, 'password': password});
    // Token bisa ada di res['data']['token'] atau langsung di res['token']
    final data = (res['data'] ?? res) as Map<String, dynamic>;
    final t = data['token'] as String?;
    if (t == null) throw ApiException('Token tidak ditemukan di respons login');
    await _saveToken(t);
  }

  static Future<void> logout() async {
    try {
      await post('/logout', {});
    } catch (_) {}
    await _saveToken(null);
  }
}