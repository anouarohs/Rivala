import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

/// D4.004 - Premium feature gates.
/// True when the user has an active premium subscription.
final isPremiumProvider = Provider<bool>((ref) {
  final profile = ref.watch(currentProfileStreamProvider).valueOrNull;
  if (profile == null) return false;
  final premiumUntil = profile['premium_until'] as String?;
  if (premiumUntil == null) return false;
  final dt = DateTime.tryParse(premiumUntil);
  if (dt == null) return false;
  return dt.isAfter(DateTime.now());
});

/// Premium feature enum for gate checks.
enum PremiumFeature { adFree, expertPicks, exclusiveBadges, advancedStats }

/// Returns true if the feature is unlocked for the current user.
/// All premium features require isPremium = true.
final premiumFeatureProvider =
    Provider.family<bool, PremiumFeature>((ref, feature) {
  return ref.watch(isPremiumProvider);
});
