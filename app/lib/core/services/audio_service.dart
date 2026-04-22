import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class AudioService {
  Future<void> joinChannel(String channelId);
  Future<void> leaveChannel();
  Future<void> toggleMute({required bool mute});

  Stream<double> get volumeStream;
  Stream<List<String>> get speakingUsersStream;
  Stream<int> get participantCountStream;
}

class MockAudioService implements AudioService {
  final _volumeController = StreamController<double>.broadcast();
  final _speakingUsersController = StreamController<List<String>>.broadcast();
  final _participantCountController = StreamController<int>.broadcast();

  Timer? _simulationTimer;
  bool _isMuted = false;

  @override
  Future<void> joinChannel(String channelId) async {
    // Simulate network delay
    await Future<void>.delayed(const Duration(seconds: 1));

    _participantCountController.add(15);
    _startSimulation();
  }

  @override
  Future<void> leaveChannel() async {
    _simulationTimer?.cancel();
    _participantCountController.add(0);
    _speakingUsersController.add([]);
  }

  @override
  Future<void> toggleMute({required bool mute}) async {
    _isMuted = mute;
    if (_isMuted) {
      _volumeController.add(0);
    }
  }

  @override
  Stream<double> get volumeStream => _volumeController.stream;

  @override
  Stream<List<String>> get speakingUsersStream =>
      _speakingUsersController.stream;

  @override
  Stream<int> get participantCountStream => _participantCountController.stream;

  void _startSimulation() {
    _simulationTimer =
        Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!_isMuted) {
        _volumeController.add(0.3 + (0.7 * (1.0 - (timer.tick % 10) / 10)));
      }

      final speakers =
          ['user_1', 'user_3'].where((_) => timer.tick % 4 == 0).toList();
      _speakingUsersController.add(speakers);
    });
  }

  void dispose() {
    _simulationTimer?.cancel();
    _volumeController.close();
    _speakingUsersController.close();
    _participantCountController.close();
  }
}

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = MockAudioService();
  ref.onDispose(service.dispose);
  return service;
});
