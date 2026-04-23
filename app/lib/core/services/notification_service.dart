import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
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
  FirebaseMessaging? _fcm;
  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedAppSubscription;
  String? _pendingRoute;

  /// Consume and clear the pending deep-link route set by a notification tap.
  String? consumePendingRoute() {
    final route = _pendingRoute;
    _pendingRoute = null;
    return route;
  }

  Future<void> initialize() async {
    if (Firebase.apps.isEmpty) {
      debugPrint('FCM: Firebase is not configured; notifications disabled.');
      return;
    }

    final fcm = _fcm ??= FirebaseMessaging.instance;
    final settings = await fcm.requestPermission();

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      await _updateToken();
      _tokenRefreshSubscription ??=
          fcm.onTokenRefresh.listen(_saveTokenToSupabase);

      _foregroundSubscription ??=
          FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('FCM: Foreground message: ${message.notification?.title}');
      });

      _openedAppSubscription ??=
          FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('FCM: Notification clicked: ${message.data}');
        // Route to specific screen based on notification data
        final matchId = message.data['match_id'] as String?;
        final predictionId = message.data['prediction_id'] as String?;
        final notifType = message.data['type'] as String?;

        if (matchId != null) {
          // Deep link to match detail — router will handle navigation
          _pendingRoute = '/match/$matchId';
        } else if (predictionId != null || notifType == 'pick_settled') {
          _pendingRoute = '/profile/picks';
        } else {
          _pendingRoute = '/notifications';
        }
      });
    }
  }

  Future<void> _updateToken() async {
    if (Firebase.apps.isEmpty) return;

    try {
      final fcm = _fcm ??= FirebaseMessaging.instance;
      final token = await fcm.getToken();
      if (token != null) await _saveTokenToSupabase(token);
    } on Exception catch (e) {
      debugPrint('FCM: Error getting token: $e');
    }
  }

  Future<void> _saveTokenToSupabase(String token) async {
    final client = _ref.read(supabaseClientProvider);
    final user = client.auth.currentUser;
    if (user == null) return;

    try {
      await client.from('fcm_tokens').upsert(
        {
          'user_id': user.id,
          'token': token,
          'platform': _platformName,
          'is_active': true,
          'last_used_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'user_id, token',
      );
    } on Exception catch (e) {
      debugPrint('FCM: Error saving token: $e');
    }
  }

  String get _platformName {
    if (kIsWeb) return 'web';

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      TargetPlatform.macOS => 'macos',
      TargetPlatform.windows => 'windows',
      TargetPlatform.linux => 'linux',
      TargetPlatform.fuchsia => 'fuchsia',
    };
  }

  void dispose() {
    unawaited(_tokenRefreshSubscription?.cancel());
    unawaited(_foregroundSubscription?.cancel());
    unawaited(_openedAppSubscription?.cancel());
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService(ref);
  ref.onDispose(service.dispose);
  return service;
});
