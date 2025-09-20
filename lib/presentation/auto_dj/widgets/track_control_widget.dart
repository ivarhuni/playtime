import 'package:flutter/material.dart';
import 'package:la/application/auto_dj/auto_dj_cubit.dart';
import 'package:la/domain/core/audio/services/i_audio_playback_service.dart';
import 'package:la/presentation/auto_dj/widgets/audio_waveform_widget.dart';
import 'package:la/presentation/core/theme/la_theme.dart';

class TrackControlWidget extends StatelessWidget {
  final TrackState trackState;
  final PlayerInstance playerInstance;
  final VoidCallback onPlayPause;
  final VoidCallback onCue;
  final Function(Duration) onSeek;
  final String trackLabel;

  const TrackControlWidget({
    required this.trackState,
    required this.playerInstance,
    required this.onPlayPause,
    required this.onCue,
    required this.onSeek,
    required this.trackLabel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: LaTheme.surface(),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: LaTheme.onSurface().withOpacity(0.2),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: LaTheme.onSurface().withOpacity(0.1),
            blurRadius: 8.0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Track header with title and controls
          Row(
            children: [
              // Play/Pause button
              _buildPlayPauseButton(),
              const SizedBox(width: 12.0),
              // Cue button
              _buildCueButton(),
              const SizedBox(width: 16.0),
              // Track info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trackLabel,
                      style: LaTheme.font.body16.copyWith(
                        color: LaTheme.primary(),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (trackState.hasAudioFile) ...[
                      const SizedBox(height: 4.0),
                      Text(
                        trackState.audioFile!.displayTitle,
                        style: LaTheme.font.body16.copyWith(
                          color: LaTheme.onSurface(),
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        trackState.audioFile!.artist,
                        style: LaTheme.font.body14.copyWith(
                          color: LaTheme.onSurface().withOpacity(0.7),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              // Status indicator
              _buildStatusIndicator(),
            ],
          ),
          const SizedBox(height: 16.0),
          // Waveform
          AudioWaveformWidget(
            trackState: trackState,
            onSeek: onSeek,
            waveformColor: LaTheme.onSurface().withOpacity(0.6),
            progressColor: LaTheme.primary(),
            height: 100.0,
          ),
        ],
      ),
    );
  }

  Widget _buildPlayPauseButton() {
    final isLoading = trackState.playbackStatus == TrackPlaybackStatus.loading;
    final isPlaying = trackState.isPlaying;

    return Container(
      width: 56.0,
      height: 56.0,
      decoration: BoxDecoration(
        color: LaTheme.primary(),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: LaTheme.primary().withOpacity(0.3),
            blurRadius: 8.0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28.0),
          onTap: trackState.hasAudioFile && !isLoading ? onPlayPause : null,
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 24.0,
                    height: 24.0,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        LaTheme.onPrimary(),
                      ),
                    ),
                  )
                : Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    color: LaTheme.onPrimary(),
                    size: 28.0,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCueButton() {
    final isLoading = trackState.playbackStatus == TrackPlaybackStatus.loading;

    return Container(
      width: 44.0,
      height: 44.0,
      decoration: BoxDecoration(
        color: LaTheme.surface(),
        shape: BoxShape.circle,
        border: Border.all(
          color: LaTheme.primary().withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: LaTheme.onSurface().withOpacity(0.1),
            blurRadius: 4.0,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22.0),
          onTap: trackState.hasAudioFile && !isLoading ? onCue : null,
          child: Center(
            child: Text(
              'CUE',
              style: LaTheme.font.body12.copyWith(
                color: trackState.hasAudioFile && !isLoading
                    ? LaTheme.primary()
                    : LaTheme.onSurface().withOpacity(0.4),
                fontWeight: FontWeight.w700,
                fontSize: 10.0,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator() {
    Color statusColor;
    String statusText;

    switch (trackState.playbackStatus) {
      case TrackPlaybackStatus.playing:
        statusColor = Colors.green;
        statusText = 'PLAYING';
      case TrackPlaybackStatus.paused:
        statusColor = Colors.orange;
        statusText = 'PAUSED';
      case TrackPlaybackStatus.loading:
        statusColor = Colors.blue;
        statusText = 'LOADING';
      case TrackPlaybackStatus.stopped:
        statusColor = LaTheme.onSurface();
        statusText = 'STOPPED';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: statusColor.withOpacity(0.3),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.0,
            height: 6.0,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6.0),
          Text(
            statusText,
            style: LaTheme.font.body12.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w600,
              fontSize: 10.0,
            ),
          ),
        ],
      ),
    );
  }
}
