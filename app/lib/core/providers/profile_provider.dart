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

