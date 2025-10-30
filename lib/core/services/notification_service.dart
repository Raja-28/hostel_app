import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  Future<void> initNotifications() async {
    // Request permission from the user (for iOS and web)
    await _fcm.requestPermission();

    // Get the unique FCM token for this device
    final fcmToken = await _fcm.getToken();
    if (kDebugMode) {
      print('FCM Token: $fcmToken');
    }
    // TODO: Send this token to your PHP backend to save it with the warden's user record.

    // --- Handle incoming messages ---

    // 1. When the app is terminated and opened from a notification
    FirebaseMessaging.instance.getInitialMessage().then(_handleMessage);

    // 2. When the app is in the foreground
    FirebaseMessaging.onMessage.listen(_handleMessage);

    // 3. When the app is in the background and opened from a notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);
  }

  void _handleMessage(RemoteMessage? message) {
    if (message == null) return;

    // This is where you would handle the notification.
    // For example, you could navigate to the request list screen.
    if (kDebugMode) {
      print('Received notification!');
      print('Title: ${message.notification?.title}');
      print('Body: ${message.notification?.body}');
      print('Payload: ${message.data}');
    }
  }
}