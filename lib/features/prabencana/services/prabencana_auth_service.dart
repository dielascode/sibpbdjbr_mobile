import '../../../core/services/api_service.dart';
import '../models/models.dart';

class PrabencanaAuthService {
  final ApiService _api;

  PrabencanaAuthService(this._api);

  Future<({String token, PrabencanaUser user})> login({
    required String email,
    required String password,
    String deviceName = 'flutter-mobile',
  }) async {
    final response = await _api.post(
      '/login',
      data: {'email': email, 'password': password, 'device_name': deviceName},
    );

    final body = response.data as Map<String, dynamic>;
    final token = (body['token'] ?? '').toString();
    final user = PrabencanaUser.fromJson(body['user'] as Map<String, dynamic>);

    return (token: token, user: user);
  }

  Future<PrabencanaUser> me() async {
    final response = await _api.get('/me');
    final body = response.data as Map<String, dynamic>;
    return PrabencanaUser.fromJson(body['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await _api.post('/logout');
  }
}
