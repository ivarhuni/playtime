part of 'auto_dj_cubit.dart';

enum AutoDjStatus { initial, loading, loaded, error }

enum TrackPlaybackStatus { stopped, playing, paused, loading }

@immutable
class TrackState extends Equatable {
  final AudioFile? audioFile;
  final TrackPlaybackStatus playbackStatus;
  final Duration currentPosition;
  final Duration totalDuration;
  final bool isWaveformLoaded;

  const TrackState({
    this.audioFile,
    this.playbackStatus = TrackPlaybackStatus.stopped,
    this.currentPosition = Duration.zero,
    this.totalDuration = Duration.zero,
    this.isWaveformLoaded = false,
  });

  TrackState copyWith({
    AudioFile? audioFile,
    TrackPlaybackStatus? playbackStatus,
    Duration? currentPosition,
    Duration? totalDuration,
    bool? isWaveformLoaded,
  }) {
    return TrackState(
      audioFile: audioFile ?? this.audioFile,
      playbackStatus: playbackStatus ?? this.playbackStatus,
      currentPosition: currentPosition ?? this.currentPosition,
      totalDuration: totalDuration ?? this.totalDuration,
      isWaveformLoaded: isWaveformLoaded ?? this.isWaveformLoaded,
    );
  }

  bool get isPlaying => playbackStatus == TrackPlaybackStatus.playing;
  bool get isPaused => playbackStatus == TrackPlaybackStatus.paused;
  bool get isStopped => playbackStatus == TrackPlaybackStatus.stopped;
  bool get hasAudioFile => audioFile != null;

  double get progress {
    if (totalDuration == Duration.zero) return 0.0;
    return currentPosition.inMilliseconds / totalDuration.inMilliseconds;
  }

  @override
  List<Object?> get props => [
    audioFile,
    playbackStatus,
    currentPosition,
    totalDuration,
    isWaveformLoaded,
  ];
}

@immutable
class AutoDjState extends Equatable {
  final AutoDjStatus status;
  final List<AudioFile> audioFiles;
  final String? errorMessage;
  final TrackState track1;
  final TrackState track2;

  const AutoDjState({
    required this.status,
    required this.audioFiles,
    this.errorMessage,
    this.track1 = const TrackState(),
    this.track2 = const TrackState(),
  });

  const AutoDjState.initial()
    : this(
        status: AutoDjStatus.initial,
        audioFiles: const <AudioFile>[],
      );

  AutoDjState copyWith({
    AutoDjStatus? status,
    List<AudioFile>? audioFiles,
    String? errorMessage,
    TrackState? track1,
    TrackState? track2,
  }) {
    return AutoDjState(
      status: status ?? this.status,
      audioFiles: audioFiles ?? this.audioFiles,
      errorMessage: errorMessage ?? this.errorMessage,
      track1: track1 ?? this.track1,
      track2: track2 ?? this.track2,
    );
  }

  bool get hasTracksLoaded => track1.hasAudioFile && track2.hasAudioFile;

  @override
  List<Object?> get props => [
    status,
    audioFiles,
    errorMessage,
    track1,
    track2,
  ];
}
