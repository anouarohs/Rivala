import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/demo/demo_mode.dart';
import 'package:rivala/core/errors/failure.dart';
import 'package:rivala/core/models/follow_tier.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/models/tipster_profile_pin.dart';
import 'package:rivala/core/models/totw_week.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum TipsterFilter {
  verified,
  top7d,
  top30d,
  trending,
  myCountry,
}

class TipsterRepository {
  TipsterRepository(this._client);

  final SupabaseClient _client;

  /// Fetch tipsters based on various filters.
  /// Keeps the sort logic centralized so list screens and home stay consistent.
  Future<List<TipsterProfile>> getTipsters({
    required TipsterFilter filter,
    int limit = 20,
    String? countryCode,
  }) async {
    var resolvedLimit = limit;

    dynamic query = _client.from('tipster_profiles').select('''
          *,
          profiles:user_id (
            username,
            display_name,
            avatar_url,
            country_code,
            role,
            division,
            xp,
            premium_until
          )
        ''').eq('is_active', true);

    switch (filter) {
      case TipsterFilter.verified:
        query = query
            .eq('is_verified', true)
            .order('win_rate_lifetime', ascending: false);
        break;
      case TipsterFilter.top7d:
        query = query.order('roi_7d', ascending: false);
        break;
      case TipsterFilter.top30d:
        query = query.order('roi_30d', ascending: false);
        break;
      case TipsterFilter.trending:
        query = query.order('followers_count', ascending: false);
        break;
      case TipsterFilter.myCountry:
        query = query.order('followers_count', ascending: false);
        resolvedLimit = limit < 48 ? 48 : limit;
        break;
    }

    final response = await query.limit(resolvedLimit);

    // Fetch my follows to compute isFollowedByMe locally
    final myFollows = await _getMyFollowIds();

    final mapped = (response as List<dynamic>).map((r) {
      final json = r as Map<String, dynamic>;
      final userId = json['user_id'] as String;
      return TipsterProfile.fromJson(
        json,
        isFollowedByMe: myFollows.contains(userId),
      );
    }).toList();

    if (filter == TipsterFilter.myCountry) {
      final normalizedCountry = countryCode?.trim().toUpperCase();
      if (normalizedCountry == null || normalizedCountry.isEmpty) {
        return const <TipsterProfile>[];
      }

      return mapped
          .where(
            (tipster) =>
                (tipster.countryCode ?? '').toUpperCase() == normalizedCountry,
          )
          .take(20)
          .toList();
    }

    return mapped;
  }

  /// Fetch leaderboard entries for a specific scope and period.
  Future<List<LeaderboardEntry>> getLeaderboard({
    required String scope,
    String category = 'tipsters',
    int limit = 50,
  }) async {
    final response = await _client
        .from('leaderboard_snapshots')
        .select('''
          rank,
          points,
          win_rate,
          picks_count,
          user_id,
          profiles!inner (
            username,
            display_name,
            avatar_url,
            country_code,
            role,
            division,
            premium_until
          )
        ''')
        .eq('scope', scope)
        .eq('category', category)
        .order('rank', ascending: true)
        .limit(limit);

    return (response as List<dynamic>).map((r) {
      final json = r as Map<String, dynamic>;
      final profile = json['profiles'] as Map<String, dynamic>;
      return LeaderboardEntry.fromJson(
        {
          ...json,
          ...profile,
        },
        json['rank'] as int,
      );
    }).toList();
  }

  /// Follow a tipster using atomic RPC.
  ///
  /// v18.1.9 fpdart pilot — returns `Either<Failure, Unit>` so the
  /// FollowButton can pattern-match the failure type instead of catching
  /// `Exception` and stringly-typing the error. See `core/errors/failure.dart`.
  Future<Either<Failure, Unit>> followTipster(String tipsterId) async {
    try {
      await _client
          .rpc<void>('follow_tipster', params: {'p_tipster_id': tipsterId});
      return right(unit);
    } on PostgrestException catch (e) {
      return left(Failure.fromPostgrest(e));
    } on Object catch (e) {
      return left(Failure.fromAny(e));
    }
  }

