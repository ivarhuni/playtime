import 'dart:io';
import 'package:la/domain/core/value_objects/failures/failure.dart';
import 'package:la/domain/core/value_objects/value_object.dart';

class AudioFilePathValueObject extends ValueObject<String> {
  String get path => getOr('');

  String get fileName {
    if (isInvalid) return '';
    final file = File(path);
    return file.uri.pathSegments.last;
  }

  String get extension {
    if (isInvalid) return '';
    final name = fileName;
    final lastDot = name.lastIndexOf('.');
    return lastDot != -1 ? name.substring(lastDot + 1) : '';
  }

  factory AudioFilePathValueObject.fromPath(String? filePath) {
    return AudioFilePathValueObject._(filePath, _validate(filePath));
  }

  const AudioFilePathValueObject._(
    String? super.value,
    Failure<String>? super.failure,
  );

  const factory AudioFilePathValueObject.invalid() =
      _$InvalidAudioFilePathValueObject;

  static Failure<String>? _validate(String? input) {
    if (input == null || input.isEmpty) {
      return const Failure("File path must not be empty.");
    }

    if (!input.contains('.')) {
      return const Failure("File path must include a file extension.");
    }

    final extension = input.split('.').last.toLowerCase();
    const allowedExtensions = ['mp3', 'wav', 'aac', 'm4a', 'flac'];

    if (!allowedExtensions.contains(extension)) {
      return Failure(
        "Unsupported audio format: $extension. Supported formats: ${allowedExtensions.join(', ')}",
      );
    }

    // Check if path seems valid (basic validation)
    if (input.contains('..') ||
        input.startsWith('/') && !Platform.isLinux && !Platform.isMacOS) {
      return const Failure("Invalid file path format.");
    }

    return null;
  }

  bool get isAudioFile {
    if (isInvalid) return false;
    const audioExtensions = ['mp3', 'wav', 'aac', 'm4a', 'flac'];
    return audioExtensions.contains(extension.toLowerCase());
  }

  bool get isMp3 => extension.toLowerCase() == 'mp3';
}

class _$InvalidAudioFilePathValueObject extends AudioFilePathValueObject {
  const _$InvalidAudioFilePathValueObject()
    : super._(
        null,
        const Failure("Invalid/null file path."),
      );
}
