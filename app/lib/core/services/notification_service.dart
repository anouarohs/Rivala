import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

/// Service responsible for FCM token management and notification handling
class NotificationService {
  final Ref _ref;
  final _fcm = FirebaseMessaging.instance;

  NotificationService(this._ref) {
    // Listen for auth state changes to update token when user logs in
    _ref.listen(supabaseSessionProvider, (previous, next) {
      final previousSession = previous?.valueOrNull;
      final nextSession = next.valueOrNull;

      if (previousSession?.accessToken != nextSession?.accessToken &&
          nextSession != null) {
        _updateToken();
      }
    });
  }

  /// Initialize permissions and listeners
  Future<void> initialize() async {
    // 1. Request permissions (especially for iOS and Android 13+)
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // 2. Initial token sync if already logged in
      await _updateToken();

      // 3. Listen for token refresh
      FirebaseMessaging.instance.onTokenRefresh.listen((token) {
        _saveTokenToSupabase(token);
      });

      // 4. Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        // In a real app, we might show a local notification here
        // or update some UI state. For MVP, we at least log it.
        print('FCM: Foreground message received: ${message.notification?.title}');
      });

      // 5. Handle background/terminated message click
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('FCM: Notification clicked: ${message.data}');
        // TODO: Handle deep linking via GoRouter
      });
    }
  }

  /// Fetches current FCM token and saves it to Supabase
  Future<void> _updateToken() async {
    try {
      final token = await _fcm.getToken();
      if (token != null) {
        await _saveTokenToSupabase(token);
      }
    } catch (e) {
      print('FCM: Error getting token: $e');
    }
  }

  /// Persists token to the fcm_tokens table
  Future<void> _saveTokenToSupabase(String token) async {
    final client = _ref.read(supabaseClientProvider);
    final user = client.auth.currentUser;

    if (user != null) {
      final platform = Platform.isIOS ? 'ios' : (Platform.isAndroid ? 'android' : 'web');
      
      try {
        await client.from('fcm_tokens').upsert({
          'user_id': user.id,
          'token': token,
          'platform': platform,
          'is_active': true,
          'last_used_at': DateTime.now().toIso8601String(),
        }, onConflict: 'user_id, token');
      } catch (e) {
        print('FCM: Error saving token to Supabase: $e');
      }
    }
  }
}

/// Provider for the NotificationService
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref);
});
