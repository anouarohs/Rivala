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

/// v17 P1-1 — Standalone ad-free entitlement.
///
/// True when the user has either Premium ([isPremiumProvider]) OR the
/// $2.99/mo standalone ad-free tier (`profiles.ad_free_until > now`).
/// Used by ads UI to decide whether to load AdMob — Premium users always
/// pass through this gate, ad-free-only users also do.
final isAdFreeProvider = Provider<bool>((ref) {
  if (ref.watch(isPremiumProvider)) return true;
  final profile = ref.watch(currentProfileStreamProvider).valueOrNull;
  if (profile == null) return false;
  final adFreeUntil = profile['ad_free_until'] as String?;
  if (adFreeUntil == null) return false;
  final dt = DateTime.tryParse(adFreeUntil);
  if (dt == null) return false;
  return dt.isAfter(DateTime.now());
});

/// Premium feature enum for gate checks.
enum PremiumFeature { adFree, expertPicks, exclusiveBadges, advancedStats }

/// Returns true if the feature is unlocked for the current user.
/// - adFree: any of Premium OR ad-free-only tier.
/// - All other features: require full Premium.
final premiumFeatureProvider =
    Provider.family<bool, PremiumFeature>((ref, feature) {
  if (feature == PremiumFeature.adFree) {
    return ref.watch(isAdFreeProvider);
  }
  return ref.watch(isPremiumProvider);
});