  /// Unfollow a tipster using atomic RPC.
  ///
  /// v18.1.9 fpdart pilot — see [followTipster] for the rationale.
  Future<Either<Failure, Unit>> unfollowTipster(String tipsterId) async {
    try {
      await _client
          .rpc<void>('unfollow_tipster', params: {'p_tipster_id': tipsterId});
      return right(unit);
    } on PostgrestException catch (e) {
      return left(Failure.fromPostgrest(e));
    } on Object catch (e) {
      return left(Failure.fromAny(e));
    }
  }

  /// Helper to get IDs of tipsters I follow.
  Future<Set<String>> _getMyFollowIds() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return {};

    final response = await _client
        .from('tipster_follows')
        .select('tipster_id')
        .eq('follower_id', userId);

    return (response as List<dynamic>)
        .map((r) => (r as Map<String, dynamic>)['tipster_id'] as String)
        .toSet();
  }

  /// Fetch a specific tipster profile by userId.
  Future<TipsterProfile?> getTipsterProfile(String userId) async {
    final response = await _client.from('tipster_profiles').select('''
          *,
          profiles:user_id (
            username,
            display_name,
            avatar_url,
            country_code,
            role,
            division,
            xp,
            premium_until
          )
        ''').eq('user_id', userId).maybeSingle();

    if (response == null) return null;

    final myFollows = await _getMyFollowIds();
    return TipsterProfile.fromJson(
      response,
      isFollowedByMe: myFollows.contains(userId),
    );
  }

  /// Read the current viewer's follow state (tier + active window) for a
  /// given tipster. Returns the unfollowed baseline if no row exists.
  Future<FollowState> getFollowState(String tipsterId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return FollowState.unfollowed();

    final response = await _client
        .from('tipster_follows')
        .select('tier, tier_active_until, total_coins_paid_lifetime')
        .eq('follower_id', userId)
        .eq('tipster_id', tipsterId)
        .maybeSingle();

    return FollowState.fromJson(response);
  }

  /// Upgrade or renew a paid follow tier via the SECURITY DEFINER RPC.
  /// The server is the truth on cost / kickback / window.
  ///
  /// v18.1.15 fpdart wrap — separates INFRASTRUCTURE failure (Postgrest /
  /// network) from BUSINESS outcome:
  ///   • Left  = real exception (no connection, RLS denial, etc.)
  ///   • Right = [FollowUpgradeResult] with success=true OR success=false
  ///     plus the existing typed [errorCode] for business reasons
  ///     (INSUFFICIENT_COINS, TIER_DOWNGRADE_NOT_ALLOWED, etc.)
  ///
  /// The Result shape is preserved so the existing UI branching on
  /// `result.success` + `result.errorCode` still works; only the wrapper
  /// changes. Unexpected-payload synthetic failure stays inside the
  /// Right branch because the server DID respond — it's a business
  /// outcome, not an infrastructure failure.
  Future<Either<Failure, FollowUpgradeResult>> upgradeFollowTier({
    required String tipsterId,
    required FollowTier tier,
  }) async {
    try {
      final raw = await _client.rpc<dynamic>(
        'upgrade_follow_tier_v1',
        params: {
          'p_tipster_id': tipsterId,
          'p_tier': tier.wire,
        },
      );

      if (raw is Map<String, dynamic>) {
        return right(FollowUpgradeResult.fromJson(raw));
      }
      if (raw is Map) {
        return right(
          FollowUpgradeResult.fromJson(raw.cast<String, dynamic>()),
        );
      }
      return right(
        const FollowUpgradeResult(
          success: false,
          tier: FollowTier.free,
          cost: 0,
          errorCode: 'UNEXPECTED_PAYLOAD',
        ),
      );
    } on PostgrestException catch (e) {
      return left(Failure.fromPostgrest(e));
    } on Object catch (e) {
      return left(Failure.fromAny(e));
    }
  }

  /// Fetch historical tournament snapshots.
  Future<List<Map<String, dynamic>>> getPastTournaments() async {
    // In a real app, we'd query a table of tournament seasons.
    // For Beta, we query distinct scopes from snapshots.
    final response = await _client
        .from('leaderboard_snapshots')
        .select('scope, created_at')
        .neq('scope', 'weekly')
        .neq('scope', 'global')
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => e as Map<String, dynamic>)
        .toList();
  }

  // ── S73.5 — Profile pin slots ───────────────────────────────────────

  /// Fetch up to 3 approved (or owner-visible) pin slots for a tipster.
  /// Returns empty list on any failure so the UI never crashes a profile
  /// view because of pins.
  Future<List<TipsterProfilePin>> getProfilePins(String tipsterId) async {
    try {
      final response = await _client
          .from('tipster_profile_pins')
          .select()
          .eq('tipster_id', tipsterId)
          .order('slot_index', ascending: true);
      return (response as List<dynamic>)
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (row) => TipsterProfilePin.fromJson(row.cast<String, dynamic>()),
          )
          .toList(growable: false);
    } on Object {
      return const <TipsterProfilePin>[];
    }
  }

  /// Upsert a pin via the SECURITY DEFINER RPC (server validates
  /// ownership / role / per-content-type rules / quote moderation).
  ///
  /// v18.1.16 fpdart wrap — completes the typed-error adoption pass
  /// on tipster_repository. Left = infrastructure failure (was previously
  /// masked as `errorCode: 'NETWORK_ERROR'`). Right = business
  /// [ProfilePinResult] with the existing success + typed errorCode
  /// (QUOTE_TOO_LONG / PICK_NOT_WON / etc.).
  Future<Either<Failure, ProfilePinResult>> setProfilePin({
    required int slotIndex,
    required ProfilePinContentType contentType,
    String? contentId,
    Map<String, dynamic> contentData = const {},
  }) async {
    try {
      final raw = await _client.rpc<dynamic>(
        'set_tipster_profile_pin_v1',
        params: {
          'p_slot_index': slotIndex,
          'p_content_type': contentType.wire,
          'p_content_id': contentId,
          'p_content_data': contentData,
        },
      );
      if (raw is Map<String, dynamic>) {
        return right(ProfilePinResult.fromJson(raw));
      }
      if (raw is Map) {
        return right(ProfilePinResult.fromJson(raw.cast<String, dynamic>()));
      }
      return right(
        const ProfilePinResult(
          success: false,
          errorCode: 'UNEXPECTED_PAYLOAD',
        ),
      );
    } on PostgrestException catch (e) {
      return left(Failure.fromPostgrest(e));
    } on Object catch (e) {
      return left(Failure.fromAny(e));
    }
  }

  /// Clear a single slot. Idempotent: deleting an empty slot is a no-op
  /// success.
  ///
  /// v18.1.10 fpdart pilot extension — typed errors. The server-side
  /// `delete_tipster_profile_pin_v1` returns `{success: bool}`; we lift
  /// `{success: false}` to a [ServerFailure] so the UI can switch on
  /// the failure type instead of stringly-matching on snackbar copy.
  Future<Either<Failure, Unit>> deleteProfilePin(int slotIndex) async {
    try {
      final raw = await _client.rpc<dynamic>(
        'delete_tipster_profile_pin_v1',
        params: {'p_slot_index': slotIndex},
      );
      if (raw is Map && raw['success'] == true) return right(unit);
      return left(
        const ServerFailure('delete_pin returned non-success'),
      );
    } on PostgrestException catch (e) {
      return left(Failure.fromPostgrest(e));
    } on Object catch (e) {
      return left(Failure.fromAny(e));
    }
  }

  /// Reorder the 3 slots. `newOrder[i]` is the slot index that should
  /// move to position `i+1`.
  ///
  /// v18.1.10 fpdart pilot extension — input validation now produces a
  /// proper [ValidationFailure] instead of a silent `false`, so a future
  /// call site can show inline UX instead of guessing the reason.
  Future<Either<Failure, Unit>> reorderProfilePins(List<int> newOrder) async {
    if (newOrder.length != 3) {
      return left(
        const ValidationFailure('reorder requires exactly 3 slot indices'),
      );
    }
    try {
      final raw = await _client.rpc<dynamic>(
        'reorder_tipster_profile_pins_v1',
        params: {'p_new_order': newOrder},
      );
      if (raw is Map && raw['success'] == true) return right(unit);
      return left(
        const ServerFailure('reorder_pins returned non-success'),
      );
    } on PostgrestException catch (e) {
      return left(Failure.fromPostgrest(e));
    } on Object catch (e) {
      return left(Failure.fromAny(e));
    }
  }

  // ── S73.6 — Tipster of the Week (community vote) ───────────────────

  /// Read the active TOTW week (voting or just-announced). Returns
  /// `null` if no row matches — the home banner then renders
  /// `SizedBox.shrink()`. Never throws so the home screen stays
  /// crash-free if the RPC is missing on a stale env.
  Future<TotwWeek?> getCurrentTotwWeek() async {
    try {
      final raw = await _client.rpc<dynamic>('get_current_totw_week_v1');
      if (raw is List && raw.isNotEmpty) {
        final first = raw.first;
        if (first is Map<String, dynamic>) return TotwWeek.fromJson(first);
        if (first is Map) {
          return TotwWeek.fromJson(first.cast<String, dynamic>());
        }
      }
      return null;
    } on Object {
      return null;
    }
  }

  /// Read the 5 nominees for a given week. Returns an empty list on any
  /// failure so the vote screen falls back to its empty state.
  Future<List<TotwNominee>> getTotwNominees(String weekId) async {
    if (weekId.isEmpty) return const <TotwNominee>[];
    try {
      final raw = await _client.rpc<dynamic>(
        'get_totw_nominees_v1',
        params: {'p_week_id': weekId},
      );
      if (raw is List) {
        return raw
            .whereType<Map<dynamic, dynamic>>()
            .map((row) => TotwNominee.fromJson(row.cast<String, dynamic>()))
            .toList(growable: false);
      }
      return const <TotwNominee>[];
    } on Object {
      return const <TotwNominee>[];
    }
  }

  /// Read the viewer's vote for a given week, or `null` if not voted.
  Future<TotwMyVote?> getMyTotwVote(String weekId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null || weekId.isEmpty) return null;
    try {
      final raw = await _client.rpc<dynamic>(
        'get_my_totw_vote_v1',
        params: {'p_week_id': weekId},
      );
      if (raw is List && raw.isNotEmpty) {
        final first = raw.first;
        if (first is Map<String, dynamic>) return TotwMyVote.fromJson(first);
        if (first is Map) {
          return TotwMyVote.fromJson(first.cast<String, dynamic>());
        }
      }
      return null;
    } on Object {
      return null;
    }
  }

  /// Cast a vote for a tipster this week. The server is the truth on
  /// week id, eligibility, division gate, and weight — the client
  /// only ships `p_tipster_id`. Errors are mapped to typed codes.
  ///
  /// v18.1.15 fpdart wrap — see [upgradeFollowTier] for the rationale.
  /// Left = infra failure (was previously masked as
  /// `errorCode: 'NETWORK_ERROR'`). Right = business [TotwVoteResult].
  Future<Either<Failure, TotwVoteResult>> voteForTotw(String tipsterId) async {
    try {
      final raw = await _client.rpc<dynamic>(
        'vote_totw_v1',
        params: {'p_tipster_id': tipsterId},
      );
      if (raw is Map<String, dynamic>) {
        return right(TotwVoteResult.fromJson(raw));
      }
      if (raw is Map) {
        return right(TotwVoteResult.fromJson(raw.cast<String, dynamic>()));
      }
      return right(
        const TotwVoteResult(
          success: false,
          errorCode: 'UNEXPECTED_PAYLOAD',
        ),
      );
    } on PostgrestException catch (e) {
      return left(Failure.fromPostgrest(e));
    } on Object catch (e) {
      return left(Failure.fromAny(e));
    }
  }
}

