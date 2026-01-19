class UpdateMatchDto {
  final String? homeTeamName;
  final String? awayTeamName;
  final DateTime? startTime;
  final int? homeScore;
  final int? awayScore;
  final String? status;

  UpdateMatchDto({
    this.homeTeamName,
    this.awayTeamName,
    this.startTime,
    this.homeScore,
    this.awayScore,
    this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      if (homeTeamName != null) 'homeTeam': {'name': homeTeamName},
      if (awayTeamName != null) 'awayTeam': {'name': awayTeamName},
      if (startTime != null) 'startTime': startTime!.toIso8601String(),
      if (homeScore != null) 'homeScore': homeScore,
      if (awayScore != null) 'awayScore': awayScore,
      if (status != null) 'status': status,
    };
  }
}
