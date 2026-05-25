import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/notification_model.dart';
import '../../providers/messaging_provider.dart';
import '../../providers/notifications_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool pushNotifications = true;
  bool emailAutomation = false;
  bool candidateAlerts = true;

  @override
  Widget build(BuildContext context) {
    final messagingProvider = context.watch<MessagingProvider>();
    final notificationsProvider = context.watch<NotificationsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: pushNotifications,
                  onChanged: (value) =>
                      setState(() => pushNotifications = value),
                  title: const Text('Push notifications'),
                  subtitle: const Text(
                      'Starter toggle for Firebase Cloud Messaging.'),
                ),
                SwitchListTile(
                  value: candidateAlerts,
                  onChanged: (value) => setState(() => candidateAlerts = value),
                  title: const Text('Candidate alerts'),
                  subtitle: const Text(
                      'Prepare follow-up notifications for shortlisted profiles.'),
                ),
                SwitchListTile(
                  value: emailAutomation,
                  onChanged: (value) => setState(() => emailAutomation = value),
                  title: const Text('Email automation'),
                  subtitle: const Text(
                      'Placeholder for Phase 2 automation workflows.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Firebase Messaging',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Text(
                      'Permission: ${messagingProvider.settings?.authorizationStatus.name ?? 'not requested'}'),
                  const SizedBox(height: 8),
                  SelectableText(
                    messagingProvider.token ??
                        'FCM token not available on this device yet.',
                    style: const TextStyle(fontSize: 13),
                  ),
                  if (messagingProvider.errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      messagingProvider.errorMessage!,
                      style: const TextStyle(color: Colors.orange),
                    ),
                  ],
                  if (messagingProvider.lastMessageTitle != null) ...[
                    const SizedBox(height: 12),
                    Text(
                        'Last foreground message: ${messagingProvider.lastMessageTitle}'),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          StreamBuilder<List<NotificationModel>>(
            stream: notificationsProvider.notificationsStream,
            builder: (context, snapshot) {
              final notifications =
                  snapshot.data ?? const <NotificationModel>[];
              final unreadCount =
                  notifications.where((item) => !item.isRead).length;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Notifications Center',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                          ),
                          TextButton(
                            onPressed: notificationsProvider.isUpdating
                                ? null
                                : notificationsProvider.markAllAsRead,
                            child: Text('Mark all read ($unreadCount)'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (notifications.isEmpty)
                        const Text(
                            'No notifications yet. Jobs, candidates, interviews, and AI analysis will appear here.')
                      else
                        ...notifications.take(6).map(
                              (item) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  item.isRead
                                      ? Icons.notifications_none_rounded
                                      : Icons.notifications_active_rounded,
                                  color: item.isRead
                                      ? Colors.grey
                                      : const Color(0xFF4154F1),
                                ),
                                title: Text(item.title),
                                subtitle: Text(item.body),
                                trailing: item.isRead
                                    ? null
                                    : TextButton(
                                        onPressed: () => notificationsProvider
                                            .markAsRead(item.id),
                                        child: const Text('Read'),
                                      ),
                              ),
                            ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Recommended Firebase Services',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 12),
                  Text(
                      'Auth, Firestore, Storage, Messaging, Functions, Hosting, Analytics'),
                  SizedBox(height: 20),
                  Text(
                    'Next Integrations',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 12),
                  Text(
                      'LinkedIn Jobs API, Zoom API, Google Meet API, OpenAI API, Gemini API, WhatsApp Business API'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
