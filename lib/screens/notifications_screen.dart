import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/modern_ui.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<dynamic> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    final notifications = await ApiService.getNotifications();
    if (mounted) {
      setState(() {
        _notifications = notifications;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Notifications',
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: _fetchNotifications,
        ),
      ],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 64,
                    color: Colors.white.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No notifications currently',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final note = _notifications[index];
                final isNew = note['isRead'] == false;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildNotificationItem(
                    note['title'] ?? 'New Alert',
                    note['message'] ?? '',
                    isNew,
                  ),
                );
              },
            ),
    );
  }

  Widget _buildNotificationItem(String title, String time, bool isNew) {
    return GlassCard(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isNew
                ? Colors.green.withOpacity(0.2)
                : Colors.white.withOpacity(0.1),
          ),
          child: Icon(
            isNew ? Icons.notifications_active : Icons.notifications_none,
            color: isNew ? Colors.greenAccent : Colors.white70,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontWeight: isNew ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Text(
          time,
          style: TextStyle(color: Colors.white.withOpacity(0.6)),
        ),
        trailing: isNew
            ? const Icon(Icons.circle, size: 10, color: Colors.greenAccent)
            : null,
      ),
    );
  }
}
