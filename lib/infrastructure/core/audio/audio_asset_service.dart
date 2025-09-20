import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import 'package:la/domain/core/audio/entities/audio_file.dart';
import 'package:la/domain/core/audio/value_objects/audio_file_path_value_object.dart';
import 'package:la/domain/core/audio/value_objects/audio_duration_value_object.dart';

abstract class IAudioAssetService {
  Future<List<AudioFile>> loadAudioFilesFromAssets();
}

@LazySingleton(as: IAudioAssetService)
class AudioAssetService implements IAudioAssetService {
  static const String _audioAssetsPath = 'assets/audio/';

  @override
  Future<List<AudioFile>> loadAudioFilesFromAssets() async {
    try {
      // For now, we'll use a hardcoded list of the known audio files
      // This is more reliable than parsing the AssetManifest
      final List<String> knownAudioFiles = [
        'assets/audio/Hands_Up_In_The_Sky.mp3',
        'assets/audio/Losing_Control.mp3',
      ];

      final List<AudioFile> audioFiles = <AudioFile>[];

      for (final String assetPath in knownAudioFiles) {
        try {
          // Verify the asset exists by attempting to load it
          await rootBundle.load(assetPath);

          final AudioFile? audioFile = await _createAudioFileFromAsset(
            assetPath,
          );
          if (audioFile != null) {
            audioFiles.add(audioFile);
          }
        } catch (e) {
          // Skip files that can't be loaded
          print('Failed to load audio asset: $assetPath, error: $e');
        }
      }

      print('Successfully loaded ${audioFiles.length} audio files');
      return audioFiles;
    } catch (e) {
      print('Error in loadAudioFilesFromAssets: $e');
      return <AudioFile>[];
    }
  }

  Future<AudioFile?> _createAudioFileFromAsset(String assetPath) async {
    try {
      // Extract filename from path
      final String fileName = assetPath.split('/').last;
      final String nameWithoutExtension = fileName.split('.').first;

      // Parse title and artist from filename
      String title;
      String artist;

      // Handle specific known files with proper metadata
      if (fileName == 'Hands_Up_In_The_Sky.mp3') {
        title = 'Hands Up In The Sky';
        artist = 'Marlon Hoffstadt, DJ Daddy Trance';
      } else if (fileName == 'Losing_Control.mp3') {
        title = 'Losing Control';
        artist = 'KIKI & Marlon Hoffstadt';
      } else {
        // Fallback: Convert underscores to spaces and use as title
        title = nameWithoutExtension.replaceAll('_', ' ');
        artist = 'Unknown Artist';
      }

      // Create AudioFile object
      return AudioFile(
        id: _generateIdFromPath(assetPath),
        title: title,
        artist: artist,
        filePath: AudioFilePathValueObject.fromPath(assetPath),
        duration: AudioDurationValueObject.fromSeconds(
          0,
        ), // Will be determined later by audio player
        fileSize: 0, // Asset files don't have easily accessible size info
        createdAt: DateTime.now(),
      );
    } catch (e) {
      return null;
    }
  }

  String _generateIdFromPath(String assetPath) {
    return assetPath.hashCode.abs().toString();
  }

  // Simple JSON parsing for manifest (basic implementation)
  Map<String, dynamic> _parseJsonString(String jsonString) {
    final Map<String, dynamic> result = <String, dynamic>{};

    // Remove outer braces and whitespace
    String content = jsonString.trim();
    if (content.startsWith('{') && content.endsWith('}')) {
      content = content.substring(1, content.length - 1);
    }

    // Split by commas and parse key-value pairs
    final List<String> pairs = content.split(',');
    for (final String pair in pairs) {
      if (pair.contains(':')) {
        final List<String> keyValue = pair.split(':');
        if (keyValue.length >= 2) {
          String key = keyValue[0].trim().replaceAll('"', '');
          String value = keyValue
              .sublist(1)
              .join(':')
              .trim()
              .replaceAll('"', '');
          result[key] = value;
        }
      }
    }

    return result;
  }
}
