import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';

/// Background isolate handler. Must be a top-level / static function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Intentionally light: the OS renders the notification; deep-link routing
  // happens from `onMessageOpenedApp` when the app is resumed.
  debugPrint('BG message: ${message.messageId}');
}

/// Wraps Firebase Cloud Messaging. No-ops in mock mode so the app runs without
/// a Firebase project; wire it up by flipping [AppConstants.useMockBackend].
class NotificationService {
  NotificationService({FirebaseMessaging? messaging}) : _injected = messaging;

  // Lazy so `FirebaseMessaging.instance` is never touched on the mock backend.
  final FirebaseMessaging? _injected;
  FirebaseMessaging get _messaging => _injected ?? FirebaseMessaging.instance;

  final _tapController = StreamController<RemoteMessage>.broadcast();

  /// Emits when the user taps a notification that should open a screen.
  Stream<RemoteMessage> get onNotificationTap => _tapController.stream;

  String? fcmToken;

  Future<void> init() async {
    if (AppConstants.useMockBackend) return;

    await _messaging.requestPermission(alert: true, badge: true, sound: true);
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    fcmToken = await _messaging.getToken();
    _messaging.onTokenRefresh.listen((t) => fcmToken = t);

    final initial = await _messaging.getInitialMessage();
    if (initial != null) _tapController.add(initial);

    FirebaseMessaging.onMessageOpenedApp.listen(_tapController.add);
    FirebaseMessaging.onMessage.listen((message) {
      // Foreground: an in-app banner could be shown here.
      debugPrint('FG message: ${message.notification?.title}');
    });
  }

  Future<void> subscribeToBroadcasts() async {
    if (AppConstants.useMockBackend) return;
    await _messaging.subscribeToTopic('all_customers');
  }

  void dispose() => _tapController.close();
}
