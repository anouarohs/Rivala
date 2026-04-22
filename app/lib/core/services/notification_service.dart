import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

/// Service responsible for FCM token management and notification handling
class NotificationService {
  NotificationService(this._ref) {
    _ref.listen(supabaseSessionProvider, (previous, next) {
      final previousSession = previous?.valueOrNull;
      final nextSession = next.valueOrNull;
      if (previousSession?.accessToken != nextSession?.accessToken &&
          nextSession != null) {
        _updateToken();
      }
    });
  }

  final Ref _ref;
  final _fcm = FirebaseMessaging.instance;

  Future<void> initialize() async {
    final settings = await _fcm.requestPermission();

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      await _updateToken();
      FirebaseMessaging.instance.onTokenRefresh.listen(_saveTokenToSupabase);

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('FCM: Foreground message: ${message.notification?.title}');
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('FCM: Notification clicked: ${message.data}');
        // TODO: deep link via GoRouter
      });
    }
  }

  Future<void> _updateToken() async {
    try {
      final token = await _fcm.getToken();
      if (token != null) await _saveTokenToSupabase(token);
    } on Exception catch (e) {
      debugPrint('FCM: Error getting token: $e');
    }
  }

  Future<void> _saveTokenToSupabase(String token) async {
    final client = _ref.read(supabaseClientProvider);
    final user = client.auth.currentUser;
    if (user == null) return;

    final platform =
        Platform.isIOS ? 'ios' : (Platform.isAndroid ? 'android' : 'web');

    try {
      await client.from('fcm_tokens').upsert(
        {
          'user_id': user.id,
          'token': token,
          'platform': platform,
          'is_active': true,
          'last_used_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'user_id, token',
      );
    } on Exception catch (e) {
      debugPrint('FCM: Error saving token: $e');
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref);
});