// ─── Providers ────────────────────────────────────────────────────────────────

final tipsterRepositoryProvider = Provider<TipsterRepository>((ref) {
  return TipsterRepository(ref.watch(supabaseClientProvider));
});

/// Per-tipster follow state for the signed-in viewer. autoDispose so
/// every profile screen entry refreshes without dragging stale rows.
final followStateProvider =
    FutureProvider.family.autoDispose<FollowState, String>((ref, tipsterId) {
  return ref.watch(tipsterRepositoryProvider).getFollowState(tipsterId);
});

/// Pin slots (up to 3) for a tipster's public profile (S73.5).
/// autoDispose so leaving the profile screen frees the row state.
final tipsterProfilePinsProvider = FutureProvider.family
    .autoDispose<List<TipsterProfilePin>, String>((ref, tipsterId) {
  return ref.watch(tipsterRepositoryProvider).getProfilePins(tipsterId);
});

// S118 — demo wiring: the Explore tab and the Leaderboard are two of the
// screens that stayed completely empty in LOCAL_VIEW. Both go through
// `demoData`, so with no backend they render a full roster instead of an
// endless skeleton. In release the dart-define is absent and these are
// plain pass-throughs. See core/demo/demo_mode.dart.
final verifiedTipstersProvider = FutureProvider<List<TipsterProfile>>((ref) {
  return ref.demoData(
    demo: () => DemoFixtures.verifiedTipsters,
    live: () => ref.watch(tipsterRepositoryProvider).getTipsters(
          filter: TipsterFilter.verified,
        ),
  );
});

