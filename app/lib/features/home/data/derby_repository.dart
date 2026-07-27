import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/demo/demo_mode.dart';
import 'package:rivala/core/errors/failure.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// v18.3.1 — Derby of the Day combo state.
///
/// Snapshot from `get_my_derby_combo()` RPC (migration 0127): today's
/// auto-selected marquee match + the caller's combo entry (if any).
///
/// The selection algorithm (derby_score) lives server-side and scores
/// every upcoming match on league priority + flags + importance_score +
/// odds balance + follow count. This model just carries the chosen
/// match id + the user's interaction state.
class DerbyCombo {
  const DerbyCombo({
    required this.hasDerby,
    this.matchId,
    this.kickoffAt,
    this.score,
    this.isDerby = false,
    this.isMarquee = false,
    this.windowOpen = false,
    this.myPick,
    this.entered = false,
    this.isSettled = false,
    this.isCorrect,
    this.bonusCoins = 0,
    this.currentStreak = 0,
    this.doubledDown = false,
    this.doubleDownCost = 500,
  });

  /// False when no upcoming match clears the min_score threshold today.
  final bool hasDerby;

  final String? matchId;
  final DateTime? kickoffAt;

  /// Anticipation score (0..~150) the selection algorithm gave this match.
  final double? score;

  final bool isDerby;
  final bool isMarquee;

  /// True while kickoff is in the future (entry window open).
  final bool windowOpen;

  /// The caller's pick: 'home' | 'draw' | 'away', or null if not entered.
  final String? myPick;

  /// Whether the caller has an entry for today.
  final bool entered;

  /// Whether the entry has been settled (match finished + processed).
  final bool isSettled;

  /// Settlement outcome (null until settled).
  final bool? isCorrect;

  /// Coins awarded on a correct combo (0 until settled-correct).
  final int bonusCoins;

  /// Consecutive-correct derby streak up to yesterday. Drives the
  /// escalator hint (×1.25 at 2, ×1.5 at 3, ×2 at 5, ×3 at 7+).
  final int currentStreak;

  /// Whether the user armed the ×2 double-down on today's entry (v18.3.8).
  final bool doubledDown;

  /// Coin cost to arm the double-down (server flag `derby_double_down_cost`).
  final int doubleDownCost;

  /// True while the user can still arm the double-down: a pick is in, the
  /// window is open, it isn't already doubled, and it isn't settled.
  bool get canDoubleDown =>
      entered && windowOpen && !doubledDown && !isSettled;

  factory DerbyCombo.fromJson(Map<String, dynamic> j) {
    final has = j['has_derby'] == true;
    if (!has) return DerbyCombo.none;
    return DerbyCombo(
      hasDerby: true,
      matchId: j['match_id'] as String?,
      kickoffAt: j['kickoff_at'] is String
          ? DateTime.tryParse(j['kickoff_at'] as String)?.toLocal()
          : null,
      score: (j['score'] as num?)?.toDouble(),
      isDerby: j['is_derby'] == true,
      isMarquee: j['is_marquee'] == true,
      windowOpen: j['window_open'] == true,
      myPick: j['my_pick'] as String?,
      entered: j['entered'] == true,
      isSettled: j['is_settled'] == true,
      isCorrect: j['is_correct'] as bool?,
      bonusCoins: (j['bonus_coins'] as num?)?.toInt() ?? 0,
      currentStreak: (j['current_streak'] as num?)?.toInt() ?? 0,
      doubledDown: j['doubled_down'] == true,
      doubleDownCost: (j['double_down_cost'] as num?)?.toInt() ?? 500,
    );
  }

  /// Escalator multiplier label for the current streak (display hint).
  String get streakMultiplierLabel {
    if (currentStreak >= 7) return '×3';
    if (currentStreak >= 5) return '×2';
    if (currentStreak >= 3) return '×1.5';
    if (currentStreak >= 2) return '×1.25';
    return '×1';
  }

