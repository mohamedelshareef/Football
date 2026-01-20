import '../../../matches/data/models/match.dart';

class Prediction {
  final String id;
  final String userId;
  final String matchId;
  final int homeScore;
  final int awayScore;
  final bool isJoker;
  final DateTime createdAt;
  final DateTime updatedAt;
  final TournamentMatch?
  match; // Nullable in case relation missing, but backend update ensures it.

  Prediction({
    required this.id,
    required this.userId,
    required this.matchId,
    required this.homeScore,
    required this.awayScore,
    required this.isJoker,
    required this.createdAt,
    required this.updatedAt,
    this.match,
  });

  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      id: json['id'],
      userId: json['userId'],
      matchId: json['matchId'],
      homeScore: json['homeScore'],
      awayScore: json['awayScore'],
      isJoker: json['isJoker'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      match: json['match'] != null
          ? TournamentMatch.fromJson(json['match'])
          : null,
    );
  }
}
