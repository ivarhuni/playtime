import 'dart:io';
import 'dart:typed_data';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:la/application/auto_dj/auto_dj_cubit.dart';
import 'package:la/presentation/core/theme/la_theme.dart';

class AudioWaveformWidget extends StatefulWidget {
  final TrackState trackState;
  final Function(Duration) onSeek;
  final Color? waveformColor;
  final Color? progressColor;
  final double height;

  const AudioWaveformWidget({
    required this.trackState,
    required this.onSeek,
    this.waveformColor,
    this.progressColor,
    this.height = 80.0,
    super.key,
  });

  @override
  State<AudioWaveformWidget> createState() => _AudioWaveformWidgetState();
}

class _AudioWaveformWidgetState extends State<AudioWaveformWidget> {
  PlayerController? _playerController;
  bool _isControllerInitialized = false;
  String? _tempFilePath;
  bool _isExtracting = false;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void didUpdateWidget(AudioWaveformWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trackState.audioFile?.id != widget.trackState.audioFile?.id) {
      _initializeController();
    }

    // Sync the PlayerController position with our main audio position for visual feedback
    if (_isControllerInitialized &&
        widget.trackState.currentPosition !=
            oldWidget.trackState.currentPosition) {
      _syncPlayerControllerPosition();
    }
  }

  void _syncPlayerControllerPosition() {
    if (_isControllerInitialized && _playerController != null) {
      try {
        // Only seek the PlayerController to match our main audio position for visual feedback
        // DON'T start/pause it to avoid dual audio playback
        _playerController!.seekTo(
          widget.trackState.currentPosition.inMilliseconds,
        );
      } catch (e) {
        debugPrint('Error syncing PlayerController position: $e');
      }
    }
  }

  Future<void> _initializeController() async {
    if (widget.trackState.audioFile != null) {
      // Dispose previous controller if exists
      if (_playerController != null) {
        _playerController!.dispose();
        _playerController = null;
        _isControllerInitialized = false;
      }

      _playerController = PlayerController();

      try {
        setState(() {
          _isExtracting = true;
        });

        final tempPath = await _extractAssetToTempFile(
          widget.trackState.audioFile!.filePath.path,
        );

        if (tempPath != null && mounted) {
          _tempFilePath = tempPath;

          // Prepare the player for waveform visualization only
          await _playerController!.preparePlayer(
            path: tempPath,
            shouldExtractWaveform: true,
            noOfSamples: 150, // Good balance between detail and performance
          );

          if (mounted) {
            setState(() {
              _isControllerInitialized = true;
              _isExtracting = false;
            });
          }
        } else {
          throw Exception('Failed to extract asset to temporary file');
        }
      } catch (e) {
        debugPrint('Failed to extract waveform: $e');
        if (mounted) {
          setState(() {
            _isExtracting = false;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _cleanupTempFile();
    _playerController?.dispose();
    super.dispose();
  }

  Future<String?> _extractAssetToTempFile(String assetPath) async {
    try {
      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List bytes = data.buffer.asUint8List();
      final Directory tempDir = await getTemporaryDirectory();
      final String fileName = assetPath.split('/').last;
      final String tempPath = '${tempDir.path}/$fileName';
      final File tempFile = File(tempPath);
      await tempFile.writeAsBytes(bytes);
      return tempPath;
    } catch (e) {
      debugPrint('Failed to extract asset: $e');
      return null;
    }
  }

  void _cleanupTempFile() {
    if (_tempFilePath != null) {
      try {
        final File tempFile = File(_tempFilePath!);
        if (tempFile.existsSync()) {
          tempFile.deleteSync();
        }
      } catch (e) {
        debugPrint('Failed to cleanup temp file: $e');
      }
      _tempFilePath = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isControllerInitialized || widget.trackState.audioFile == null) {
      return _buildPlaceholderWaveform();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: widget.height,
          width: constraints.maxWidth, // Use available width
          decoration: BoxDecoration(
            color: LaTheme.surface(),
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(
              color: LaTheme.onSurface().withOpacity(0.3),
              width: 1.0,
            ),
          ),
          child: Stack(
            children: [
              // Waveform with built-in tap-to-seek
              GestureDetector(
                onTapUp: (details) {
                  // Calculate the tapped position as a percentage of the waveform width
                  final tapX = details.localPosition.dx;
                  final waveformWidth = constraints.maxWidth;
                  final percentage = (tapX / waveformWidth).clamp(0.0, 1.0);

                  // Convert to duration based on track total duration
                  final seekPosition = Duration(
                    milliseconds:
                        (widget.trackState.totalDuration.inMilliseconds *
                                percentage)
                            .round(),
                  );

                  debugPrint(
                    '🎯 Waveform tapped at: ${_formatDuration(seekPosition)}',
                  );
                  widget.onSeek(seekPosition);
                },
                child: AudioFileWaveforms(
                  size: Size(constraints.maxWidth, widget.height),
                  playerController: _playerController!,
                  waveformType: WaveformType.fitWidth,
                  enableSeekGesture:
                      false, // Disable built-in seeking, use our own
                  playerWaveStyle: PlayerWaveStyle(
                    fixedWaveColor:
                        widget.waveformColor ??
                        LaTheme.onSurface().withOpacity(0.6),
                    liveWaveColor: widget.progressColor ?? LaTheme.primary(),
                    showSeekLine: false,
                    spacing: 3.0,
                    waveThickness: 2.0,
                  ),
                ),
              ),
              // Track info overlay
              Positioned(
                bottom: 4,
                left: 8,
                right: 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(widget.trackState.currentPosition),
                      style: LaTheme.font.body12.copyWith(
                        color: LaTheme.onSurface(),
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      _formatDuration(widget.trackState.totalDuration),
                      style: LaTheme.font.body12.copyWith(
                        color: LaTheme.onSurface(),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlaceholderWaveform() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: widget.height,
          width: constraints.maxWidth,
          decoration: BoxDecoration(
            color: LaTheme.surface(),
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(
              color: LaTheme.onSurface().withOpacity(0.3),
              width: 1.0,
            ),
          ),
          child: Center(
            child: widget.trackState.audioFile == null
                ? Text(
                    'No Track Loaded',
                    style: LaTheme.font.body16.copyWith(
                      color: LaTheme.onSurface().withOpacity(0.6),
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator.adaptive(),
                      const SizedBox(height: 8.0),
                      Text(
                        _isExtracting
                            ? 'Extracting audio data...'
                            : 'Generating waveform...',
                        style: LaTheme.font.body12.copyWith(
                          color: LaTheme.onSurface().withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
