import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum VoiceConnectionState { disconnected, connecting, connected, error }

class VoiceRoomState {
  final VoiceConnectionState connectionState;
  final bool isMuted;
  final List<String> activeSpeakingUserIds;
  final int participantCount;

  VoiceRoomState({
    this.connectionState = VoiceConnectionState.disconnected,
    this.isMuted = false,
    this.activeSpeakingUserIds = const [],
    this.participantCount = 0,
  });

  VoiceRoomState copyWith({
    VoiceConnectionState? connectionState,
    bool? isMuted,
    List<String>? activeSpeakingUserIds,
    int? participantCount,
  }) {
    return VoiceRoomState(
      connectionState: connectionState ?? this.connectionState,
      isMuted: isMuted ?? this.isMuted,
      activeSpeakingUserIds: activeSpeakingUserIds ?? this.activeSpeakingUserIds,
      participantCount: participantCount ?? this.participantCount,
    );
  }
}

class VoiceNotifier extends StateNotifier<VoiceRoomState> {
  VoiceNotifier() : super(VoiceRoomState());

  Timer? _mockSpeakTimer;

  void connect(String roomId) async {
    state = state.copyWith(connectionState: VoiceConnectionState.connecting);
    
    // Simulate connection delay for premium feel
    await Future.delayed(const Duration(seconds: 2));
    
    state = state.copyWith(
      connectionState: VoiceConnectionState.connected,
      participantCount: 12, // Mock count
    );

    _startMockSpeaking();
  }

  void disconnect() {
    _mockSpeakTimer?.cancel();
    state = VoiceRoomState();
  }

  void toggleMute() {
    state = state.copyWith(isMuted: !state.isMuted);
  }

  void _startMockSpeaking() {
    _mockSpeakTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (state.connectionState == VoiceConnectionState.connected) {
        // Randomly simulate 1-3 people speaking
        final speakers = (List.generate(3, (i) => "user_$i")..shuffle()).take(2).toList();
        state = state.copyWith(activeSpeakingUserIds: speakers);
      }
    });
  }

  @override
  void dispose() {
    _mockSpeakTimer?.cancel();
    super.dispose();
  }
}

final voiceProvider = StateNotifierProvider.family<VoiceNotifier, VoiceRoomState, String>((ref, roomId) {
  return VoiceNotifier();
});
