import '../../../../core/network/api_client.dart';
import '../models/match.dart';
import '../models/match_dtos.dart';

import '../../domain/repositories/match_repository_interface.dart';

// Match class moved to features/matches/data/models/match.dart

class MatchesRepository implements IMatchRepository {
  final ApiClient _apiClient;

  MatchesRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<List<TournamentMatch>> getMatches(String tournamentId) async {
    final response = await _apiClient.get(
      '/matches?tournamentId=$tournamentId',
    );
    if (response is! List) return [];
    return response.map((e) => TournamentMatch.fromJson(e)).toList();
  }

  Future<void> predictMatch(
    String matchId,
    int homeScore,
    int awayScore, {
    bool isJoker = false,
  }) async {
    await _apiClient.post('/predictions', {
      'matchId': matchId,
      'homeScore': homeScore,
      'awayScore': awayScore,
      'isJoker': isJoker,
    });
  }

  Future<TournamentMatch> createMatch(
    String tournamentId,
    String homeTeamId,
    String awayTeamId,
    DateTime startTime,
  ) async {
    final response = await _apiClient.post('/matches', {
      'tournamentId': tournamentId,
      'homeTeam': homeTeamId, // Using the string passed as ID
      'awayTeam': awayTeamId,
      'startTime': startTime.toIso8601String(),
      'status': 'SCHEDULED',
    });
    return TournamentMatch.fromJson(response);
  }

  Future<void> updateMatchResult(
    String matchId,
    int homeScore,
    int awayScore,
    String status,
  ) async {
    await _apiClient.patch('/matches/$matchId/result', {
      'homeScore': homeScore,
      'awayScore': awayScore,
      'status': status,
    });
  }

  Future<void> updateMatch(String matchId, UpdateMatchDto data) async {
    await _apiClient.patch('/matches/$matchId', data.toJson());
  }
}
