import 'package:la/domain/core/value_objects/failures/failure.dart';
import 'package:la/domain/core/value_objects/value_object.dart';

class AudioDurationValueObject extends ValueObject<Duration> {
  Duration get duration => getOr(Duration.zero);

  int get totalSeconds => duration.inSeconds;

  factory AudioDurationValueObject.fromSeconds(int? seconds) {
    final duration = seconds != null ? Duration(seconds: seconds) : null;
    return AudioDurationValueObject._(duration, _validate(duration));
  }

  factory AudioDurationValueObject.fromMilliseconds(int? milliseconds) {
    final duration = milliseconds != null
        ? Duration(milliseconds: milliseconds)
        : null;
    return AudioDurationValueObject._(duration, _validate(duration));
  }

  factory AudioDurationValueObject.fromDuration(Duration? duration) {
    return AudioDurationValueObject._(duration, _validate(duration));
  }

  const AudioDurationValueObject._(
    Duration? super.value,
    Failure<String>? super.failure,
  );

  const factory AudioDurationValueObject.invalid() =
      _$InvalidAudioDurationValueObject;

  static Failure<String>? _validate(Duration? input) {
    if (input == null) {
      return const Failure("Duration must not be null.");
    }

    if (input.isNegative) {
      return const Failure("Duration cannot be negative.");
    }

    // Check for unreasonably long audio files (more than 24 hours)
    if (input.inHours > 24) {
      return const Failure("Duration seems unreasonably long (>24 hours).");
    }

    return null;
  }

  String get displayText {
    if (isInvalid) return "Unknown duration";

    final seconds = duration.inSeconds;
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    } else {
      return '$minutes:${secs.toString().padLeft(2, '0')}';
    }
  }

  String get shortDisplayText {
    if (isInvalid) return "?:??";

    final seconds = duration.inSeconds;
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;

    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }

  bool get isShort => duration.inMinutes < 5;
  bool get isMedium => duration.inMinutes >= 5 && duration.inMinutes < 15;
  bool get isLong => duration.inMinutes >= 15;
}

class _$InvalidAudioDurationValueObject extends AudioDurationValueObject {
  const _$InvalidAudioDurationValueObject()
    : super._(
        null,
        const Failure("Invalid/null duration."),
      );
}
