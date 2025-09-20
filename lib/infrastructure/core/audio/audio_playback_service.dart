import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';

import 'package:la/domain/core/audio/entities/audio_file.dart';
import 'package:la/domain/core/audio/services/i_audio_playback_service.dart';

@LazySingleton(as: IAudioPlaybackService)
class AudioPlaybackService implements IAudioPlaybackService {
  late final AudioPlayer _player1;
  late final AudioPlayer _player2;

  final Map<PlayerInstance, StreamSubscription> _positionSubscriptions = {};
  final Map<PlayerInstance, StreamSubscription> _durationSubscriptions = {};
  final Map<PlayerInstance, StreamSubscription> _stateSubscriptions = {};

  @override
  Future<void> initialize() async {
    _player1 = AudioPlayer();
    _player2 = AudioPlayer();
  }

  @override
  Future<void> dispose() async {
    // Cancel all subscriptions
    for (final subscription in _positionSubscriptions.values) {
      await subscription.cancel();
    }
    for (final subscription in _durationSubscriptions.values) {
      await subscription.cancel();
    }
    for (final subscription in _stateSubscriptions.values) {
      await subscription.cancel();
    }

    _positionSubscriptions.clear();
    _durationSubscriptions.clear();
    _stateSubscriptions.clear();

    // Dispose players
    await _player1.dispose();
    await _player2.dispose();
  }

  AudioPlayer _getPlayer(PlayerInstance player) {
    switch (player) {
      case PlayerInstance.track1:
        return _player1;
      case PlayerInstance.track2:
        return _player2;
    }
  }

  @override
  Future<void> loadAudioFile(PlayerInstance player, AudioFile audioFile) async {
    final audioPlayer = _getPlayer(player);

    try {
      // Debug: Print the actual path being used
      print(
        'AudioPlaybackService: Loading audio file: ${audioFile.filePath.path}',
      );

      // Load audio from assets
      await audioPlayer.setAsset(audioFile.filePath.path);

      print(
        'AudioPlaybackService: Successfully loaded: ${audioFile.filePath.path}',
      );
    } catch (e) {
      print(
        'AudioPlaybackService: Failed to load: ${audioFile.filePath.path}, error: $e',
      );
      throw Exception('Failed to load audio file: ${audioFile.filePath.path}');
    }
  }

  @override
  Future<void> play(PlayerInstance player) async {
    final audioPlayer = _getPlayer(player);
    await audioPlayer.play();
  }

  @override
  Future<void> pause(PlayerInstance player) async {
    final audioPlayer = _getPlayer(player);
    await audioPlayer.pause();
  }

  @override
  Future<void> stop(PlayerInstance player) async {
    final audioPlayer = _getPlayer(player);
    await audioPlayer.stop();
  }

  @override
  Future<void> seek(PlayerInstance player, Duration position) async {
    final audioPlayer = _getPlayer(player);
    await audioPlayer.seek(position);
  }

  @override
  Stream<Duration> getPositionStream(PlayerInstance player) {
    final audioPlayer = _getPlayer(player);
    return audioPlayer.positionStream;
  }

  @override
  Stream<Duration> getDurationStream(PlayerInstance player) {
    final audioPlayer = _getPlayer(player);
    return audioPlayer.durationStream.whereType<Duration>();
  }

  @override
  Stream<bool> getPlayingStateStream(PlayerInstance player) {
    final audioPlayer = _getPlayer(player);
    return audioPlayer.playingStream;
  }

  @override
  Duration getCurrentPosition(PlayerInstance player) {
    final audioPlayer = _getPlayer(player);
    return audioPlayer.position;
  }

  @override
  Duration getTotalDuration(PlayerInstance player) {
    final audioPlayer = _getPlayer(player);
    return audioPlayer.duration ?? Duration.zero;
  }

  @override
  bool isPlaying(PlayerInstance player) {
    final audioPlayer = _getPlayer(player);
    return audioPlayer.playing;
  }

  @override
  bool isPaused(PlayerInstance player) {
    final audioPlayer = _getPlayer(player);
    return !audioPlayer.playing && audioPlayer.position > Duration.zero;
  }

  @override
  Future<void> setVolume(PlayerInstance player, double volume) async {
    final audioPlayer = _getPlayer(player);
    await audioPlayer.setVolume(volume.clamp(0.0, 1.0));
  }

  @override
  Future<List<double>?> getWaveformData(PlayerInstance player) async {
    // This is a placeholder implementation
    // In a real implementation, you would:
    // 1. Extract audio data from the file
    // 2. Perform FFT or similar analysis to get waveform data
    // 3. Return normalized amplitude values

    // For now, return null and let the waveform widget handle visualization
    // The audio_waveforms package will handle this automatically
    return null;
  }
}
