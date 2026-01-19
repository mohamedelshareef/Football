import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/network/api_client.dart';
import '../models/user.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage;

  AuthRepository({ApiClient? apiClient, FlutterSecureStorage? storage})
    : _apiClient = apiClient ?? ApiClient(),
      _storage = storage ?? const FlutterSecureStorage();

  Future<void> requestOtp(String phone) async {
    await _apiClient.post('/auth/otp', {'phone': phone});
  }

  Future<String> verifyOtp(String phone, String code) async {
    final response = await _apiClient.post('/auth/verify', {
      'phone': phone,
      'code': code,
    });
    final token = response['accessToken'];
    await _storage.write(key: 'jwt_token', value: token);
    return token;
  }

  Future<User> getProfile() async {
    final response = await _apiClient.get('/users/me');
    return User.fromJson(response);
  }

  Future<User> updateProfile(String displayName, String avatarUrl) async {
    final response = await _apiClient.patch('/users/me', {
      'displayName': displayName,
      'avatarUrl': avatarUrl,
    });
    return User.fromJson(response);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'jwt_token');
  }

  Future<void> logout() async {
    await _storage.delete(key: 'jwt_token');
  }
}
