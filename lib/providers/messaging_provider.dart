import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../core/services/messaging_service.dart';
import '../core/services/notification_service.dart';

class MessagingProvider extends ChangeNotifier {
  MessagingProvider({
    MessagingService? messagingService,
    NotificationService? notificationService,
  })  : _messagingService = messagingService ?? MessagingService(),
        _notificationService = notificationService ?? NotificationService();

  final MessagingService _messagingService;
  final NotificationService _notificationService;

  NotificationSettings? settings;
  String? token;
  String? lastMessageTitle;
  String? errorMessage;
  bool initialized = false;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;

  Future<void> initialize() async {
    if (initialized) {
      return;
    }

    try {
      settings = await _messagingService.requestPermission();
      token = await _messagingService.getToken();
      if (token != null) {
        await _notificationService.syncDeviceToken(token!);
      }
      _foregroundSubscription =
          _messagingService.foregroundMessages().listen((message) {
        lastMessageTitle =
            message.notification?.title ?? 'Foreground notification received';
        _notificationService.createNotification(
          title: message.notification?.title ?? 'New message received',
          body: message.notification?.body ??
              'A new Firebase message arrived while you were active.',
          type: 'push',
        );
        notifyListeners();
      });
      initialized = true;
      errorMessage = null;
    } catch (error) {
      errorMessage =
          'Firebase Messaging setup needs a supported device or web target: $error';
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _foregroundSubscription?.cancel();
    super.dispose();
  }
}
