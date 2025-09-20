import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:la/application/core/base_cubit.dart';
import 'package:la/domain/core/audio/entities/audio_file.dart';
import 'package:la/domain/core/audio/services/i_audio_playback_service.dart';
import 'package:la/infrastructure/core/audio/audio_asset_service.dart';

part 'auto_dj_state.dart';

@injectable
class AutoDjCubit extends BaseCubit<AutoDjState> {
  final IAudioAssetService _audioAssetService;
  final IAudioPlaybackService _audioPlaybackService;

  final List<StreamSubscription> _subscriptions = [];

  AutoDjCubit(
    this._audioAssetService,
    this._audioPlaybackService,
  ) : super(const AutoDjState.initial());

  Future<void> init() async {
    await _audioPlaybackService.initialize();
    await loadAudioFiles();
    await _loadInitialTracks();
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _audioPlaybackService.dispose();
    return super.close();
  }

  Future<void> loadAudioFiles() async {
    try {
      emit(state.copyWith(status: AutoDjStatus.loading));

      final List<AudioFile> audioFiles = await _audioAssetService
          .loadAudioFilesFromAssets();

      debugPrint('AutoDjCubit: Loaded ${audioFiles.length} audio files');
      for (final audioFile in audioFiles) {
        debugPrint('AudioFile: ${audioFile.title} by ${audioFile.artist}');
      }

      emit(
        state.copyWith(
          status: AutoDjStatus.loaded,
          audioFiles: audioFiles,
        ),
      );
    } catch (e) {
      debugPrint('AutoDjCubit: Error loading audio files: $e');
      emit(
        state.copyWith(
          status: AutoDjStatus.error,
          errorMessage: 'Failed to load audio files: $e',
        ),
      );
    }
  }

  List<AudioFile> get mp3Files =>
      state.audioFiles.where((file) => file.isMp3).toList();

  int get totalAudioFiles => state.audioFiles.length;

  bool get hasAudioFiles => state.audioFiles.isNotEmpty;

  // Load initial tracks for dual player
  Future<void> _loadInitialTracks() async {
    final mp3s = mp3Files;
    debugPrint('AutoDjCubit: Found ${mp3s.length} MP3 files for loading');

    if (mp3s.length >= 2) {
      debugPrint('AutoDjCubit: Loading track 1: ${mp3s[0].title}');
      await _loadTrack(PlayerInstance.track1, mp3s[0]);

      debugPrint('AutoDjCubit: Loading track 2: ${mp3s[1].title}');
      await _loadTrack(PlayerInstance.track2, mp3s[1]);

      // Auto-start first track as required
      debugPrint('AutoDjCubit: Auto-starting track 1');
      await playTrack(PlayerInstance.track1);
    } else {
      debugPrint(
        'AutoDjCubit: Not enough MP3 files found (need 2, got ${mp3s.length})',
      );
    }
  }

  // Load a specific track
  Future<void> _loadTrack(PlayerInstance player, AudioFile audioFile) async {
    try {
      await _audioPlaybackService.loadAudioFile(player, audioFile);

      // Update state based on which track was loaded
      if (player == PlayerInstance.track1) {
        emit(
          state.copyWith(
            track1: state.track1.copyWith(
              audioFile: audioFile,
              playbackStatus: TrackPlaybackStatus.stopped,
            ),
          ),
        );
      } else {
        emit(
          state.copyWith(
            track2: state.track2.copyWith(
              audioFile: audioFile,
              playbackStatus: TrackPlaybackStatus.stopped,
            ),
          ),
        );
      }

      // Set up position tracking
      _setupPositionTracking(player);
    } catch (e) {
      emit(
        state.copyWith(
          status: AutoDjStatus.error,
          errorMessage: 'Failed to load track: $e',
        ),
      );
    }
  }

