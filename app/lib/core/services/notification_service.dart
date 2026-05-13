import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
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
  AuthorizationStatus _lastStatus = AuthorizationStatus.notDetermined;
  final _foregroundController = StreamController<RemoteMessage>.broadcast();

  /// Stream of foreground push messages for UI banner display (S75.1).
  Stream<RemoteMessage> get foregroundMessages => _foregroundController.stream;

  /// Last-known authorization status from Firebase Messaging.
  /// Returns [AuthorizationStatus.notDetermined] before [initialize] runs
  /// or when Firebase is not configured.
  AuthorizationStatus get authorizationStatus => _lastStatus;

  /// Consume and clear the pending deep-link route set by a notification tap.
  String? consumePendingRoute() {
    final route = _pendingRoute;
    _pendingRoute = null;
    return route;
  }

  /// Refresh the cached authorization status from FCM. Safe to call
  /// repeatedly; no-op if Firebase is not configured. Returns the new
  /// status so callers can switch on it without a second read.
  Future<AuthorizationStatus> refreshAuthorizationStatus() async {
    if (kIsWeb) return _lastStatus;
    if (Firebase.apps.isEmpty) return _lastStatus;
    try {
      final fcm = _fcm ??= FirebaseMessaging.instance;
      final settings = await fcm.getNotificationSettings();
      _lastStatus = settings.authorizationStatus;
    } on Exception catch (e) {
      debugPrint('FCM: Error reading authorization status: $e');
    }
    return _lastStatus;
  }

  Future<void> initialize() async {
    if (kIsWeb) return;
    if (Firebase.apps.isEmpty) {
      debugPrint('FCM: Firebase is not configured; notifications disabled.');
      return;
    }

    final fcm = _fcm ??= FirebaseMessaging.instance;
    final settings = await fcm.requestPermission();
    _lastStatus = settings.authorizationStatus;

    // Surface denied / provisional in the in-app banner — iOS users can
    // accept "deliver quietly" (provisional) and the app will still get
    // tokens but with silent UI. We treat anything below `authorized` as
    // a banner trigger.
    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      await _updateToken();
      _tokenRefreshSubscription ??=
          fcm.onTokenRefresh.listen(_saveTokenToSupabase);

      _foregroundSubscription ??=
          FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('FCM: Foreground message: ${message.notification?.title}');
        // Emit to the foreground stream so UI can show InAppBanner
        _foregroundController.add(message);
      });

      _openedAppSubscription ??=
          FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('FCM: Notification clicked: ${message.data}');
        // Route to specific screen based on notification data
        final matchId = message.data['match_id'] as String?;
        final predictionId = message.data['prediction_id'] as String?;
        final notifType = message.data['type'] as String?;

        if (matchId != null) {
          if (notifType == 'match_goal') {
            _ref.read(analyticsServiceProvider).track(
              AnalyticsEvents.matchGoalNotifTapped,
              props: {'match_id': matchId},
            );
          }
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
    if (kIsWeb) return;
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
    unawaited(_foregroundController.close());
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService(ref);
  ref.onDispose(service.dispose);
  return service;
});

/// Authorization status the in-app banner watches. Refreshed once at
/// build time; the service itself can be re-prompted later if the user
/// opens iOS Settings → Notifications and grants the permission.
final notificationAuthorizationStatusProvider =
    FutureProvider.autoDispose<AuthorizationStatus>((ref) async {
  final service = ref.watch(notificationServiceProvider);
  return service.refreshAuthorizationStatus();
});
