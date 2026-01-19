import '../../../../core/network/api_client.dart';

class Squad {
  final String id;
  final String name;
  final String code;
  final String tournamentId;
  final String? captainId;
  final bool isPublic;

  Squad({
    required this.id,
    required this.name,
    required this.code,
    required this.tournamentId,
    this.captainId,
    this.isPublic = false,
  });

  factory Squad.fromJson(Map<String, dynamic> json) {
    return Squad(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      tournamentId: json['tournamentId'],
      captainId: json['captainId'],
      isPublic: json['isPublic'] ?? false,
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
}
