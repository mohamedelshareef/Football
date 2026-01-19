import '../../../../core/network/api_client.dart';
import '../models/tournament.dart';

class TournamentsRepository {
  final ApiClient _apiClient;

  TournamentsRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<List<Tournament>> getTournaments() async {
    final response = await _apiClient.get('/tournaments');
    return (response as List).map((e) => Tournament.fromJson(e)).toList();
  }

  Future<Tournament> createTournament(
    String name,
    String startDate,
    String endDate,
  ) async {
    final response = await _apiClient.post('/tournaments', {
      'name': name,
      'startDate': startDate,
      'endDate': endDate,
      'isActive': true,
    });
    return Tournament.fromJson(response);
  }

  Future<Tournament> updateTournament(Tournament tournament) async {
    final response = await _apiClient.put(
      '/tournaments/${tournament.id}',
      tournament.toJson(),
    );
    return Tournament.fromJson(response);
  }

  Future<void> deleteTournament(String id) async {
    await _apiClient.delete('/tournaments/$id');
  }
}
