import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/demo/demo_mode.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/models/match_commentary.dart';
import 'package:rivala/core/models/match_h2h.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MatchesRepository {
  MatchesRepository(this._client);

  final SupabaseClient _client;

  /// Head-to-Head history for a match
  Future<MatchH2H> getMatchH2H(String matchId) async {
    // Simulate network delay
    await Future<void>.delayed(const Duration(milliseconds: 600));

    // Mock H2H data based on matchId
    final hash = matchId.hashCode;
    return MatchH2H(
      homeWins: 12 + (hash % 5),
      awayWins: 8 + (hash % 3),
      draws: 5 + (hash % 4),
      avgGoals: 2.8 + (hash % 10 / 10),
      lastHistory: [
        H2HResult.win,
        H2HResult.draw,
        H2HResult.win,
        H2HResult.loss,
        H2HResult.win,
      ],
    );
  }

  /// Canonical column list — aligned with real Supabase schema (0001 + 0031 + 0032).
  /// NOTE: No `minute` column exists on `matches` (minute lives on match_events).
  /// NOTE: No `leagues!api_league_id` embed — league names are denormalized via
  /// league_name_ar/fr/en + league_logo columns directly on matches.
  static const String _matchColumns = '''
    id, api_football_id, external_id, status, kickoff_at,
    home_team_id, away_team_id,
    home_team_name, away_team_name,
    home_team_name_ar, home_team_name_fr, home_team_name_en,
    away_team_name_ar, away_team_name_fr, away_team_name_en,
    home_team_logo, away_team_logo,
    home_score, away_score, home_score_ht, away_score_ht,
    venue, is_featured, is_derby, api_league_id,
    league_name_ar, league_name_fr, league_name_en, league_logo,
    metadata
  ''';

  /// Fixtures for today + next 2 days (home feed)
  Future<List<RivalaMatch>> getUpcomingFixtures() async {
    final now = DateTime.now().toUtc();
    final threeDaysLater = now.add(const Duration(days: 3));

    final response = await _client
        .from('matches')
        .select(_matchColumns)
        .gte('kickoff_at', now.toIso8601String())
        .lte('kickoff_at', threeDaysLater.toIso8601String())
        .neq('status', 'cancelled')
        .order('is_featured', ascending: false)
        .order('kickoff_at')
        .limit(50);

    return (response as List<dynamic>)
        .map((row) => RivalaMatch.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  /// All currently live matches
  Future<List<RivalaMatch>> getLiveMatches() async {
    final response = await _client
        .from('matches')
        .select(_matchColumns)
        .eq('status', 'live')
        .order('kickoff_at');

    return (response as List<dynamic>)
        .map((row) => RivalaMatch.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  /// Single match by id
  Future<RivalaMatch?> getMatchById(String matchId) async {
    final response = await _client
        .from('matches')
        .select(_matchColumns)
        .eq('id', matchId)
        .maybeSingle();

    if (response == null) return null;
    return RivalaMatch.fromJson(response);
  }

  /// Realtime stream for a single match (score updates)
  Stream<RivalaMatch> watchMatch(String matchId) {
    return _client
        .from('matches')
        .stream(primaryKey: ['id'])
        .eq('id', matchId)
        .map((rows) {
          if (rows.isEmpty) throw Exception('Match not found');
          return RivalaMatch.fromJson(rows.first);
        });
  }

  /// Realtime stream for all live matches
  Stream<List<RivalaMatch>> watchLiveMatches() {
    return _client
        .from('matches')
        .stream(primaryKey: ['id'])
        .eq('status', 'live')
        .map((rows) => rows.map(RivalaMatch.fromJson).toList());
  }
}

/// Providers

final matchesRepositoryProvider = Provider<MatchesRepository>((ref) {
  return MatchesRepository(ref.watch(supabaseClientProvider));
});

// S116 — every match provider goes through `demoData`/`demoStream`, so in
// LOCAL_VIEW (no backend) the home renders a full matchday instead of an
// infinite skeleton. In release the dart-define is absent and these are
// plain pass-throughs. See core/demo/demo_mode.dart for why a try/catch
// would NOT have been enough (the local client hangs, it never throws).
final upcomingMatchesProvider = FutureProvider<List<RivalaMatch>>((ref) {
  return ref.demoData(
    demo: () => DemoFixtures.upcomingMatches,
    live: () => ref.watch(matchesRepositoryProvider).getUpcomingFixtures(),
  );
});

final liveMatchesProvider = FutureProvider<List<RivalaMatch>>((ref) {
  return ref.demoData(
    demo: () => DemoFixtures.liveMatches,
    live: () => ref.watch(matchesRepositoryProvider).getLiveMatches(),
  );
});

// v18.3.4: autoDispose — without it, every distinct match id viewed (match
// detail, Derby card, etc.) leaks a permanent cache entry for the app
// lifetime. Consumers already re-fetch on demand.
final matchByIdProvider =
    FutureProvider.autoDispose.family<RivalaMatch?, String>((ref, id) {
  return ref.demoData<RivalaMatch?>(
    demo: () => DemoFixtures.matchById(id),
    live: () => ref.watch(matchesRepositoryProvider).getMatchById(id),
  );
});

/// Realtime stream provider for a single match
final watchMatchProvider =
    StreamProvider.family<RivalaMatch, String>((ref, matchId) {
  return ref.demoStream(
    demo: () => DemoFixtures.matchById(matchId),
    live: () => ref.watch(matchesRepositoryProvider).watchMatch(matchId),
  );
});

/// Realtime stream for all live matches
final watchLiveMatchesProvider = StreamProvider<List<RivalaMatch>>((ref) {
  return ref.demoStream(
    demo: () => DemoFixtures.liveMatches,
    live: () => ref.watch(matchesRepositoryProvider).watchLiveMatches(),
  );
});

final matchH2HProvider =
    FutureProvider.family<MatchH2H, String>((ref, matchId) {
  return ref.watch(matchesRepositoryProvider).getMatchH2H(matchId);
});

final matchCommentaryProvider =
    FutureProvider.family<List<MatchCommentary>, String>((ref, matchId) async {
  // Simulate network latency
  await Future<void>.delayed(const Duration(milliseconds: 500));

  return [
    const MatchCommentary(
      minute: 45,
      text: "L'ambiance monte d'un cran dans l'Arène ! Le public pousse fort.",
    ),
    const MatchCommentary(
      minute: 38,
      text:
          "Pression intense de l'équipe à domicile. La défense adverse tient bon.",
      isCritical: true,
    ),
    const MatchCommentary(
      minute: 32,
      text: 'Le milieu de terrain est une véritable zone de guerre tactique.',
    ),
    const MatchCommentary(
      minute: 25,
      text: 'Double parade magistrale ! Le gardien est en feu ce soir.',
      isCritical: true,
    ),
    const MatchCommentary(
      minute: 15,
      text: 'Premières escarmouches, le rythme est déjà très élevé.',
    ),
  ];
});
