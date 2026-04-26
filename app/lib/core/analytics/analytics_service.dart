import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

/// Lightweight analytics dispatcher backed by Supabase's `analytics_events`
/// table (migration 0052). Fire-and-forget by default — `track()` returns
/// immediately and the insert runs in the background. Failures are
/// swallowed and logged to debug; analytics must NEVER break a user flow.
///
/// Sessions: a UUID v4 generated from `Random.secure()` at construction
/// time. Rotates only on cold start (no time-based rotation, no
/// foreground-after-N-minutes rotation in v1 — keep it simple, downstream
/// can synthesize finer sessions from event timestamps).
///
/// App version: pulled lazily from `package_info_plus` once and cached.
/// Platform: from `defaultTargetPlatform`.
class AnalyticsService {
  AnalyticsService(this._ref) {
    _sessionId = _generateSessionId();
  }

  final Ref _ref;
  late final String _sessionId;
  String? _appVersion;
  bool _versionLoaded = false;

  /// Track an event. Fire-and-forget: returns immediately, the insert
  /// happens in the background. `props` should reference IDs (e.g.
  /// `{'match_id': '...', 'pick_type': '1x2'}`) — never embed full
  /// objects, the row is capped at 4 KB by trigger.
  void track(String eventName, {Map<String, dynamic>? props}) {
    // Spawn the insert without awaiting so callers don't pay the round-
    // trip latency. Errors are logged to debug only.
    unawaited(_insert(eventName, props));
  }

  Future<void> _insert(String eventName, Map<String, dynamic>? props) async {
    try {
      final client = _ref.read(supabaseClientProvider);
      final userId = client.auth.currentUser?.id;

      if (!_versionLoaded) {
        try {
          final info = await PackageInfo.fromPlatform();
          _appVersion = '${info.version}+${info.buildNumber}';
        } on Object {
          _appVersion = null;
        }
        _versionLoaded = true;
      }

      await client.from('analytics_events').insert({
        if (userId != null) 'user_id': userId,
        'event_name': eventName,
        if (props != null && props.isNotEmpty) 'props': props,
        'session_id': _sessionId,
        if (_appVersion != null) 'app_version': _appVersion,
        'platform': _platformName,
      });
    } on Object catch (e) {
      debugPrint('analytics: insert failed for $eventName: $e');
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

  /// UUID v4 from `Random.secure()` (platform CSPRNG-backed). Format
  /// `xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx` per RFC 4122.
  static String _generateSessionId() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0F) | 0x40; // version 4
    bytes[8] = (bytes[8] & 0x3F) | 0x80; // variant 1
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}

/// Provider — one per Riverpod graph. Session ID is set once at
/// construction and persists for the entire app lifetime.
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService(ref);
});
