import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/services/audio_service.dart';

enum VoiceConnectionState { disconnected, connecting, connected, error }

class VoiceRoomState {
  VoiceRoomState({
    this.connectionState = VoiceConnectionState.disconnected,
    this.isMuted = false,
    this.activeSpeakingUserIds = const [],
    this.participantCount = 0,
    this.currentVolume = 0.0,
  });
  final VoiceConnectionState connectionState;
  final bool isMuted;
  final List<String> activeSpeakingUserIds;
  final int participantCount;
  final double currentVolume;

  VoiceRoomState copyWith({
    VoiceConnectionState? connectionState,
    bool? isMuted,
    List<String>? activeSpeakingUserIds,
    int? participantCount,
    double? currentVolume,
  }) {
    return VoiceRoomState(
      connectionState: connectionState ?? this.connectionState,
      isMuted: isMuted ?? this.isMuted,
      activeSpeakingUserIds:
          activeSpeakingUserIds ?? this.activeSpeakingUserIds,
      participantCount: participantCount ?? this.participantCount,
      currentVolume: currentVolume ?? this.currentVolume,
    );
  }
}

class VoiceNotifier extends StateNotifier<VoiceRoomState> {
  VoiceNotifier(this._audioService) : super(VoiceRoomState());

  final AudioService _audioService;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  Future<void> connect(String roomId) async {
    state = state.copyWith(connectionState: VoiceConnectionState.connecting);

    try {
      await _audioService.joinChannel(roomId);

      _subscriptions.add(
        _audioService.volumeStream.listen((vol) {
          state = state.copyWith(currentVolume: vol);
        }),
      );

      _subscriptions.add(
        _audioService.speakingUsersStream.listen((speakers) {
          state = state.copyWith(activeSpeakingUserIds: speakers);
        }),
      );

      _subscriptions.add(
        _audioService.participantCountStream.listen((count) {
          state = state.copyWith(participantCount: count);
        }),
      );

      state = state.copyWith(connectionState: VoiceConnectionState.connected);
    } on Exception catch (_) {
      state = state.copyWith(connectionState: VoiceConnectionState.error);
    }
  }

  void disconnect() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    _audioService.leaveChannel();
    state = VoiceRoomState();
  }

  void toggleMute() {
    final newMute = !state.isMuted;
    state = state.copyWith(isMuted: newMute);
    _audioService.toggleMute(mute: newMute);
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    super.dispose();
  }
}

final voiceProvider =
    StateNotifierProvider.family<VoiceNotifier, VoiceRoomState, String>(
        (ref, roomId) {
  return VoiceNotifier(ref.watch(audioServiceProvider));
});
