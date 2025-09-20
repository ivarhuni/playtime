import 'package:la/domain/core/audio/entities/audio_file.dart';

enum PlayerInstance { track1, track2 }

abstract class IAudioPlaybackService {
  /// Initialize the audio service
  Future<void> initialize();

  /// Dispose of the audio service
  Future<void> dispose();

  /// Load an audio file for a specific track
  Future<void> loadAudioFile(PlayerInstance player, AudioFile audioFile);

  /// Play the audio for a specific track
  Future<void> play(PlayerInstance player);

  /// Pause the audio for a specific track
  Future<void> pause(PlayerInstance player);

  /// Stop the audio for a specific track
  Future<void> stop(PlayerInstance player);

  /// Seek to a specific position in the audio
  Future<void> seek(PlayerInstance player, Duration position);

  /// Get the current position stream for a specific track
  Stream<Duration> getPositionStream(PlayerInstance player);

  /// Get the duration stream for a specific track
  Stream<Duration> getDurationStream(PlayerInstance player);

  /// Get the playback state stream for a specific track
  Stream<bool> getPlayingStateStream(PlayerInstance player);

  /// Get the current position for a specific track
  Duration getCurrentPosition(PlayerInstance player);

  /// Get the total duration for a specific track
  Duration getTotalDuration(PlayerInstance player);

  /// Check if a specific track is currently playing
  bool isPlaying(PlayerInstance player);

  /// Check if a specific track is currently paused
  bool isPaused(PlayerInstance player);

  /// Set the volume for a specific track (0.0 to 1.0)
  Future<void> setVolume(PlayerInstance player, double volume);

  /// Get waveform data for visualization
  Future<List<double>?> getWaveformData(PlayerInstance player);
}
