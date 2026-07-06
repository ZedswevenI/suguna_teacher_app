import 'dart:developer' as developer;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

/// Must be a top-level (or static) function — this is the entry point Dart
/// calls in its own background isolate when a push arrives while the app is
/// backgrounded/terminated. Keep it light: no GetX/UI access here.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  developer.log(
    'Background message received: ${message.messageId} data=${message.data}',
    name: 'NotificationService',
  );
}

/// Wires up Firebase Cloud Messaging: permission request, token retrieval,
/// foreground notification display (via flutter_local_notifications, since
/// FCM does not show a system banner while the app is in the foreground),
/// and tap handling for background/terminated launches.
class NotificationService {
  static NotificationService get instance =>
      Get.isRegistered<NotificationService>() ? Get.find<NotificationService>() : Get.put(NotificationService());

  /// Matches the backend's `android.notification.channelId: 'default'`.
  static const _androidChannel = AndroidNotificationChannel(
    'default',
    'General Notifications',
    description: 'General app notifications',
    importance: Importance.high,
  );

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  /// Called once after `Firebase.initializeApp()`, before/around `runApp()`.
  Future<void> initialize() async {
    await _initLocalNotifications();

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    developer.log('Permission status: ${settings.authorizationStatus}', name: 'NotificationService');

    // iOS: show banners while the app is in the foreground too (matches the
    // backend's apns.payload.aps.sound/badge config).
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    await _logToken();
    _messaging.onTokenRefresh.listen((token) {
      developer.log('FCM token refreshed: $token', name: 'NotificationService');
    });

    // App in foreground when the push arrives.
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // App was backgrounded and the user tapped the system notification.
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // App was terminated and launched by tapping the system notification.
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  Future<void> _initLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _localNotifications.initialize(
      settings: const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (response) {
        // User tapped the locally-shown (foreground) notification.
        developer.log('Local notification tapped: ${response.payload}', name: 'NotificationService');
      },
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);
  }

  void _handleForegroundMessage(RemoteMessage message) {
    developer.log(
      'Foreground message received: ${message.messageId} data=${message.data}',
      name: 'NotificationService',
    );
    final notification = message.notification;
    if (notification == null) return;
    _localNotifications.show(id: message.hashCode,body: notification.body,title: notification.title,notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        _androidChannel.id,
        _androidChannel.name,
        channelDescription: _androidChannel.description,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    ));
  }

  /// Fired when a notification is tapped (background or cold-start launch).
  /// Routing isn't wired up yet — the backend's `data` payload shape isn't
  /// finalized. Capture/log it here; add navigation once the payload schema
  /// (e.g. `type`/`id`) is confirmed.
  void _handleNotificationTap(RemoteMessage message) {
    developer.log(
      'Notification tapped: ${message.messageId} data=${message.data}',
      name: 'NotificationService',
    );
  }

  Future<String?> _logToken() async {
    final token = await _messaging.getToken();
    developer.log('FCM token: $token', name: 'NotificationService');
    if (kDebugMode) {
      // ignore: avoid_print
      print('FCM TOKEN: $token');
    }
    return token;
  }

  /// Returns the current device's FCM token. Used by [AuthController.login]
  /// to print the token after a successful login so it can be copied into
  /// Postman while the backend registration endpoint is being built.
  Future<String?> getToken() => _messaging.getToken();
}
