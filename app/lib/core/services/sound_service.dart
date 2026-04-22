import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// SoundService: UX Audio Engine for Rivala Arena (P62 Ground Truth)
/// Handles tactical sound effects for high-stakes interactions.
class SoundService {
  final AudioPlayer _player = AudioPlayer();
  double _volume = 0.7; // Standard luxury volume

  /// Triggered on Goal / High Stake Wins
  Future<void> playGoal() => _play('sounds/goal_celebration.mp3');

  /// Triggered during the Marketplace Wheel animation
  Future<void> playWheelSpin() => _play('sounds/wheel_spin.mp3');

  /// Triggered on Coin collecting/rewarding
  Future<void> playCoin() => _play('sounds/coin_collect.mp3');

  /// Triggered on successful UI transitions / Pack Reveals
  Future<void> playSuccess() => _play('sounds/success_reveal.mp3');

  /// Internal playback logic with error resilience
  Future<void> _play(String assetPath) async {
    try {
      // For UX feedback, we stop any current sound to avoid overlap noise
      await _player.stop();
      await _player.setVolume(_volume);
      await _player.play(AssetSource(assetPath));

      if (kDebugMode) {
        print('🎵 [SOUND] Playing: $assetPath');
      }
    } on Exception catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ [SOUND] Error playing $assetPath: $e');
      }
    }
  }

  /// Update volume dynamically (linked to settings in V2)
  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
  }

  void dispose() {
    _player.dispose();
  }
}

/// Global provider for the SoundService
final soundServiceProvider = Provider<SoundService>((ref) {
  final service = SoundService();
  ref.onDispose(service.dispose);
  return service;
});
