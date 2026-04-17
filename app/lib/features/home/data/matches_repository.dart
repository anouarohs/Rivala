import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/models/match.dart';
import '../../../core/providers/supabase_provider.dart';

class MatchesRepository {
  MatchesRepository(this._client);

  final SupabaseClient _client;

  /// Fixtures for today + next 2 days (home feed)
  Future<List<Match>> getUpcomingFixtures() async {
    final now = DateTime.now().toUtc();
    final threeDaysLater = now.add(const Duration(days: 3));

    final response = await _client
        .from('matches')
        .select('''
          id, external_id, status, kickoff_at,
          home_team_name, away_team_name, home_team_logo, away_team_logo,
          home_score, away_score, minute,
          is_featured, is_derby, api_league_id,
          leagues!api_league_id(name, logo)
        ''')
        .gte('kickoff_at', now.toIso8601String())
        .lte('kickoff_at', threeDaysLater.toIso8601String())
        .neq('status', 'cancelled')
        .order('is_featured', ascending: false)
        .order('kickoff_at')
        .limit(50);

    return (response as List<dynamic>).map((row) {
      final map = row as Map<String, dynamic>;
      // Flatten league join
      final league = map['leagues'] as Map<String, dynamic>?;
      return Match.fromJson({
        ...map,
        'league_name': league?['name'],
        'league_logo': league?['logo'],
      });
    }).toList();
  }

  /// All currently live matches
  Future<List<Match>> getLiveMatches() async {
    final response = await _client
        .from('matches')
        .select('''
          id, external_id, status, kickoff_at,
          home_team_name, away_team_name, home_team_logo, away_team_logo,
          home_score, away_score, minute,
          is_featured, is_derby, api_league_id,
          leagues!api_league_id(name, logo)
        ''')
        .eq('status', 'live')
        .order('kickoff_at');

    return (response as List<dynamic>).map((row) {
      final map = row as Map<String, dynamic>;
      final league = map['leagues'] as Map<String, dynamic>?;
      return Match.fromJson({
        ...map,
        'league_name': league?['name'],
        'league_logo': league?['logo'],
      });
    }).toList();
  }

  /// Single match by id
  Future<Match?> getMatchById(String matchId) async {
    final response = await _client
        .from('matches')
        .select('''
          id, external_id, status, kickoff_at,
          home_team_name, away_team_name, home_team_logo, away_team_logo,
          home_score, away_score, home_score_ht, away_score_ht, minute,
          venue, is_featured, is_derby, api_league_id,
          leagues!api_league_id(name, logo)
        ''')
        .eq('id', matchId)
        .maybeSingle();

    if (response == null) return null;
    final league = response['leagues'] as Map<String, dynamic>?;
    return Match.fromJson({
      ...response as Map<String, dynamic>,
      'league_name': league?['name'],
      'league_logo': league?['logo'],
    });
  }

  /// Realtime stream for a single match (score updates)
  Stream<Match> watchMatch(String matchId) {
    return _client
        .from('matches')
        .stream(primaryKey: ['id'])
        .eq('id', matchId)
        .map((rows) {
          if (rows.isEmpty) throw Exception('Match not found');
          return Match.fromJson(rows.first);
        });
  }

  /// Realtime stream for all live matches
  Stream<List<Match>> watchLiveMatches() {
    return _client
        .from('matches')
        .stream(primaryKey: ['id'])
        .eq('status', 'live')
        .map((rows) => rows.map((r) => Match.fromJson(r)).toList());
  }
}

/// Providers

final matchesRepositoryProvider = Provider<MatchesRepository>((ref) {
  return MatchesRepository(ref.watch(supabaseClientProvider));
});

final upcomingMatchesProvider = FutureProvider<List<Match>>((ref) {
  return ref.watch(matchesRepositoryProvider).getUpcomingFixtures();
});

final liveMatchesProvider = FutureProvider<List<Match>>((ref) {
  return ref.watch(matchesRepositoryProvider).getLiveMatches();
});

final matchByIdProvider = FutureProvider.family<Match?, String>((ref, id) {
  return ref.watch(matchesRepositoryProvider).getMatchById(id);
});

/// Realtime stream provider for a single match
final watchMatchProvider = StreamProvider.family<Match, String>((ref, matchId) {
  return ref.watch(matchesRepositoryProvider).watchMatch(matchId);
});

/// Realtime stream for all live matches
final watchLiveMatchesProvider = StreamProvider<List<Match>>((ref) {
  return ref.watch(matchesRepositoryProvider).watchLiveMatches();
});
