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
  // Keep waveform style values centralized
  static const double _waveThickness = 2.0;
  static const double _waveSpacing = 3.0; // must be > _waveThickness
  int _lastNoOfSamples = 0;
  double _lastWidth = 0.0;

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
            noOfSamples: 120, // Initial; will be updated after layout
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

  int _calculateSamplesForWidth(double width) {
    final perBar = _waveThickness + _waveSpacing;
    if (perBar <= 0) return 120;
    final samples = (width / perBar).floor();
    // Clamp to a reasonable range to avoid heavy processing
    final clamped = samples.clamp(32, 800);
    return clamped.toInt();
  }

  void _ensureSamplesForWidth(double width) {
    if (!_isControllerInitialized || _tempFilePath == null) return;
    if (width <= 0) return;

    final targetSamples = _calculateSamplesForWidth(width);
    if (_lastNoOfSamples == targetSamples && (_lastWidth - width).abs() < 1.0) {
      return;
    }

    _lastNoOfSamples = targetSamples;
    _lastWidth = width;

    // Re-prepare with updated number of samples to fit width cleanly
    // Schedule after frame to avoid doing async work during build
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _playerController == null) return;
      try {
        await _playerController!.preparePlayer(
          path: _tempFilePath!,
          shouldExtractWaveform: true,
          noOfSamples: targetSamples,
        );
        if (!mounted) return;
        setState(() {});
      } catch (e) {
        debugPrint('Failed to update samples for width: $e');
      }
    });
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
        // Ensure we have valid constraints
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width - 32; // Fallback with padding

        _ensureSamplesForWidth(availableWidth);

        return Container(
          height: widget.height,
          width: availableWidth,
          decoration: BoxDecoration(
            color: LaTheme.surface(),
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(
              color: LaTheme.onSurface().withOpacity(0.3),
              width: 1.0,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: Stack(
              children: [
                // Waveform with built-in tap-to-seek
                GestureDetector(
                  onTapUp: (details) {
                    // Calculate the tapped position as a percentage of the waveform width
                    final tapX = details.localPosition.dx;
                    final waveformWidth = availableWidth;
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
                  child: SizedBox(
                    width: availableWidth,
                    height: widget.height,
                    child: AudioFileWaveforms(
                      size: Size(availableWidth, widget.height),
                      playerController: _playerController!,
                      waveformType: WaveformType.fitWidth,
                      enableSeekGesture:
                          false, // Disable built-in seeking, use our own
                      playerWaveStyle: PlayerWaveStyle(
                        fixedWaveColor:
                            widget.waveformColor ??
                            LaTheme.onSurface().withOpacity(0.6),
                        liveWaveColor:
                            widget.progressColor ?? LaTheme.primary(),
                        showSeekLine: false,
                        spacing: _waveSpacing,
                        waveThickness: _waveThickness,
                      ),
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
          ),
        );
      },
    );
  }

  Widget _buildPlaceholderWaveform() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Ensure we have valid constraints
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width - 32; // Fallback with padding

        _ensureSamplesForWidth(availableWidth);

        return Container(
          height: widget.height,
          width: availableWidth,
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
