import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository for administrative operations and fraud detection features.
/// Part of Phase P27 - Admin Ops Dashboard.
class AdminRepository {
  AdminRepository(this._supabase);
  final SupabaseClient _supabase;

  /// Fetches system metrics for the admin dashboard.
  Future<Map<String, dynamic>> getSystemMetrics() async {
    // This will likely call a secured RPC or Edge Function
    return {};
  }

  /// Checks for suspicious activity in prediction patterns.
  Future<List<dynamic>> getFraudSignals() async {
    final response = await _supabase
        .from('risk_signals')
        .select()
        .order('created_at', ascending: false)
        .limit(20);
    return response;
  }
}

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(ref.watch(supabaseClientProvider));
});

