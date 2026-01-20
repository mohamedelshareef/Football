class TournamentMatch {
  final String id;
  final MatchTeam homeTeam;
  final MatchTeam awayTeam;
  final DateTime startTime;
  final String status;
  final int? homeScore;
  final int? awayScore;
  final String tournamentId;
  final String? stage;

  TournamentMatch({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    required this.startTime,
    required this.status,
    this.homeScore,
    this.awayScore,
    required this.tournamentId,
    this.stage,
  });

  factory TournamentMatch.fromJson(Map<String, dynamic> json) {
    return TournamentMatch(
      id: json['id'],
      homeTeam: _parseTeam(json['homeTeam']),
      awayTeam: _parseTeam(json['awayTeam']),
      startTime: DateTime.parse(json['startTime']),
      status: json['status'],
      homeScore: json['homeScore'],
      awayScore: json['awayScore'],
      tournamentId: json['tournamentId'],
      stage: json['stage'],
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
      'stage': stage,
    };
  }
}

class MatchTeam {
  final String id;
  final String name;
  MatchTeam({required this.id, required this.name});
}
