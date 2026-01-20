import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/network/api_client.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    try {
      final client = context.read<ApiClient>();
      final response = await client.get('/notifications');
      if (response is List) {
        setState(() {
          _notifications = response
              .map((e) => e as Map<String, dynamic>)
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _markAsRead(String id) async {
    try {
      final client = context.read<ApiClient>();
      await client.patch('/notifications/$id/read', {});
      // Update local state
      setState(() {
        final index = _notifications.indexWhere((n) => n['id'] == id);
        if (index != -1) {
          _notifications[index]['isRead'] = true;
        }
      });
    } catch (e) {
      debugPrint('Error marking read: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => context.go('/'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final note = _notifications[index];
                return _buildNotificationItem(note);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No notifications yet',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> note) {
    final isRead = note['isRead'] == true;
    final createdAt = DateTime.tryParse(note['createdAt']) ?? DateTime.now();

    return Container(
      color: isRead ? Colors.transparent : Colors.blue.withValues(alpha: 0.05),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isRead ? Colors.grey[200] : Colors.blue[100],
          child: Icon(
            _getIconForType(note['type']),
            color: isRead ? Colors.grey : Colors.blue,
          ),
        ),
        title: Text(
          note['title'],
          style: TextStyle(
            fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(note['body']),
            const SizedBox(height: 4),
            Text(
              DateFormat.MMMEd().add_jm().format(createdAt),
              style: TextStyle(fontSize: 10, color: Colors.grey[500]),
            ),
          ],
        ),
        onTap: () {
          if (!isRead) _markAsRead(note['id']);
          // Optional: Navigate based on type
        },
      ),
    );
  }

  IconData _getIconForType(String? type) {
    switch (type) {
      case 'ALERT':
        return Icons.warning_amber_rounded;
      case 'PRIZE':
        return Icons.emoji_events;
      case 'MATCH':
        return Icons.sports_soccer;
      default:
        return Icons.info_outline;
    }
  }
}
