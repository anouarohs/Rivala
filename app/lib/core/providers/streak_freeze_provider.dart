import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

/// D3.008 - Streak freeze: 1 free freeze per week.
/// True if the user can use their freeze (last used > 7 days ago or never).
final canFreezeStreakProvider = Provider<bool>((ref) {
  final profile = ref.watch(currentProfileStreamProvider).valueOrNull;
  if (profile == null) return false;
  final lastUsed = profile['streak_freeze_used_at'] as String?;
  if (lastUsed == null) return true;
  final dt = DateTime.tryParse(lastUsed);
  if (dt == null) return true;
  return DateTime.now().difference(dt).inDays >= 7;
});
