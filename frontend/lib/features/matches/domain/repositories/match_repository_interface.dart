import '../../data/models/match.dart';
import '../../data/models/match_dtos.dart';

abstract class IMatchRepository {
  Future<List<TournamentMatch>> getMatches(String tournamentId);

  Future<void> predictMatch(
    String matchId,
    int homeScore,
    int awayScore, {
    bool isJoker = false,
  });

  Future<TournamentMatch> createMatch(
    String tournamentId,
    String homeTeamId,
    String awayTeamId,
    DateTime startTime,
  );

  Future<void> updateMatchResult(
    String matchId,
    int homeScore,
    int awayScore,
    String status,
  );

  Future<void> updateMatch(String matchId, UpdateMatchDto data);
}
