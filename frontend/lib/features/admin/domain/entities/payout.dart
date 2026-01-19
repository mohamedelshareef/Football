class Payout {
  final String id;
  final String userId;
  final double amount;
  final String status;
  final DateTime requestedAt;
  final String? userDisplayName; // If populated

  Payout({
    required this.id,
    required this.userId,
    required this.amount,
    required this.status,
    required this.requestedAt,
    this.userDisplayName,
  });

  factory Payout.fromJson(Map<String, dynamic> json) {
    return Payout(
      id: json['id'],
      userId: json['userId'],
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      status: json['status'],
      requestedAt: DateTime.parse(json['requestedAt']),
      userDisplayName: json['user'] != null
          ? json['user']['displayName']
          : null,
    );
  }
}
