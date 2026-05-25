import 'package:firebase_messaging/firebase_messaging.dart';

class MessagingService {
  MessagingService({FirebaseMessaging? firebaseMessaging})
      : _firebaseMessaging = firebaseMessaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _firebaseMessaging;

  Future<NotificationSettings> requestPermission() {
    return _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<String?> getToken() {
    return _firebaseMessaging.getToken();
  }

  Stream<RemoteMessage> foregroundMessages() {
    return FirebaseMessaging.onMessage;
  }
}
