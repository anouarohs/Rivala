import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

/// API.03 — API-Football client with aggressive caching.
///
/// Tier strategy:
///   - Free plan: 100 req/day. Cache fixtures 24h, live 1h.
///   - Pro plan ($19/mo): 7500 req/day. Cache fixtures 6h, live 60s.
///
/// The key is injected via `--dart-define=API_FOOTBALL_KEY=...`.
/// When empty, all methods return empty lists (graceful degradation
/// for local dev without a key).
///
/// Cache layer: SharedPreferences JSON strings with TTL timestamps.
/// This avoids adding Hive as a dependency for a single use case.
class ApiFootballClient {
  ApiFootballClient(this._prefs);

  final SharedPreferences _prefs;

  static const _baseUrl = 'https://v3.football.api-sports.io';
  static const _key = String.fromEnvironment('API_FOOTBALL_KEY');

  // Cache TTLs
  static const _fixturesTtl = Duration(hours: 24);
  static const _liveTtl = Duration(hours: 1);
  static const _standingsTtl = Duration(hours: 6);

  /// True when a valid API key is configured.
  bool get hasKey => _key.isNotEmpty;

  // ── Public API ────────────────────────────────────────────────────────

  /// Fetch WC2026 fixtures (league=1, season=2026).
  /// Returns raw JSON list of fixture objects from API-Football.
  Future<List<Map<String, dynamic>>> getWc2026Fixtures() async {
    return _cachedGet(
      cacheKey: 'apifb:wc2026:fixtures',
      ttl: _fixturesTtl,
      endpoint: '/fixtures',
      params: {'league': '1', 'season': '2026'},
    );
  }

  /// Fetch live fixtures (all leagues, status=LIVE).
  Future<List<Map<String, dynamic>>> getLiveFixtures() async {
    return _cachedGet(
      cacheKey: 'apifb:live',
      ttl: _liveTtl,
      endpoint: '/fixtures',
      params: {'live': 'all'},
    );
  }

  /// Fetch standings for a league + season.
  Future<List<Map<String, dynamic>>> getStandings({
    required int leagueId,
    required int season,
  }) async {
    return _cachedGet(
      cacheKey: 'apifb:standings:$leagueId:$season',
      ttl: _standingsTtl,
      endpoint: '/standings',
      params: {'league': '$leagueId', 'season': '$season'},
    );
  }

  /// Fetch team info (logo, colors, venue).
  Future<Map<String, dynamic>?> getTeam(int teamId) async {
    final results = await _cachedGet(
      cacheKey: 'apifb:team:$teamId',
      ttl: _fixturesTtl,
      endpoint: '/teams',
      params: {'id': '$teamId'},
    );
    return results.isNotEmpty ? results.first : null;
  }

  // ── Internal ──────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> _cachedGet({
    required String cacheKey,
    required Duration ttl,
    required String endpoint,
    required Map<String, String> params,
  }) async {
    if (!hasKey) {
      if (kDebugMode)
        debugPrint('[ApiFootball] No key configured, returning empty');
      return const [];
    }

    // 1. Check cache
    final cached = _readCache(cacheKey, ttl);
    if (cached != null) return cached;

    // 2. Fetch from API
    try {
      final uri =
          Uri.parse('$_baseUrl$endpoint').replace(queryParameters: params);
      final response = await http.get(uri, headers: {
        'x-apisports-key': _key,
        'Accept': 'application/json',
      });

      if (response.statusCode != 200) {
        if (kDebugMode) {
          debugPrint('[ApiFootball] $endpoint returned ${response.statusCode}');
        }
        return const [];
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final results = (body['response'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          const [];

      // 3. Write cache
      _writeCache(cacheKey, results);
      return results;
    } on Object catch (e) {
      if (kDebugMode) debugPrint('[ApiFootball] $endpoint error: $e');
      return const [];
    }
  }

  List<Map<String, dynamic>>? _readCache(String key, Duration ttl) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final envelope = jsonDecode(raw) as Map<String, dynamic>;
      final ts = DateTime.parse(envelope['ts'] as String);
      if (DateTime.now().difference(ts) > ttl) return null;
      final data = (envelope['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      return data;
    } on Object {
      return null;
    }
  }

  void _writeCache(String key, List<Map<String, dynamic>> data) {
    final envelope = jsonEncode({
      'ts': DateTime.now().toUtc().toIso8601String(),
      'data': data,
    });
    // Fire-and-forget; cache write failure is non-critical.
    _prefs.setString(key, envelope);
  }
}

/// Provider for the API-Football client.
final apiFootballClientProvider = Provider<ApiFootballClient>((ref) {
  return ApiFootballClient(ref.watch(sharedPreferencesProvider));
});
