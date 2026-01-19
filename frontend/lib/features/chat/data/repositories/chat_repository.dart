import '../../../../core/network/api_client.dart';
import '../../../../features/auth/data/models/user.dart';

class ChatMessage {
  final String id;
  final String content;
  final String userId;
  final String teamId;
  final DateTime createdAt;
  final User? user;

  ChatMessage({
    required this.id,
    required this.content,
    required this.userId,
    required this.teamId,
    required this.createdAt,
    this.user,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      content: json['content'],
      userId: json['userId'] ?? json['user_id'],
      teamId: json['teamId'] ?? json['team_id'],
      createdAt: DateTime.parse(json['createdAt'] ?? json['created_at']),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
}

class ChatRepository {
  final ApiClient _apiClient;

  ChatRepository(this._apiClient);

  Future<List<ChatMessage>> getMessages(String teamId) async {
    try {
      final response = await _apiClient.get('/chats/$teamId/messages');
      if (response is! List) return [];
      return response.map((e) => ChatMessage.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load messages: $e');
    }
  }

  Future<ChatMessage> sendMessage(String teamId, String content) async {
    try {
      final response = await _apiClient.post('/chats/$teamId/messages', {
        'content': content,
      });
      return ChatMessage.fromJson(response);
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }
}
