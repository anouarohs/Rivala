import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

      // S75.4: Cold-launch — check if app was opened from a terminated state
      // via a notification tap. getInitialMessage() returns the message only
      // once (consumed on read).
      final initialMessage = await fcm.getInitialMessage();
      if (initialMessage != null) {
        debugPrint(
            'FCM: Cold-launch from notification: ${initialMessage.data}');
        _resolveRoute(initialMessage);
        _trackNotifTapped(initialMessage);
      }

      _foregroundSubscription ??=
          FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('FCM: Foreground message: ${message.notification?.title}');
        // Emit to the foreground stream so UI can show InAppBanner
        _foregroundController.add(message);
      });

      _openedAppSubscription ??=
          FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('FCM: Notification clicked: ${message.data}');
        _resolveRoute(message);
        _trackNotifTapped(message);
      });
    } else {
      // S75.5 / v18 — explicit denied/notDetermined branch.
      // The user either declined the prompt (denied) or the OS hasn't
      // shown the system dialog yet (notDetermined — happens when
      // Firebase hasn't registered the app for remote notifications).
      // We don't subscribe to any FCM streams in these states. Listeners
      // are bound lazily by [requestPermissionAgain] when the user
      // re-engages via NotificationPermissionBanner CTA.
      debugPrint(
        'FCM: permission state = $_lastStatus — '
        'no token registered, listeners idle. '
        'Call requestPermissionAgain() from UI to re-prompt.',
      );
    }
  }

  /// Re-prompt for notification permission. Called from
  /// [NotificationPermissionBanner] when the user taps "Activer".
  ///
  /// On iOS the system only shows the dialog ONCE per install; subsequent
  /// calls return the cached decision and the banner deep-links the
  /// user to Settings instead. On Android 13+ the OS allows re-prompting
  /// after a user-initiated action.
  ///
  /// Returns the new [AuthorizationStatus] so the caller can decide
  /// whether to deep-link to Settings.
  Future<AuthorizationStatus> requestPermissionAgain() async {
    if (kIsWeb) return AuthorizationStatus.notDetermined;
    if (Firebase.apps.isEmpty) return AuthorizationStatus.notDetermined;
    final fcm = _fcm ??= FirebaseMessaging.instance;
    final settings = await fcm.requestPermission();
    _lastStatus = settings.authorizationStatus;
    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      // User just authorized — finish the wiring that initialize() skipped.
      await _updateToken();
      _tokenRefreshSubscription ??=
          fcm.onTokenRefresh.listen(_saveTokenToSupabase);
      _foregroundSubscription ??=
          FirebaseMessaging.onMessage.listen(_foregroundController.add);
      _openedAppSubscription ??=
          FirebaseMessaging.onMessageOpenedApp.listen((message) {
        _resolveRoute(message);
        _trackNotifTapped(message);
      });
    }
    return _lastStatus;
  }

  /// S75.4: Resolve the deep-link route from a notification message.
  void _resolveRoute(RemoteMessage message) {
    final matchId = message.data['match_id'] as String?;
    final predictionId = message.data['prediction_id'] as String?;
    final notifType = message.data['type'] as String?;
    final roomId = message.data['room_id'] as String?;
    final tipsterId = message.data['tipster_id'] as String?;

    if (matchId != null) {
      _pendingRoute = '/match/$matchId';
    } else if (roomId != null) {
      _pendingRoute = '/chat/room/$roomId';
    } else if (tipsterId != null) {
      _pendingRoute = '/explore/tipster/$tipsterId';
    } else if (predictionId != null ||
        notifType == 'pick_settled' ||
        notifType == 'pick_won' ||
        notifType == 'pick_lost') {
      _pendingRoute = '/profile/picks';
    } else if (notifType == 'totw_nominated') {
      _pendingRoute = '/totw';
    } else if (notifType == 'mission_complete') {
      _pendingRoute = '/missions';
    } else if (notifType == 'coin_drop') {
      _pendingRoute = '/';
    } else {
      _pendingRoute = '/notifications';
    }
  }

  /// S75.4: Track notification tap analytics.
  void _trackNotifTapped(RemoteMessage message) {
    final notifType = message.data['type'] as String? ?? 'unknown';
    final templateId = message.data['template_id'] as String?;
    _ref.read(analyticsServiceProvider).track(
      'push.tapped',
      props: {
        'type': notifType,
        if (templateId != null) 'template_id': templateId,
        if (message.data['match_id'] != null)
          'match_id': message.data['match_id'],
      },
    );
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