final top7dTipstersProvider = FutureProvider<List<TipsterProfile>>((ref) {
  return ref.demoData(
    demo: () => DemoFixtures.tipsters,
    live: () => ref.watch(tipsterRepositoryProvider).getTipsters(
          filter: TipsterFilter.top7d,
        ),
  );
});

final top30dTipstersProvider = FutureProvider<List<TipsterProfile>>((ref) {
  return ref.demoData(
    demo: () => DemoFixtures.tipsters,
    live: () => ref.watch(tipsterRepositoryProvider).getTipsters(
          filter: TipsterFilter.top30d,
        ),
  );
});

final trendingTipstersProvider = FutureProvider<List<TipsterProfile>>((ref) {
  return ref.demoData(
    demo: () => DemoFixtures.tipsters,
    live: () => ref.watch(tipsterRepositoryProvider).getTipsters(
          filter: TipsterFilter.trending,
        ),
  );
});

final tipstersByFilterProvider =
    FutureProvider.family<List<TipsterProfile>, TipsterFilter>(
        (ref, filter) async {
  String? countryCode;

  if (filter == TipsterFilter.myCountry) {
    final currentProfile = await ref.watch(currentProfileStreamProvider.future);
    countryCode = currentProfile?['country_code'] as String?;
  }

  return ref.demoData(
    demo: () => filter == TipsterFilter.verified
        ? DemoFixtures.verifiedTipsters
        : DemoFixtures.tipsters,
    live: () => ref.watch(tipsterRepositoryProvider).getTipsters(
          filter: filter,
          countryCode: countryCode,
        ),
  );
});

