import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

class ModerationRepository {
  ModerationRepository(this._client);
  final SupabaseClient _client;

  /// Fetch all pending reports for admins.
  Future<List<Map<String, dynamic>>> getPendingReports() async {
    final response = await _client
        .from('moderation_reports')
        .select('''
          *,
          reporter:reporter_id (username),
          target_user:target_id (username)
        ''')
        .eq('status', 'pending')
        .order('created_at', ascending: false);
    
    return List<Map<String, dynamic>>.from(response);
  }

  /// Process an admin action via RPC.
  Future<void> executeAction({
    required String targetType,
    required String targetId,
    required String actionType,
    required String reason,
    int durationHours = 24,
  }) async {
    await _client.rpc<void>('process_moderation_action', params: {
      'p_target_type': targetType,
      'p_target_id': targetId,
      'p_action_type': actionType,
      'p_reason': reason,
      'p_duration_hours': durationHours,
    });
  }

  /// Check if current user is admin (Founder/Sponsor).
  Future<bool> isCurrentUserAdmin() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;
    
    final profile = await _client
        .from('profiles')
        .select('role')
        .eq('id', userId)
        .maybeSingle();
    
    final role = profile?['role'] as String?;
    return role == 'founder' || role == 'sponsor';
  }
}

final moderationRepositoryProvider = Provider<ModerationRepository>((ref) {
  return ModerationRepository(ref.watch(supabaseClientProvider));
});

final pendingReportsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(moderationRepositoryProvider).getPendingReports();
});

final isAdminProvider = FutureProvider<bool>((ref) {
  return ref.watch(moderationRepositoryProvider).isCurrentUserAdmin();
});
