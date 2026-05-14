import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

final currentUserProfileProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  final user = supabase.auth.currentUser;
  if (user == null) return Stream.value(null);

  return supabase
      .from('profiles')
      .stream(primaryKey: ['id'])
      .eq('id', user.id)
      .map((rows) => rows.isEmpty ? null : rows.first);
});

/// S80.4: Whether the current user has an active premium subscription.
/// Returns true if profiles.premium_until > now().
final isPremiumProvider = Provider<bool>((ref) {
  final profile = ref.watch(currentUserProfileProvider).valueOrNull;
  if (profile == null) return false;
  final premiumUntil = profile['premium_until'] as String?;
  if (premiumUntil == null) return false;
  try {
    return DateTime.parse(premiumUntil).isAfter(DateTime.now());
  } on FormatException {
    return false;
  }
});
