import '../../../../core/network/api_client.dart';

class Squad {
  final String id;
  final String name;
  final String code;
  final String tournamentId;
  final String? captainId;
  final bool isPublic;

  final List<SquadMember>? members; // Made nullable for backward compatibility

  Squad({
    required this.id,
    required this.name,
    required this.code,
    required this.tournamentId,
    this.captainId,
    this.isPublic = false,
    this.members,
  });

  factory Squad.fromJson(Map<String, dynamic> json) {
    return Squad(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      tournamentId: json['tournamentId'],
      captainId: json['captainId'],
      isPublic: json['isPublic'] ?? false,
      members: json['members'] != null
          ? (json['members'] as List)
                .map((e) => SquadMember.fromJson(e))
                .toList()
          : [],
    );
  }
}

class SquadMember {
  final String id;
  final String userId;
  final String role;
  final SquadUser? user;

  SquadMember({
    required this.id,
    required this.userId,
    required this.role,
    this.user,
  });

  factory SquadMember.fromJson(Map<String, dynamic> json) {
    return SquadMember(
      id: json['id'],
      userId: json['userId'],
      role: json['role'],
      user: json['user'] != null ? SquadUser.fromJson(json['user']) : null,
    );
  }
}

class SquadUser {
  final String id;
  final String displayName;
  final String? photoUrl;
  final int totalPoints;

  SquadUser({
    required this.id,
    required this.displayName,
    this.photoUrl,
    this.totalPoints = 0,
  });

  factory SquadUser.fromJson(Map<String, dynamic> json) {
    // Check for nested stats object or direct points field
    int points = 0;
    if (json['stats'] != null && json['stats']['totalPoints'] != null) {
      points = json['stats']['totalPoints'];
    } else if (json['totalPoints'] != null) {
      points = json['totalPoints'];
    }

    return SquadUser(
      id: json['id'],
      displayName: json['displayName'] ?? 'Unknown',
      photoUrl: json['photoUrl'],
      totalPoints: points,
    );
  }
}

class SquadsRepository {
  final ApiClient _apiClient;

  SquadsRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<Squad> createSquad(
    String name,
    String tournamentId, {
    bool isPublic = false,
  }) async {
    final response = await _apiClient.post('/squads', {
      'name': name,
      'tournamentId': tournamentId,
      'isPublic': isPublic,
    });
    return Squad.fromJson(response);
  }

  Future<Squad> joinSquad(String code) async {
    final response = await _apiClient.post('/squads/join', {'code': code});
    return Squad.fromJson(response);
  }

  Future<List<Squad>> getMySquads() async {
    final response = await _apiClient.get('/squads/me');
    if (response is! List) return [];
    return response.map((e) => Squad.fromJson(e)).toList();
  }

  Future<List<Squad>> getPublicSquads() async {
    final response = await _apiClient.get('/squads/public');
    if (response is! List) return [];
    return response.map((e) => Squad.fromJson(e)).toList();
  }

  Future<void> leaveSquad(String squadId) async {
    // Mock implementation until backend endpoint is confirmed
    await Future.delayed(const Duration(seconds: 1));
  }

  Future<void> removeMember(String squadId, String userId) async {
    // Mock implementation until backend endpoint is confirmed
    await Future.delayed(const Duration(seconds: 1));
  }
}
