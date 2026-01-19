import '../../../../core/network/api_client.dart';
import '../../../auth/data/models/user.dart';

class LeaderboardRepository {
  final ApiClient _apiClient;

  LeaderboardRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<List<User>> getGlobalStandings() async {
    final response = await _apiClient.get('/leaderboards/users');
    return (response as List).map((e) => User.fromJson(e)).toList();
  }
}
