import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String phone;
  final String? displayName;
  final String? avatarUrl;
  final String role;
  final int? totalPoints;

  final List<dynamic>?
  squads; // Renamed from teams. Using dynamic for now to avoid circular deps.

  const User({
    required this.id,
    required this.phone,
    this.displayName,
    this.avatarUrl,
    required this.role,
    this.totalPoints,
    this.squads,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Parse memberships to get squads
    List<dynamic> parsedSquads = [];
    if (json['squadMemberships'] != null) {
      parsedSquads = (json['squadMemberships'] as List)
          .map((m) => m['squad'])
          .where((s) => s != null)
          .toList();
    }

    return User(
      id: json['id'],
      phone: json['phone'],
      displayName: json['displayName'],
      avatarUrl: json['avatarUrl'],
      role: json['role'] ?? 'USER',
      totalPoints: json['totalPoints'],
      squads: parsedSquads,
    );
  }

  @override
  List<Object?> get props => [
    id,
    phone,
    displayName,
    avatarUrl,
    role,
    totalPoints,
    squads,
  ];
}
