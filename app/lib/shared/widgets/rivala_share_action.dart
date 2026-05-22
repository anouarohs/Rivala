import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';
import 'package:share_plus/share_plus.dart';

/// v17 GV-016 / Phase 1.3 — Unified share action.
///
/// Centralizes every viral share entry point so the K-factor is countable
/// and the post-share track_share RPC always fires. Eight surfaces wire
/// through this single helper:
///   1. Pick result card           (predict feature)
///   2. Badge unlock                (badges_screen)
///   3. Division promotion          (divisions_screen)
///   4. Streak milestone 7/14/30   (streak_multiplier_badge)
///   5. Referral code               (referral_card)
///   6. Wheel jackpot               (rival_wheel_screen)
///   7. TOTW result                 (totw_vote_screen)
///   8. Leaderboard rank            (leaderboard_screen)
///
/// Usage:
/// ```dart
/// await RivalaShareAction.share(
///   context,
///   ref,
///   subject: 'I scored 5/5 on Rivala Shootout',
///   text: 'Beat my score: rivala.app/r/AB12CD34',
/// );
/// ```
///
/// On native platforms the OS share sheet handles WhatsApp / X / IG / SMS
/// routing. After a successful share we call `track_share` RPC so missions
/// progress + analytics events stay in sync.
class RivalaShareAction {
  RivalaShareAction._();

  /// Share plain text + optional subject. Returns true on success.
  static Future<bool> share(
    BuildContext context,
    WidgetRef ref, {
    required String text,
    String? subject,
    String? errorFallback,
  }) async {
    try {
      final result = await Share.share(text, subject: subject);
      if (result.status == ShareResultStatus.success) {
        unawaited(_trackShare(ref));
        return true;
      }
      return false;
    } on Object catch (e) {
      if (context.mounted && errorFallback != null) {
        RivalaSnackbar.error(context, errorFallback);
      }
      // ignore: avoid_print
      assert(() {
        // Local debug breadcrumb only.
        // Errors are common (user cancels) — never surface noisily.
        return true;
      }());
      // Avoid unused variable lint when assert disabled.
      e.toString();
      return false;
    }
  }

  /// Share an image file (already rendered to bytes / saved to disk) plus
  /// a caption. Used by [TipsterStatCard] and the upcoming pick-result
  /// screenshot share flow.
  static Future<bool> shareXFile(
    BuildContext context,
    WidgetRef ref, {
    required XFile file,
    required String caption,
    String? errorFallback,
  }) async {
    try {
      final result = await Share.shareXFiles([file], text: caption);
      if (result.status == ShareResultStatus.success) {
        unawaited(_trackShare(ref));
        return true;
      }
      return false;
    } on Object {
      if (context.mounted && errorFallback != null) {
        RivalaSnackbar.error(context, errorFallback);
      }
      return false;
    }
  }

  /// Fire the server-side track_share RPC so missions + analytics
  /// pipelines pick up the event. Best-effort; never blocks UX.
  static Future<void> _trackShare(WidgetRef ref) async {
    try {
      final client = ref.read(supabaseClientProvider);
      final userId = client.auth.currentUser?.id;
      if (userId == null) return;
      await client.rpc<void>('track_share', params: {'p_user_id': userId});
    } on Object {
      // Swallow — share already happened, mission progress is fixable
      // later via the 'share' action in any future trigger.
    }
  }
}
