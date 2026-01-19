import '../../../../core/network/api_client.dart';

class SupportTicket {
  final String id;
  final String subject;
  final String message;
  final String status;
  final DateTime createdAt;

  SupportTicket({
    required this.id,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['id'],
      subject: json['subject'],
      message: json['message'],
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class SupportRepository {
  final ApiClient _apiClient;

  SupportRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<void> createTicket(String subject, String message) async {
    await _apiClient.post('/support', {'subject': subject, 'message': message});
  }

  Future<List<SupportTicket>> getMyTickets() async {
    final response = await _apiClient.get('/support/me');
    return (response as List).map((e) => SupportTicket.fromJson(e)).toList();
  }

  // Admin methods
  Future<List<SupportTicket>> getAllTickets() async {
    final response = await _apiClient.get('/support');
    return (response as List).map((e) => SupportTicket.fromJson(e)).toList();
  }

  Future<void> updateTicketStatus(String id, String status) async {
    await _apiClient.patch('/support/$id/status', {'status': status});
  }
}
