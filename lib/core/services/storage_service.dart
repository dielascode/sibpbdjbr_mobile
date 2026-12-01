import 'package:get_storage/get_storage.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';

  final GetStorage _storage = GetStorage();

  Future<void> saveToken(String token) async {
    await _storage.write(_tokenKey, token);
  }

  String? getToken() {
    return _storage.read<String>(_tokenKey);
  }

  Future<void> removeToken() async {
    await _storage.remove(_tokenKey);
  }

  bool get isLoggedIn {
    final token = getToken();
    return token != null && token.isNotEmpty;
  }
}
