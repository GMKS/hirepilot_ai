import 'package:flutter/foundation.dart';

import '../core/services/notification_service.dart';
import '../models/notification_model.dart';

class NotificationsProvider extends ChangeNotifier {
  NotificationsProvider({NotificationService? notificationService})
      : _notificationService = notificationService ?? NotificationService();

  final NotificationService _notificationService;

  bool isUpdating = false;

  Stream<List<NotificationModel>> get notificationsStream =>
      _notificationService.getNotifications();

  Future<void> markAsRead(String notificationId) async {
    isUpdating = true;
    notifyListeners();

    try {
      await _notificationService.markAsRead(notificationId);
    } finally {
      isUpdating = false;
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    isUpdating = true;
    notifyListeners();

    try {
      await _notificationService.markAllAsRead();
    } finally {
      isUpdating = false;
      notifyListeners();
    }
  }
}