  static const none = DerbyCombo(hasDerby: false);
}

/// Streams today's Derby of the Day + the caller's combo state via the
/// `get_my_derby_combo()` RPC. Fail-soft to [DerbyCombo.none] on any
/// blip so the home screen never breaks.
final myDerbyComboProvider =
    FutureProvider.autoDispose<DerbyCombo>((ref) async {
  // S119 — sans session la carte rendait `shrink()`, laissant un trou franc
  // sous MY PICKS sur l'accueil en LOCAL_VIEW (constaté à l'écran). Le
  // Derby du Jour est la carte phare : c'est la première chose qui doit
  // vivre quand on ouvre l'app.
  return ref.demoData(
    demo: () => DemoFixtures.derbyCombo,
    live: () async {
      final supabase = ref.watch(supabaseClientProvider);
      if (supabase.auth.currentUser == null) return DerbyCombo.none;
      try {
        final raw = await supabase.rpc<dynamic>('get_my_derby_combo');
        if (raw is Map) {
          return DerbyCombo.fromJson(Map<String, dynamic>.from(raw));
        }
        return DerbyCombo.none;
      } on PostgrestException {
        return DerbyCombo.none;
      } on Object {
        return DerbyCombo.none;
      }
    },
  );
});

/// Repository for the Derby of the Day combo entry action.
class DerbyRepository {
  DerbyRepository(this._client);
  final SupabaseClient _client;

  /// Submit (or update) the caller's combo pick for today's derby.
  ///
  /// v18.3.1 — Either<Failure, Unit> per the typed-error pattern
  /// (S89 §5.4 directive). Server RPC raises typed codes:
  ///   DERBY_NOT_AUTHENTICATED / DERBY_INVALID_PICK / DERBY_DISABLED /
  ///   DERBY_NONE_TODAY / DERBY_WINDOW_CLOSED / DERBY_ALREADY_SETTLED.
  Future<Either<Failure, Unit>> enterCombo(String pick) async {
    try {
      await _client.rpc<dynamic>(
        'enter_derby_combo',
        params: {'p_pick': pick},
      );
      return right(unit);
    } on PostgrestException catch (e) {
      // Map the raised SQLSTATE/message to a typed failure. The RPC
      // raises plain exceptions; surface the code in the message.
      return left(_mapDerbyError(e));
    } on Object catch (e) {
      return left(Failure.fromAny(e));
    }
  }

  /// Arm the ×2 double-down on today's combo (spends coins). v18.3.8.
  /// Server raises: DERBY_NO_ENTRY / DERBY_ALREADY_DOUBLED /
  /// DERBY_INSUFFICIENT_COINS / DERBY_WINDOW_CLOSED / DERBY_ALREADY_SETTLED.
  Future<Either<Failure, Unit>> doubleDown() async {
    try {
      await _client.rpc<dynamic>('derby_double_down');
      return right(unit);
    } on PostgrestException catch (e) {
      return left(_mapDerbyError(e));
    } on Object catch (e) {
      return left(Failure.fromAny(e));
    }
  }

  Failure _mapDerbyError(PostgrestException e) {
    final msg = e.message;
    if (msg.contains('DERBY_WINDOW_CLOSED') ||
        msg.contains('DERBY_NONE_TODAY') ||
        msg.contains('DERBY_ALREADY_SETTLED') ||
        msg.contains('DERBY_NO_ENTRY') ||
        msg.contains('DERBY_ALREADY_DOUBLED') ||
        msg.contains('DERBY_INSUFFICIENT_COINS')) {
      return ValidationFailure(msg, code: e.code);
    }
    if (msg.contains('DERBY_NOT_AUTHENTICATED')) {
      return AuthFailure(msg, code: e.code);
    }
    return Failure.fromPostgrest(e);
  }
}

final derbyRepositoryProvider = Provider<DerbyRepository>((ref) {
  return DerbyRepository(ref.watch(supabaseClientProvider));
});
