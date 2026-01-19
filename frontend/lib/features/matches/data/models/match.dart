class TournamentMatch {
  final String id;
  final MatchTeam homeTeam;
  final MatchTeam awayTeam;
  final DateTime startTime;
  final String status;
  final int? homeScore;
  final int? awayScore;
  final String tournamentId;

  TournamentMatch({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    required this.startTime,
    required this.status,
    this.homeScore,
    this.awayScore,
    required this.tournamentId,
  });

  factory TournamentMatch.fromJson(Map<String, dynamic> json) {
    // Handle if homeTeam is string or object.
    // If backend changed to return entities, it's object.
    // If repo code was String homeTeam, then it was incorrect for Admin UI that expects .name

    return TournamentMatch(
      id: json['id'],
      homeTeam: _parseTeam(json['homeTeam']),
      awayTeam: _parseTeam(json['awayTeam']),
      startTime: DateTime.parse(json['startTime']),
      status: json['status'],
      homeScore: json['homeScore'],
      awayScore: json['awayScore'],
      tournamentId: json['tournamentId'],
    );
  }

  static MatchTeam _parseTeam(dynamic input) {
    if (input == null) return MatchTeam(id: '', name: 'Unknown Team');

    if (input is Map<String, dynamic>) {
      return MatchTeam(id: input['id'] ?? '', name: input['name'] ?? 'Unknown');
    }

    if (input is String) {
      return MatchTeam(id: input, name: 'Team $input');
    }

    return MatchTeam(id: '', name: 'Unknown Team');
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'homeScore': homeScore,
      'awayScore': awayScore,
      'status': status,
      // ... partial
    };
  }
}

class MatchTeam {
  final String id;
  final String name;
  MatchTeam({required this.id, required this.name});
}
