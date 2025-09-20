import 'package:equatable/equatable.dart';

import 'package:la/domain/core/audio/value_objects/audio_file_path_value_object.dart';
import 'package:la/domain/core/audio/value_objects/audio_duration_value_object.dart';

class AudioFile extends Equatable {
  final String id;
  final String title;
  final String artist;
  final AudioFilePathValueObject filePath;
  final AudioDurationValueObject duration;
  final int fileSize; // in bytes
  final DateTime createdAt;
  final DateTime? lastPlayedAt;

  const AudioFile({
    required this.id,
    required this.title,
    required this.artist,
    required this.filePath,
    required this.duration,
    required this.fileSize,
    required this.createdAt,
    this.lastPlayedAt,
  });

  bool get isValid => filePath.valid && duration.valid;

  String get displayTitle => title.isNotEmpty ? title : fileName;

  String get fileName => filePath.fileName;

  String get fileExtension => filePath.extension;

  bool get isMp3 => fileExtension.toLowerCase() == 'mp3';

  String get formattedFileSize {
    if (fileSize < 1024) {
      return '$fileSize B';
    }
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  AudioFile copyWith({
    String? id,
    String? title,
    String? artist,
    AudioFilePathValueObject? filePath,
    AudioDurationValueObject? duration,
    int? fileSize,
    DateTime? createdAt,
    DateTime? lastPlayedAt,
  }) {
    return AudioFile(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      filePath: filePath ?? this.filePath,
      duration: duration ?? this.duration,
      fileSize: fileSize ?? this.fileSize,
      createdAt: createdAt ?? this.createdAt,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    artist,
    filePath,
    duration,
    fileSize,
    createdAt,
    lastPlayedAt,
  ];
}
