import '../../../../core/network/api_client.dart';
import '../../../auth/data/models/user.dart';

class AdminUsersRepository {
  final ApiClient _apiClient;

  AdminUsersRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<List<User>> getAllUsers() async {
    final response = await _apiClient.get('/users');
    return (response as List).map((e) => User.fromJson(e)).toList();
  }

  Future<void> updateUserRole(String userId, String role) async {
    await _apiClient.patch('/users/$userId/role', {'role': role});
  }
}
