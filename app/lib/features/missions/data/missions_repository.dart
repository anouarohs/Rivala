import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/demo/demo_mode.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MissionsRepository {
  MissionsRepository(this._supabase);
  final SupabaseClient _supabase;

  // -- MISSIONS --

  Future<List<Map<String, dynamic>>> getMissionsWithProgress(String userId) async {
    final periodKey = _getCurrentDailyPeriodKey();
    
    // Fetch missions and left join with progress for current user
    final response = await _supabase.rpc<List<dynamic>>('get_missions_with_progress_v2', params: {
      'p_user_id': userId,
      'p_period_key': periodKey,
    },);
    
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> claimReward(String missionId, String periodKey) async {
    final response = await _supabase.rpc<Map<String, dynamic>>('claim_mission_reward', params: {
      'p_mission_id': missionId,
      'p_period_key': periodKey,
    },);
    return response;
  }

  /// v18.3.26 B11 — doubles a CLAIMED mission reward after a watched ad.
  /// Server-capped by ad_quest_double_cap; guarded against re-doubling.
  /// Returns {success, amount, new_balance} or {success:false, message}.
  Future<Map<String, dynamic>> doubleRewardWithAd(
    String missionId,
    String periodKey,
  ) async {
    final response = await _supabase.rpc<Map<String, dynamic>>(
      'double_mission_reward_with_ad',
      params: {'p_mission_id': missionId, 'p_period_key': periodKey},
    );
    return response;
  }

  // -- QUIZZES --

  Future<List<Map<String, dynamic>>> getActiveQuizzes() async {
    final response = await _supabase
        .from('quizzes')
        .select('*, quiz_answers(score, max_score)')
        .eq('is_active', true)
        .order('created_at', ascending: false);
    
    return List<Map<String, dynamic>>.from(response as List);
  }

  Future<Map<String, dynamic>> submitQuiz(String quizId, Map<int, int> answers) async {
    final response = await _supabase.rpc<Map<String, dynamic>>('submit_quiz_answers_v2', params: {
      'p_quiz_id': quizId,
      'p_answers': answers.map((k, v) => MapEntry(k.toString(), v)),
    },);
    return response;
  }

  /// v18.3.31 B11 — retries ONE missed quiz question after a rewarded ad.
  /// Credits half the tier delta. Server guards: retried flag (1/session),
  /// ad_quiz_retry_cap/day, no_gain pre-check (never wastes the ad bonus).
  /// Returns {success, amount, new_score, new_balance} or {success:false,
  /// message: not_played|already_retried|was_correct|no_gain|cap_reached|
  /// wrong_again|...}.
  Future<Map<String, dynamic>> retryQuizQuestionWithAd(
    String quizId,
    int questionIdx,
    int answer,
  ) async {
    final response = await _supabase.rpc<Map<String, dynamic>>(
      'quiz_retry_with_ad',
      params: {
        'p_quiz_id': quizId,
        'p_question_idx': questionIdx,
        'p_answer': answer,
      },
    );
    return response;
  }

  String _getCurrentDailyPeriodKey() {
    final now = DateTime.now().toUtc();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}

final missionsRepositoryProvider = Provider<MissionsRepository>((ref) {
  return MissionsRepository(ref.watch(supabaseClientProvider));
});

// S118 — demo wiring: the Games hub fell straight through to its EMPTY
// state in LOCAL_VIEW (verified on a golden), because the missions guard
// returns `[]` on a null user. Both providers now serve fixtures instead,
// so the hub shows a real daily/weekly board.
final activeQuizzesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.demoData(
    demo: () => DemoFixtures.quizzes,
    live: () => ref.watch(missionsRepositoryProvider).getActiveQuizzes(),
  );
});

final missionsWithProgressProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(currentUserProvider);
  // No session → demo board rather than an empty tab. `demoData` still
  // guards the live path when a session exists.
  if (user == null) {
    return ref.demoData(
      demo: () => DemoFixtures.missions,
      live: () async => const <Map<String, dynamic>>[],
    );
  }
  return ref.demoData(
    demo: () => DemoFixtures.missions,
    live: () =>
        ref.watch(missionsRepositoryProvider).getMissionsWithProgress(user.id),
  );
});


