part of 'audio_trim_bloc.dart';

enum AudioTrimStatus { idle, loading, processing, success, failure }

final class AudioTrimState extends Equatable {
  const AudioTrimState({
    this.status = AudioTrimStatus.idle,
    this.inputFile,
    this.startSeconds = 0.0,
    this.endSeconds = 30.0,
    this.durationSeconds = 0.0,
    this.outputFile,
    this.errorMessage,
  });

  final AudioTrimStatus status;
  final File? inputFile;
  final double startSeconds;
  final double endSeconds;
  final double durationSeconds;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  AudioTrimState copyWith({
    AudioTrimStatus? status,
    File? inputFile,
    double? startSeconds,
    double? endSeconds,
    double? durationSeconds,
    File? outputFile,
    String? errorMessage,
  }) =>
      AudioTrimState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        startSeconds: startSeconds ?? this.startSeconds,
        endSeconds: endSeconds ?? this.endSeconds,
        durationSeconds: durationSeconds ?? this.durationSeconds,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        startSeconds,
        endSeconds,
        durationSeconds,
        outputFile?.path,
        errorMessage,
      ];
}
