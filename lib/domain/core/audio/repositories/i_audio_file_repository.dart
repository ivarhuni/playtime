import 'package:la/domain/core/audio/entities/audio_file.dart';

abstract class IAudioFileRepository {
  /// Get all audio files from the audio folder
  Future<List<AudioFile>> getAllAudioFiles();

  /// Get audio files filtered by extension (e.g., 'mp3', 'wav')
  Future<List<AudioFile>> getAudioFilesByExtension(String extension);

  /// Get a specific audio file by ID
  Future<AudioFile?> getAudioFileById(String id);

  /// Get a specific audio file by file path
  Future<AudioFile?> getAudioFileByPath(String filePath);

  /// Add a new audio file to the collection
  Future<AudioFile> addAudioFile(AudioFile audioFile);

  /// Update an existing audio file
  Future<AudioFile> updateAudioFile(AudioFile audioFile);

  /// Delete an audio file by ID
  Future<void> deleteAudioFile(String id);

  /// Check if an audio file exists at the given path
  Future<bool> audioFileExists(String filePath);

  /// Get recently played audio files
  Future<List<AudioFile>> getRecentlyPlayedFiles({int limit = 10});

  /// Mark an audio file as played (updates lastPlayedAt)
  Future<void> markAsPlayed(String audioFileId);

  /// Search audio files by title or artist
  Future<List<AudioFile>> searchAudioFiles(String query);

  /// Get total number of audio files
  Future<int> getAudioFileCount();

  /// Get total size of all audio files in bytes
  Future<int> getTotalAudioFileSize();
}
