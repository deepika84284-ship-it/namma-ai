import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'auth_service.dart';

/// Top-level background message handler required by Firebase Cloud Messaging.
@pragma('vm:entry-point')
Future<void> nammaFirebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('FCM background Firebase init skipped: $e');
  }
  debugPrint(
    'FCM background message: ${message.messageId} | '
    'title=${message.notification?.title}',
  );
}

/// Firebase Cloud Messaging (FCM) integration for Namma AI.
class NammaFcmService {
  static bool _initialized = false;
  static String? _currentToken;
  static StreamSubscription<String>? _tokenRefreshSub;
  static StreamSubscription<RemoteMessage>? _foregroundMessageSub;
  static StreamSubscription<RemoteMessage>? _messageOpenedAppSub;
  static StreamSubscription<User?>? _authStateSub;

  static bool get isInitialized => _initialized;
  static String? get currentToken => _currentToken;

  /// Initializes Firebase Core and Firebase Cloud Messaging safely.
  /// Never throws so offline mode, tests, and existing UI stay intact.
  static Future<bool> initialize({
    void Function(RemoteMessage message)? onForegroundMessage,
    void Function(RemoteMessage message)? onNotificationOpened,
  }) async {
    if (_initialized) return true;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
    } catch (e) {
      debugPrint('Firebase Core init skipped: $e');
      return false;
    }

    try {
      FirebaseMessaging.onBackgroundMessage(
        nammaFirebaseMessagingBackgroundHandler,
      );

      final messaging = FirebaseMessaging.instance;

      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('FCM permission status: ${settings.authorizationStatus}');

      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      _foregroundMessageSub ??=
          FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint(
          'FCM foreground message: ${message.messageId} | '
          'title=${message.notification?.title} | '
          'body=${message.notification?.body}',
        );
        onForegroundMessage?.call(message);
      });

      _messageOpenedAppSub ??=
          FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('FCM notification opened app: ${message.messageId}');
        onNotificationOpened?.call(message);
      });

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('FCM initial message: ${initialMessage.messageId}');
        onNotificationOpened?.call(initialMessage);
      }

      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        _currentToken = token;
        debugPrint('FCM device token retrieved.');
        await saveTokenToSupabase(token);
      }

      _tokenRefreshSub ??= messaging.onTokenRefresh.listen((newToken) async {
        _currentToken = newToken;
        debugPrint('FCM device token refreshed.');
        await saveTokenToSupabase(newToken);
      });

      _authStateSub ??=
          NammaAuthService.authStateChanges.listen((User? user) async {
        if (user != null && _currentToken != null) {
          await saveTokenToSupabase(_currentToken);
        }
      });

      _initialized = true;
      return true;
    } catch (e) {
      debugPrint('FCM setup skipped: $e');
      return false;
    }
  }

  /// Caches the FCM device token locally (Supabase removed; handled via Firebase/Python backend).
  static Future<bool> saveTokenToSupabase([String? tokenOverride]) async {
    final token = tokenOverride ?? _currentToken;
    return token != null && token.isNotEmpty;
  }

  static String _detectPlatform() {
    if (kIsWeb) return 'web';
    if (defaultTargetPlatform == TargetPlatform.iOS) return 'ios';
    return 'android';
  }
}
