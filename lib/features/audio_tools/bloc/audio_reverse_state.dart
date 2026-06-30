part of 'audio_reverse_bloc.dart';

enum AudioReverseStatus { idle, loading, processing, success, failure }

final class AudioReverseState extends Equatable {
  const AudioReverseState({
    this.status = AudioReverseStatus.idle,
    this.inputFile,
    this.outputFile,
    this.errorMessage,
  });

  final AudioReverseStatus status;
  final File? inputFile;
  final File? outputFile;
  final String? errorMessage;

  bool get hasInput => inputFile != null;

  AudioReverseState copyWith({
    AudioReverseStatus? status,
    File? inputFile,
    File? outputFile,
    String? errorMessage,
  }) =>
      AudioReverseState(
        status: status ?? this.status,
        inputFile: inputFile ?? this.inputFile,
        outputFile: outputFile ?? this.outputFile,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        inputFile?.path,
        outputFile?.path,
        errorMessage,
      ];
}
