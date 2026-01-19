class Tournament {
  final String id;
  final String name;
  final String? logoUrl;
  final String startDate;
  final String endDate;

  Tournament({
    required this.id,
    required this.name,
    this.logoUrl,
    required this.startDate,
    required this.endDate,
  });

  factory Tournament.fromJson(Map<String, dynamic> json) {
    return Tournament(
      id: json['id'],
      name: json['name'],
      logoUrl: json['logoUrl'],
      startDate: json['startDate'] ?? '2026-06-01', // Mock default
      endDate: json['endDate'] ?? '2026-07-15', // Mock default
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'logoUrl': logoUrl,
      'startDate': startDate,
      'endDate': endDate,
    };
  }

  Tournament copyWith({
    String? id,
    String? name,
    String? logoUrl,
    String? startDate,
    String? endDate,
  }) {
    return Tournament(
      id: id ?? this.id,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}
