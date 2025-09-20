import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:la/application/auto_dj/auto_dj_cubit.dart';
import 'package:la/domain/core/audio/services/i_audio_playback_service.dart';
import 'package:la/presentation/auto_dj/widgets/track_control_widget.dart';
import 'package:la/presentation/core/theme/la_theme.dart';

class DualDjWidget extends StatelessWidget {
  const DualDjWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AutoDjCubit, AutoDjState>(
      builder: (context, state) {
        if (state.status == AutoDjStatus.loading) {
          return _buildLoadingState();
        }

        if (state.status == AutoDjStatus.error) {
          return _buildErrorState(state.errorMessage ?? 'Unknown error');
        }

        if (!state.hasTracksLoaded) {
          return _buildNoTracksState();
        }

        return _buildDualTrackLayout(context, state);
      },
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator.adaptive(),
          const SizedBox(height: 16.0),
          Text(
            'Loading Audio Tracks...',
            style: LaTheme.font.body16.copyWith(
              color: LaTheme.onSurface().withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String errorMessage) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64.0,
            color: LaTheme.error(),
          ),
          const SizedBox(height: 16.0),
          Text(
            'Error Loading Tracks',
            style: LaTheme.font.body20.copyWith(
              color: LaTheme.error(),
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            errorMessage,
            style: LaTheme.font.body16.copyWith(
              color: LaTheme.onSurface().withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoTracksState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.library_music_outlined,
            size: 64.0,
            color: LaTheme.onSurface(),
          ),
          const SizedBox(height: 16.0),
          Text(
            'No Audio Tracks Available',
            style: LaTheme.font.body20.copyWith(
              color: LaTheme.onSurface(),
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            'Please add audio files to the assets/audio/ folder',
            style: LaTheme.font.body16.copyWith(
              color: LaTheme.onSurface().withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDualTrackLayout(BuildContext context, AutoDjState state) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          // Track 1 (Left side)
          Expanded(
            child: TrackControlWidget(
              trackState: state.track1,
              playerInstance: PlayerInstance.track1,
              trackLabel: 'DECK A',
              onPlayPause: () =>
                  _handlePlayPause(context, PlayerInstance.track1),
              onCue: () => _handleCue(context, PlayerInstance.track1),
              onSeek: (position) =>
                  _handleSeek(context, PlayerInstance.track1, position),
            ),
          ),
          const SizedBox(width: 16.0),
          // Center divider with crossfader placeholder
          _buildCenterDivider(),
          const SizedBox(width: 16.0),
          // Track 2 (Right side)
          Expanded(
            child: TrackControlWidget(
              trackState: state.track2,
              playerInstance: PlayerInstance.track2,
              trackLabel: 'DECK B',
              onPlayPause: () =>
                  _handlePlayPause(context, PlayerInstance.track2),
              onCue: () => _handleCue(context, PlayerInstance.track2),
              onSeek: (position) =>
                  _handleSeek(context, PlayerInstance.track2, position),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterDivider() {
    return Container(
      width: 4.0,
      height: 200.0,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            LaTheme.primary().withOpacity(0.1),
            LaTheme.primary().withOpacity(0.3),
            LaTheme.primary().withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(2.0),
      ),
      child: Center(
        child: Container(
          width: 2.0,
          height: 40.0,
          decoration: BoxDecoration(
            color: LaTheme.primary(),
            borderRadius: BorderRadius.circular(1.0),
          ),
        ),
      ),
    );
  }

  void _handlePlayPause(BuildContext context, PlayerInstance player) {
    context.read<AutoDjCubit>().togglePlayPause(player);
  }

  void _handleCue(BuildContext context, PlayerInstance player) {
    context.read<AutoDjCubit>().cueTrack(player);
  }

  void _handleSeek(
    BuildContext context,
    PlayerInstance player,
    Duration position,
  ) {
    context.read<AutoDjCubit>().seekTrack(player, position);
  }
}