final leaderboardProvider =
    FutureProvider.family<List<LeaderboardEntry>, String>((ref, scope) {
  return ref.demoData(
    demo: () => DemoFixtures.leaderboard,
    live: () => ref.watch(tipsterRepositoryProvider).getLeaderboard(scope: scope),
  );
});

final pastTournamentsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(tipsterRepositoryProvider).getPastTournaments();
});

// ─── S73.6 — Tipster of the Week providers ────────────────────────────────

/// Active TOTW week (voting or freshly announced). autoDispose so
/// leaving home frees the row state and a refresh re-hits the RPC.
final currentTotwWeekProvider = FutureProvider.autoDispose<TotwWeek?>((ref) {
  // S119 — sans session le RPC renvoie null et la banniere disparaissait :
  // encore un blanc sur l'accueil en LOCAL_VIEW.
  return ref.demoData(
    demo: () => DemoFixtures.totwWeek,
    live: () => ref.watch(tipsterRepositoryProvider).getCurrentTotwWeek(),
  );
});

/// 5 nominees for a given TOTW week id. Family so the vote screen,
/// the home banner peek, and the winner overlay all share the same
/// fetched list.
final totwNomineesProvider =
    FutureProvider.family.autoDispose<List<TotwNominee>, String>((ref, weekId) {
  return ref.watch(tipsterRepositoryProvider).getTotwNominees(weekId);
});

/// Viewer's own vote for a given week (or null). autoDispose so the
/// row refreshes the moment the screen rebuilds after a successful
/// vote (`ref.invalidate(myTotwVoteProvider(weekId))`).
final myTotwVoteProvider =
    FutureProvider.family.autoDispose<TotwMyVote?, String>((ref, weekId) {
  return ref.watch(tipsterRepositoryProvider).getMyTotwVote(weekId);
});
