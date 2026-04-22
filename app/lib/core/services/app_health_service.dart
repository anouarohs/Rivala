import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AppHealthStatus { healthy, maintenance, updateRequired, error }

class AppHealthState {
  AppHealthState({
    this.status = AppHealthStatus.healthy,
    this.message,
  });

  final AppHealthStatus status;
  final String? message;
}

class AppHealthService extends StateNotifier<AppHealthState> {
  AppHealthService(this._supabase) : super(AppHealthState()) {
    checkHealth();
  }

  final SupabaseClient _supabase;
  static const currentVersion = '1.0.0';

  Future<void> checkHealth() async {
    try {
      final response = await _supabase
          .from('feature_flags')
          .select('key, value')
          .inFilter('key', ['maintenance_mode', 'min_app_version']);

      final flags = {for (final f in response) f['key']: f['value']};

      // 1. Check Maintenance
      final isMaintenance =
          flags['maintenance_mode']?.toString().toLowerCase() == 'true';
      if (isMaintenance) {
        state = AppHealthState(
          status: AppHealthStatus.maintenance,
          message: 'L'
              'Arène est actuellement en maintenance pour préparer les prochains matches. Reviens vite !',
        );
        return;
      }

      // 2. Check Version
      final minVersion =
          flags['min_app_version']?.toString().replaceAll('"', '') ?? '1.0.0';
      if (_isVersionBelow(currentVersion, minVersion)) {
        state = AppHealthState(
          status: AppHealthStatus.updateRequired,
          message:
              'Une nouvelle version de Rivala Arena est disponible. Mise à jour requise pour continuer.',
        );
        return;
      }

      state = AppHealthState();
    } on Exception catch (e) {
      state =
          AppHealthState(status: AppHealthStatus.error, message: e.toString());
    }
  }

  bool _isVersionBelow(String current, String min) {
    final cParts = current.split('.').map(int.parse).toList();
    final mParts = min.split('.').map(int.parse).toList();

    for (var i = 0; i < 3; i++) {
      if (cParts[i] < mParts[i]) return true;
      if (cParts[i] > mParts[i]) return false;
    }
    return false;
  }
}

final appHealthProvider =
    StateNotifierProvider<AppHealthService, AppHealthState>((ref) {
  return AppHealthService(ref.watch(supabaseClientProvider));
});