  // Set up position tracking for a player
  void _setupPositionTracking(PlayerInstance player) {
    // Cancel existing subscription if any
    final existingIndex = _subscriptions.indexWhere(
      (s) => s.hashCode == player.hashCode,
    );
    if (existingIndex != -1) {
      _subscriptions[existingIndex].cancel();
      _subscriptions.removeAt(existingIndex);
    }

    // Position stream
    final positionSubscription = _audioPlaybackService
        .getPositionStream(player)
        .listen((position) {
          _updateTrackPosition(player, position);
        });
    _subscriptions.add(positionSubscription);

    // Duration stream
    final durationSubscription = _audioPlaybackService
        .getDurationStream(player)
        .listen((duration) {
          _updateTrackDuration(player, duration);
        });
    _subscriptions.add(durationSubscription);

    // Playing state stream
    final playingSubscription = _audioPlaybackService
        .getPlayingStateStream(player)
        .listen((isPlaying) {
          _updateTrackPlayingState(player, isPlaying);
        });
    _subscriptions.add(playingSubscription);
  }

  // Update track position
  void _updateTrackPosition(PlayerInstance player, Duration position) {
    if (player == PlayerInstance.track1) {
      emit(
        state.copyWith(
          track1: state.track1.copyWith(currentPosition: position),
        ),
      );
    } else {
      emit(
        state.copyWith(
          track2: state.track2.copyWith(currentPosition: position),
        ),
      );
    }
  }

  // Update track duration
  void _updateTrackDuration(PlayerInstance player, Duration duration) {
    if (player == PlayerInstance.track1) {
      emit(
        state.copyWith(
          track1: state.track1.copyWith(totalDuration: duration),
        ),
      );
    } else {
      emit(
        state.copyWith(
          track2: state.track2.copyWith(totalDuration: duration),
        ),
      );
    }
  }

  // Update track playing state
  void _updateTrackPlayingState(PlayerInstance player, bool isPlaying) {
    final status = isPlaying
        ? TrackPlaybackStatus.playing
        : TrackPlaybackStatus.paused;

    if (player == PlayerInstance.track1) {
      emit(
        state.copyWith(
          track1: state.track1.copyWith(playbackStatus: status),
        ),
      );
    } else {
      emit(
        state.copyWith(
          track2: state.track2.copyWith(playbackStatus: status),
        ),
      );
    }
  }

  // Public methods for controlling tracks
  Future<void> playTrack(PlayerInstance player) async {
    try {
      await _audioPlaybackService.play(player);
    } catch (e) {
      emit(
        state.copyWith(
          status: AutoDjStatus.error,
          errorMessage: 'Failed to play track: $e',
        ),
      );
    }
  }

  Future<void> pauseTrack(PlayerInstance player) async {
    try {
      await _audioPlaybackService.pause(player);
    } catch (e) {
      emit(
        state.copyWith(
          status: AutoDjStatus.error,
          errorMessage: 'Failed to pause track: $e',
        ),
      );
    }
  }

  Future<void> stopTrack(PlayerInstance player) async {
    try {
      await _audioPlaybackService.stop(player);
    } catch (e) {
      emit(
        state.copyWith(
          status: AutoDjStatus.error,
          errorMessage: 'Failed to stop track: $e',
        ),
      );
    }
  }

  Future<void> seekTrack(PlayerInstance player, Duration position) async {
    try {
      await _audioPlaybackService.seek(player, position);
    } catch (e) {
      emit(
        state.copyWith(
          status: AutoDjStatus.error,
          errorMessage: 'Failed to seek track: $e',
        ),
      );
    }
  }

  // Toggle play/pause for a track
  Future<void> togglePlayPause(PlayerInstance player) async {
    final trackState = player == PlayerInstance.track1
        ? state.track1
        : state.track2;

    if (trackState.isPlaying) {
      await pauseTrack(player);
    } else {
      await playTrack(player);
    }
  }

  // Cue a track (stop and seek to beginning)
  Future<void> cueTrack(PlayerInstance player) async {
    try {
      // Stop the track first
      await _audioPlaybackService.stop(player);

      // Seek to the beginning (0% progress)
      await _audioPlaybackService.seek(player, Duration.zero);

      // Update the track state to stopped
      if (player == PlayerInstance.track1) {
        emit(
          state.copyWith(
            track1: state.track1.copyWith(
              playbackStatus: TrackPlaybackStatus.stopped,
              currentPosition: Duration.zero,
            ),
          ),
        );
      } else {
        emit(
          state.copyWith(
            track2: state.track2.copyWith(
              playbackStatus: TrackPlaybackStatus.stopped,
              currentPosition: Duration.zero,
            ),
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: AutoDjStatus.error,
          errorMessage: 'Failed to cue track: $e',
        ),
      );
    }
  }
}
